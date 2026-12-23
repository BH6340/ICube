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

P3 补充（售后全流程）：
    - create_after_sale / cancel_after_sale / submit_return_tracking: 用户侧操作
    - approve_after_sale / reject_after_sale / process_after_sale_refund /
      mark_after_sale_refunded / reship_exchange: 管理端操作
    - get_after_sale_progress: 售后进度节点

P5 补充：
    - get_product_cache_version / invalidate_product_cache: 商品缓存版本号管理

设计要点：
    - **行锁串行化**：每个方法先 select_for_update 锁定订单，防止并发重复流转
    - **幂等**：已处于目标状态时直接返回，不重复写流水、日志与通知
    - **全量留痕**：每次状态变更写 OrderStatusLog，并发送站内通知
"""

import uuid
from datetime import timedelta
from decimal import Decimal

from apps.notifications.services import NotificationService
from apps.shop.alipay_config import refund_alipay_trade
from apps.shop.models import AfterSale, Order, OrderItem, OrderStatusLog, PaymentRecord, Product, Review, Shipment
from django.conf import settings
from django.core.cache import cache
from django.db import transaction
from django.db.models import Count, F
from django.utils import timezone
from loguru import logger

# 商品缓存版本号 key：商品/库存/评价变更时更新版本号，使旧缓存自然失效
PRODUCT_CACHE_VERSION_KEY = "shop:product:version"
PRODUCT_DETAIL_TTL = 600  # 商品详情缓存 10 分钟
PRODUCT_LIST_TTL = 300  # 商品列表缓存 5 分钟
PRODUCT_LIST_TTL_JITTER = 60  # 列表缓存过期随机抖动上限（秒）

# 商品分类树缓存
CATEGORY_CACHE_VERSION_KEY = "shop:category:version"
CATEGORY_TTL = 600  # 分类树缓存 10 分钟

# 评价汇总缓存
REVIEW_SUMMARY_VERSION_KEY = "shop:review:summary:version"
REVIEW_SUMMARY_TTL = 600  # 评价评分汇总缓存 10 分钟


def get_product_cache_version():
    """获取商品缓存版本号，未初始化时返回 0"""
    return cache.get(PRODUCT_CACHE_VERSION_KEY) or "0"


def invalidate_product_cache():
    """商品数据变更后更新缓存版本号，使商品详情与列表缓存失效"""
    cache.set(PRODUCT_CACHE_VERSION_KEY, uuid.uuid4().hex[:12], timeout=None)


def get_category_cache_version():
    """获取商品分类缓存版本号，未初始化时返回 0"""
    return cache.get(CATEGORY_CACHE_VERSION_KEY) or "0"


def invalidate_category_cache():
    """商品分类变更后更新缓存版本号，使分类树缓存失效"""
    cache.set(CATEGORY_CACHE_VERSION_KEY, uuid.uuid4().hex[:12], timeout=None)


def get_review_summary_cache_version():
    """获取评价汇总缓存版本号，未初始化时返回 0"""
    return cache.get(REVIEW_SUMMARY_VERSION_KEY) or "0"


def invalidate_review_summary_cache():
    """评价新增或删除后更新缓存版本号，使评分汇总缓存失效"""
    cache.set(REVIEW_SUMMARY_VERSION_KEY, uuid.uuid4().hex[:12], timeout=None)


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
        invalidate_product_cache()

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
    invalidate_product_cache()
    invalidate_review_summary_cache()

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
    cache_key = f"shop:review:summary:{get_review_summary_cache_version()}:{product.id}"
    cached = cache.get(cache_key)
    if cached is not None:
        return cached

    rows = Review.objects.filter(product=product).values("rating").annotate(total=Count("id"))
    distribution = {str(star): 0 for star in range(5, 0, -1)}
    for row in rows:
        distribution[str(row["rating"])] = row["total"]

    summary = {
        "rating_avg": product.rating_avg,
        "rating_count": product.rating_count,
        "review_count": product.review_count,
        "distribution": distribution,
    }
    cache.set(cache_key, summary, timeout=REVIEW_SUMMARY_TTL)
    return summary


# 售后单进行中的状态：同一订单项同时只允许存在一条
AFTER_SALE_ACTIVE_STATUSES = ("applying", "approved", "returning", "returned", "refunding", "reshipping")


def _sync_order_after_sale_status(order, status):
    """同步订单冗余的售后状态字段，便于订单列表直接展示"""
    Order.objects.filter(pk=order.pk).update(after_sale_status=status)
    order.after_sale_status = status


@transaction.atomic
def create_after_sale(order, *, order_item_id, type, reason, description="", images=None, refund_amount=None):
    """
    提交售后申请

    仅已支付及之后状态的订单可申请；按订单项发起，同一订单项同时只允许一条进行中的售后单。
    换货不涉及退款金额；仅退款与退货退款默认按订单项实付金额退款，且不超过该金额。

    Args:
        order: 订单实例（内部会重新加锁读取）
        order_item_id: 订单项 ID
        type: 售后类型（refund_only / return_refund / exchange）
        reason: 售后原因
        description: 问题描述
        images: 凭证图片 URL 列表
        refund_amount: 申请退款金额（缺省取订单项实付金额）

    Returns:
        AfterSale: 新建的售后单

    Raises:
        ValueError: 订单状态不支持、订单项不存在或已有进行中的售后
    """
    locked = Order.objects.select_for_update().get(pk=order.pk)
    if locked.status not in ("paid", "shipped", "completed"):
        raise ValueError("当前订单状态不支持申请售后")
    if type not in ("refund_only", "return_refund", "exchange"):
        raise ValueError("售后类型不正确")

    try:
        item = locked.items.select_related("product").get(pk=order_item_id)
    except OrderItem.DoesNotExist:
        raise ValueError("订单项不存在") from None

    if AfterSale.objects.filter(order_item=item, status__in=AFTER_SALE_ACTIVE_STATUSES).exists():
        raise ValueError("该商品已有进行中的售后申请")

    item_total = item.price * item.quantity
    if type == "exchange":
        refund_amount = None
    else:
        refund_amount = item_total if refund_amount is None else Decimal(str(refund_amount))
        if refund_amount <= 0 or refund_amount > item_total:
            raise ValueError("退款金额需大于 0 且不超过商品实付金额")

    after_sale = AfterSale.objects.create(
        after_sale_no=AfterSale.generate_after_sale_no(),
        order=locked,
        order_item=item,
        user=locked.user,
        type=type,
        reason=reason,
        description=description,
        images=images or [],
        refund_amount=refund_amount,
    )
    _sync_order_after_sale_status(locked, "applying")
    logger.info(
        "售后申请已提交: after_sale_no={}, order_no={}, type={}", after_sale.after_sale_no, locked.order_no, type
    )
    return after_sale


@transaction.atomic
def cancel_after_sale(after_sale, *, operator="user"):
    """
    撤销售后申请

    仅 applying / approved 阶段可由用户撤销，撤销后售后单关闭。

    Args:
        after_sale: 售后单实例
        operator: 操作者（user）

    Returns:
        AfterSale: 最新的售后单实例

    Raises:
        ValueError: 当前状态不允许撤销
    """
    locked = AfterSale.objects.select_for_update().get(pk=after_sale.pk)
    if locked.status not in ("applying", "approved"):
        raise ValueError("当前状态不允许撤销售后")

    from_status = locked.status
    locked.status = "closed"
    locked.closed_at = timezone.now()
    locked.save(update_fields=["status", "closed_at", "updated_at"])
    _sync_order_after_sale_status(locked.order, "closed")
    logger.info(
        "售后已撤销: after_sale_no={}, from_status={}, operator={}", locked.after_sale_no, from_status, operator
    )
    return locked


@transaction.atomic
def submit_return_tracking(after_sale, *, return_company, return_tracking_no):
    """
    填写退回物流

    仅「待寄回」状态可提交，提交后进入「已寄回」，等待商家确认并退款或重发。

    Args:
        after_sale: 售后单实例
        return_company: 退回物流公司
        return_tracking_no: 退回运单号

    Returns:
        AfterSale: 最新的售后单实例

    Raises:
        ValueError: 当前状态不允许填写或物流信息为空
    """
    locked = AfterSale.objects.select_for_update().get(pk=after_sale.pk)
    if locked.status != "returning":
        raise ValueError("当前状态不允许填写退回物流")
    if not (return_company or "").strip() or not (return_tracking_no or "").strip():
        raise ValueError("请填写退回物流公司与运单号")

    locked.return_company = return_company.strip()
    locked.return_tracking_no = return_tracking_no.strip()
    locked.status = "returned"
    locked.save(update_fields=["return_company", "return_tracking_no", "status", "updated_at"])
    _sync_order_after_sale_status(locked.order, "returned")
    logger.info("退回物流已填写: after_sale_no={}, tracking_no={}", locked.after_sale_no, locked.return_tracking_no)
    return locked


@transaction.atomic
def approve_after_sale(after_sale, *, admin_remark=""):
    """
    管理端同意售后

    仅退款同意后进入 approved，等待执行退款；退货退款与换货同意后进入 returning，
    等待用户寄回商品。

    Args:
        after_sale: 售后单实例
        admin_remark: 处理备注

    Returns:
        AfterSale: 最新的售后单实例

    Raises:
        ValueError: 仅待审核的售后单可同意
    """
    locked = AfterSale.objects.select_for_update().get(pk=after_sale.pk)
    if locked.status != "applying":
        raise ValueError("仅待审核的售后单可同意")

    next_status = "returning" if locked.type in ("return_refund", "exchange") else "approved"
    locked.status = next_status
    if admin_remark:
        locked.admin_remark = admin_remark
    locked.save(update_fields=["status", "admin_remark", "updated_at"])
    _sync_order_after_sale_status(locked.order, next_status)
    NotificationService.create(
        recipient_id=locked.user_id,
        type="after_sale_approved",
        target_id=locked.order_id,
        extra={"after_sale_no": locked.after_sale_no, "order_no": locked.order.order_no},
    )
    logger.info("售后已同意: after_sale_no={}, next_status={}", locked.after_sale_no, next_status)
    return locked


@transaction.atomic
def reject_after_sale(after_sale, *, admin_remark=""):
    """
    管理端拒绝售后

    Args:
        after_sale: 售后单实例
        admin_remark: 拒绝原因

    Returns:
        AfterSale: 最新的售后单实例

    Raises:
        ValueError: 仅待审核的售后单可拒绝
    """
    locked = AfterSale.objects.select_for_update().get(pk=after_sale.pk)
    if locked.status != "applying":
        raise ValueError("仅待审核的售后单可拒绝")

    locked.status = "rejected"
    locked.closed_at = timezone.now()
    locked.admin_remark = admin_remark
    locked.save(update_fields=["status", "closed_at", "admin_remark", "updated_at"])
    _sync_order_after_sale_status(locked.order, "rejected")
    NotificationService.create(
        recipient_id=locked.user_id,
        type="after_sale_rejected",
        target_id=locked.order_id,
        extra={"after_sale_no": locked.after_sale_no, "order_no": locked.order.order_no, "remark": admin_remark},
    )
    logger.info("售后已拒绝: after_sale_no={}, remark={}", locked.after_sale_no, admin_remark)
    return locked


@transaction.atomic
def process_after_sale_refund(after_sale, *, operator="admin", remark=""):
    """
    执行售后退款

    仅退款在 approved 阶段执行，退货退款在 returned 阶段执行。
    先置为 refunding 再调用支付宝退款（out_request_no=售后单号保证幂等）；
    退款失败保持 refunding 并记录原因，可由管理端重试或人工标记已退款。

    Args:
        after_sale: 售后单实例
        operator: 操作者（admin）
        remark: 退款原因

    Returns:
        AfterSale: 最新的售后单实例（失败时 status 仍为 refunding）

    Raises:
        ValueError: 售后类型或状态不允许退款
    """
    locked = AfterSale.objects.select_for_update().get(pk=after_sale.pk)
    if locked.type == "refund_only":
        if locked.status not in ("approved", "refunding"):
            raise ValueError("仅已同意的仅退款售后单可执行退款")
    elif locked.type == "return_refund":
        if locked.status not in ("returned", "refunding"):
            raise ValueError("仅已寄回的退货退款售后单可执行退款")
    else:
        raise ValueError("换货售后单不支持退款")

    amount = (
        locked.refund_amount
        if locked.refund_amount is not None
        else locked.order_item.price * locked.order_item.quantity
    )
    locked.status = "refunding"
    locked.save(update_fields=["status", "updated_at"])
    _sync_order_after_sale_status(locked.order, "refunding")

    result = refund_alipay_trade(
        locked.order.order_no,
        amount,
        out_request_no=locked.after_sale_no,
        refund_reason=remark or locked.reason,
    )
    if result and result.get("code") == "10000":
        locked.status = "refunded"
        locked.closed_at = timezone.now()
        locked.alipay_refund_no = result.get("trade_no") or locked.after_sale_no
        locked.admin_remark = remark or "支付宝退款成功"
        locked.save(update_fields=["status", "closed_at", "alipay_refund_no", "admin_remark", "updated_at"])
        _sync_order_after_sale_status(locked.order, "refunded")
        refund(locked.order, operator=operator, amount=amount, remark=locked.after_sale_no)
        NotificationService.create(
            recipient_id=locked.user_id,
            type="after_sale_refunded",
            target_id=locked.order_id,
            extra={"after_sale_no": locked.after_sale_no, "order_no": locked.order.order_no, "amount": str(amount)},
        )
        logger.info("售后退款成功: after_sale_no={}, amount={}", locked.after_sale_no, amount)
    else:
        error_msg = (result or {}).get("sub_msg") or (result or {}).get("msg") or "支付宝退款失败"
        locked.admin_remark = error_msg[:200]
        locked.save(update_fields=["admin_remark", "updated_at"])
        logger.warning("售后退款失败，保持退款中: after_sale_no={}, msg={}", locked.after_sale_no, error_msg)
    return locked


@transaction.atomic
def mark_after_sale_refunded(after_sale, *, admin_remark=""):
    """
    人工标记售后已退款

    兜底场景：支付宝退款接口权限不足或异常时，管理端确认线下退款后标记完成，
    同步更新订单为已退款并回滚未发货库存。

    Args:
        after_sale: 售后单实例
        admin_remark: 处理备注

    Returns:
        AfterSale: 最新的售后单实例

    Raises:
        ValueError: 售后类型或状态不允许标记
    """
    locked = AfterSale.objects.select_for_update().get(pk=after_sale.pk)
    if locked.type not in ("refund_only", "return_refund"):
        raise ValueError("换货售后单不支持退款")
    if locked.status not in ("approved", "returned", "refunding"):
        raise ValueError("当前状态不允许标记已退款")

    amount = (
        locked.refund_amount
        if locked.refund_amount is not None
        else locked.order_item.price * locked.order_item.quantity
    )
    locked.status = "refunded"
    locked.closed_at = timezone.now()
    locked.alipay_refund_no = locked.alipay_refund_no or locked.after_sale_no
    locked.admin_remark = admin_remark or "人工标记已退款"
    locked.save(update_fields=["status", "closed_at", "alipay_refund_no", "admin_remark", "updated_at"])
    _sync_order_after_sale_status(locked.order, "refunded")
    refund(locked.order, operator="admin", amount=amount, remark=locked.after_sale_no)
    NotificationService.create(
        recipient_id=locked.user_id,
        type="after_sale_refunded",
        target_id=locked.order_id,
        extra={"after_sale_no": locked.after_sale_no, "order_no": locked.order.order_no, "amount": str(amount)},
    )
    logger.info("售后已人工标记退款: after_sale_no={}, amount={}", locked.after_sale_no, amount)
    return locked


@transaction.atomic
def reship_exchange(after_sale, *, company="顺丰速运", admin_remark=""):
    """
    换货重发

    为订单创建一条 exchange 类型发货单，订单回到已发货状态并重置自动确认收货时间，
    用户可重新确认收货与评价；售后单进入 reshipped 并关闭。

    Args:
        after_sale: 售后单实例
        company: 物流公司
        admin_remark: 处理备注

    Returns:
        AfterSale: 最新的售后单实例

    Raises:
        ValueError: 非换货售后单或状态不允许重发
    """
    locked = AfterSale.objects.select_for_update().get(pk=after_sale.pk)
    if locked.type != "exchange":
        raise ValueError("仅换货售后单可重发")
    if locked.status not in ("returned", "reshipping"):
        raise ValueError("仅已寄回的换货售后单可重发")

    now = timezone.now()
    order = Order.objects.select_for_update().get(pk=locked.order_id)
    from_status = order.status
    order.status = "shipped"
    order.shipped_at = now
    order.auto_confirm_at = now + timedelta(hours=settings.SHOP_AUTO_CONFIRM_HOURS)
    order.after_sale_status = "reshipped"
    order.save(update_fields=["status", "shipped_at", "auto_confirm_at", "after_sale_status"])

    shipment = Shipment.objects.create(
        order=order,
        shipment_type="exchange",
        company=company,
        tracking_no=_generate_tracking_no(),
        shipped_at=now,
    )
    _log_status(order, from_status, "shipped", operator="admin", remark=f"换货重发 运单号 {shipment.tracking_no}")

    locked.status = "reshipped"
    locked.closed_at = now
    if admin_remark:
        locked.admin_remark = admin_remark
    locked.save(update_fields=["status", "closed_at", "admin_remark", "updated_at"])

    NotificationService.create(
        recipient_id=order.user_id,
        type="after_sale_reshipped",
        target_id=order.id,
        extra={
            "after_sale_no": locked.after_sale_no,
            "order_no": order.order_no,
            "tracking_no": shipment.tracking_no,
        },
    )
    logger.info(
        "换货已重发: after_sale_no={}, order_no={}, tracking_no={}",
        locked.after_sale_no,
        order.order_no,
        shipment.tracking_no,
    )
    return locked


# 售后进度步骤定义（按类型给出流程节点）
AFTER_SALE_STEPS = {
    "refund_only": [("applying", "提交申请"), ("approved", "商家审核"), ("refunded", "退款完成")],
    "return_refund": [
        ("applying", "提交申请"),
        ("returning", "商家同意退货"),
        ("returned", "寄回商品"),
        ("refunded", "退款完成"),
    ],
    "exchange": [
        ("applying", "提交申请"),
        ("returning", "商家同意换货"),
        ("returned", "寄回商品"),
        ("reshipping", "换货重发"),
        ("reshipped", "换货完成"),
    ],
}

# 各类型售后实际状态对应的步骤下标
AFTER_SALE_STEP_INDEX = {
    "refund_only": {"applying": 0, "approved": 1, "refunding": 1, "refunded": 2},
    "return_refund": {"applying": 0, "returning": 1, "returned": 2, "refunding": 2, "refunded": 3},
    "exchange": {"applying": 0, "returning": 1, "returned": 2, "reshipping": 3, "reshipped": 4},
}


def get_after_sale_progress(after_sale):
    """
    生成售后进度节点

    Args:
        after_sale: 售后单实例

    Returns:
        list[dict]: 节点列表，每项含 status / label / done / current
    """
    status = after_sale.status
    if status == "rejected":
        return [
            {"status": "applying", "label": "提交申请", "done": True, "current": False},
            {"status": "rejected", "label": "已拒绝", "done": True, "current": True},
        ]
    if status == "closed":
        return [
            {"status": "applying", "label": "提交申请", "done": True, "current": False},
            {"status": "closed", "label": "已关闭", "done": True, "current": True},
        ]

    steps = AFTER_SALE_STEPS.get(after_sale.type, AFTER_SALE_STEPS["refund_only"])
    current_index = AFTER_SALE_STEP_INDEX.get(after_sale.type, {}).get(status, 0)
    return [
        {
            "status": step_status,
            "label": label,
            "done": index <= current_index,
            "current": index == current_index,
        }
        for index, (step_status, label) in enumerate(steps)
    ]
