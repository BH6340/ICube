"""
商城履约与售后状态机服务层

所有订单状态流转集中在本模块，视图与 Celery 任务只调用这里的方法，
避免状态判断散落在多层导致不一致。

当前（P0）提供订单主链路：
    - mark_paid: 支付成功落库（pending → paid，幂等）
    - ship_order: 发货（paid → shipped，生成物流单与自动确认时间）
    - confirm_receipt: 确认收货（shipped → completed，幂等）
    - refund: 退款完成（→ refunded，未发货回滚库存）

P1 补充：
    - get_logistics_trajectory: 按发货时间推导物流轨迹，并同步 Shipment.status

P2 补充：
    - create_review: 完成订单的评价落库与商品评分统计更新
    - get_review_summary: 商品评分汇总与星级分布

设计要点：
    - **行锁串行化**：每个方法先 select_for_update 锁定订单，防止并发重复流转
    - **幂等**：已处于目标状态时直接返回，不重复写流水、日志与通知
    - **全量留痕**：每次状态变更写 OrderStatusLog，并发送站内通知
"""

import uuid
from datetime import timedelta

from apps.notifications.services import NotificationService
from apps.shop.models import Order, OrderItem, OrderStatusLog, PaymentRecord, Product, Review, Shipment
from django.conf import settings
from django.db import transaction
from django.db.models import Count, F
from django.utils import timezone
from loguru import logger


def _log_status(order, from_status, to_status, operator="system", remark=""):
    """写入订单状态流转日志"""
    return OrderStatusLog.objects.create(
        order=order,
        from_status=from_status,
        to_status=to_status,
        operator=operator,
        remark=remark,
    )


def _notify(order, notice_type, extra=None):
    """发送站内通知（通知模块负责清未读缓存）"""
    NotificationService.create(
        recipient_id=order.user_id,
        type=notice_type,
        target_id=order.id,
        extra=extra or {},
    )


def _generate_tracking_no():
    """生成运单号：SF + 时间戳(14位) + UUID前6位(大写)"""
    timestamp = timezone.now().strftime("%Y%m%d%H%M%S")
    return f"SF{timestamp}{uuid.uuid4().hex[:6].upper()}"


@transaction.atomic
def mark_paid(order, *, trade_no="", amount=None, source="notify", raw_data=None):
    """
    标记订单已支付

    Args:
        order: 订单实例（内部会重新加锁读取）
        trade_no: 支付宝交易号
        amount: 实付金额，缺省取订单总金额
        source: 流水来源（notify / sync / reconcile）
        raw_data: 支付宝原始报文

    Returns:
        Order: 最新的订单实例；非待付款状态不做变更，保证幂等
    """
    locked = Order.objects.select_for_update().get(pk=order.pk)
    if locked.status != "pending":
        logger.info("订单无需标记支付: order_no={}, status={}", locked.order_no, locked.status)
        return locked

    from_status = locked.status
    locked.status = "paid"
    locked.paid_at = timezone.now()
    locked.save(update_fields=["status", "paid_at"])

    PaymentRecord.objects.create(
        order=locked,
        trade_no=trade_no,
        amount=amount if amount is not None else locked.total_amount,
        status="success",
        source=source,
        raw_data=raw_data or {},
    )
    _log_status(locked, from_status, "paid", remark="支付成功")
    _notify(locked, "order_paid", {"order_no": locked.order_no})

    logger.info("订单已支付: order_no={}, trade_no={}, source={}", locked.order_no, trade_no, source)
    return locked


@transaction.atomic
def ship_order(order, *, operator="system", company="顺丰速运", shipment_type="original"):
    """
    订单发货

    仅 paid 状态可发货；发货时写入自动确认收货时间。

    Args:
        order: 订单实例
        operator: 操作者（system / admin）
        company: 物流公司
        shipment_type: 发货类型（original / exchange）

    Returns:
        Order: 最新的订单实例；非已付款状态不做变更，保证幂等
    """
    locked = Order.objects.select_for_update().get(pk=order.pk)
    if locked.status != "paid":
        logger.info("订单无需发货: order_no={}, status={}", locked.order_no, locked.status)
        return locked

    now = timezone.now()
    from_status = locked.status
    locked.status = "shipped"
    locked.shipped_at = now
    locked.auto_confirm_at = now + timedelta(hours=settings.SHOP_AUTO_CONFIRM_HOURS)
    locked.save(update_fields=["status", "shipped_at", "auto_confirm_at"])

    shipment = Shipment.objects.create(
        order=locked,
        shipment_type=shipment_type,
        company=company,
        tracking_no=_generate_tracking_no(),
        shipped_at=now,
    )
    _log_status(locked, from_status, "shipped", operator, remark=f"运单号 {shipment.tracking_no}")
    _notify(locked, "order_shipped", {"order_no": locked.order_no, "tracking_no": shipment.tracking_no})

    logger.info("订单已发货: order_no={}, tracking_no={}", locked.order_no, shipment.tracking_no)
    return locked


@transaction.atomic
def confirm_receipt(order, *, operator="user"):
    """
    确认收货

    仅 shipped 状态可确认收货，重复调用不重复写日志。

    Args:
        order: 订单实例
        operator: 操作者（user / system 自动确认）

    Returns:
        Order: 最新的订单实例
    """
    locked = Order.objects.select_for_update().get(pk=order.pk)
    if locked.status != "shipped":
        logger.info("订单无需确认收货: order_no={}, status={}", locked.order_no, locked.status)
        return locked

    from_status = locked.status
    locked.status = "completed"
    locked.completed_at = timezone.now()
    locked.save(update_fields=["status", "completed_at"])

    _log_status(locked, from_status, "completed", operator, remark="确认收货")
    _notify(locked, "order_completed", {"order_no": locked.order_no})

    logger.info("订单已确认收货: order_no={}, operator={}", locked.order_no, operator)
    return locked


@transaction.atomic
def refund(order, *, operator="system", amount=None, remark=""):
    """
    订单退款完成

    pending / paid / shipped / completed 均可退款；未发货订单回滚库存与销量，
    已发货订单不回滚（商品已在用户手中）。

    Args:
        order: 订单实例
        operator: 操作者（system / admin）
        amount: 退款金额，缺省取订单总金额
        remark: 退款备注（售后单号或原因）

    Returns:
        Order: 最新的订单实例；已退款订单直接返回，保证幂等
    """
    locked = Order.objects.select_for_update().get(pk=order.pk)
    if locked.status == "refunded":
        logger.info("订单已退款，跳过: order_no={}", locked.order_no)
        return locked
    if locked.status not in ("pending", "paid", "shipped", "completed"):
        logger.warning("订单状态不允许退款: order_no={}, status={}", locked.order_no, locked.status)
        return locked

    from_status = locked.status
    rollback_stock = from_status in ("pending", "paid")

    locked.status = "refunded"
    locked.after_sale_status = "refunded"
    locked.save(update_fields=["status", "after_sale_status"])

    if rollback_stock:
        for product_id, quantity in locked.items.values_list("product_id", "quantity"):
            Product.objects.filter(pk=product_id).update(
                stock=F("stock") + quantity,
                sales_count=F("sales_count") - quantity,
            )

    _log_status(locked, from_status, "refunded", operator, remark=remark or "订单退款")
    _notify(
        locked,
        "order_refunded",
        {"order_no": locked.order_no, "amount": str(amount if amount is not None else locked.total_amount)},
    )

    logger.info(
        "订单已退款: order_no={}, from_status={}, rollback_stock={}", locked.order_no, from_status, rollback_stock
    )
    return locked


# 物流轨迹模板：与 settings.SHOP_LOGISTICS_TIMELINE 按时间先后一一对应
LOGISTICS_NODE_TEMPLATES = [
    ("in_transit", "已揽收", "快件已由{company}揽收"),
    ("in_transit", "运输中", "快件已发出，正在运往目的地"),
    ("delivering", "派送中", "快件已到达派送点，正在派送"),
    ("delivered", "已签收", "快件已签收，感谢使用{company}"),
]


def get_logistics_trajectory(shipment):
    """
    推导物流轨迹

    物流节点不落库：按 shipped_at + SHOP_LOGISTICS_TIMELINE 计算，
    只返回时间已到的节点（最新在前），并把 Shipment.status 同步到最新阶段。

    Args:
        shipment: 发货单实例

    Returns:
        list[dict]: 节点列表，每项含 time（ISO 字符串）、status、title、description
    """
    timeline = sorted(settings.SHOP_LOGISTICS_TIMELINE)
    now = timezone.now()
    nodes = []
    latest_status = shipment.status

    for minutes, (node_status, title, description) in zip(timeline, LOGISTICS_NODE_TEMPLATES, strict=False):
        node_time = shipment.shipped_at + timedelta(minutes=minutes)
        if node_time > now:
            break
        nodes.append(
            {
                "time": node_time.isoformat(),
                "status": node_status,
                "title": title,
                "description": description.format(company=shipment.company),
            }
        )
        latest_status = node_status

    if latest_status != shipment.status:
        Shipment.objects.filter(pk=shipment.pk).update(status=latest_status)
        shipment.status = latest_status

    nodes.reverse()
    return nodes


@transaction.atomic
def create_review(order, *, order_item_id, rating, content="", images=None, is_anonymous=False):
    """
    创建订单评价

    仅已完成订单可评价；订单项必须属于该订单，且每个订单项只能评价一次。
    评价写入与商品评分统计在同一事务内完成，统计使用 F 表达式避免并发覆盖。

    Args:
        order: 订单实例（内部会重新加锁读取）
        order_item_id: 订单项 ID
        rating: 评分（1~5）
        content: 评价内容
        images: 评价图片 URL 列表
        is_anonymous: 是否匿名

    Returns:
        Review: 新建的评价实例

    Raises:
        ValueError: 订单未完成、订单项不存在或已评价
    """
    locked = Order.objects.select_for_update().get(pk=order.pk)
    if locked.status != "completed":
        raise ValueError("仅已完成订单可评价")

    try:
        item = locked.items.get(pk=order_item_id)
    except OrderItem.DoesNotExist:
        raise ValueError("订单项不存在") from None

    if Review.objects.filter(order_item=item).exists():
        raise ValueError("该商品已评价")

    review = Review.objects.create(
        order_item=item,
        user=locked.user,
        product=item.product,
        rating=rating,
        content=content,
        images=images or [],
        is_anonymous=is_anonymous,
    )
    Product.objects.filter(pk=item.product_id).update(
        rating_sum=F("rating_sum") + rating,
        rating_count=F("rating_count") + 1,
        review_count=F("review_count") + 1,
    )

    logger.info("订单评价已提交: order_no={}, order_item_id={}, rating={}", locked.order_no, order_item_id, rating)
    return review


def get_review_summary(product):
    """
    商品评分汇总

    平均分与评价数直接取商品冗余统计，星级分布用 1 条聚合查询得出。

    Args:
        product: 商品实例

    Returns:
        dict: rating_avg / rating_count / review_count / distribution（5~1 星各档数量）
    """
    rows = Review.objects.filter(product=product).values("rating").annotate(total=Count("id"))
    distribution = {str(star): 0 for star in range(5, 0, -1)}
    for row in rows:
        distribution[str(row["rating"])] = row["total"]

    return {
        "rating_avg": product.rating_avg,
        "rating_count": product.rating_count,
        "review_count": product.review_count,
        "distribution": distribution,
    }
