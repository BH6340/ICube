"""
商城模块异步任务

提供以下异步任务：
    1. cancel_expired_order：订单超时未支付自动取消并回滚库存
    2. auto_ship_orders：支付超时的订单自动发货
    3. auto_confirm_receipt：发货后超过自动确认时间的订单自动确认收货
"""

from datetime import timedelta

from apps.shop.models import Order
from apps.shop.services import confirm_receipt, ship_order
from celery import shared_task
from django.conf import settings
from django.db import transaction
from django.db.models import F
from django.utils import timezone
from loguru import logger


@shared_task(bind=True, max_retries=1)
def cancel_expired_order(self, order_id):
    """
    订单超时未支付自动取消

    下单 30 分钟后检查订单状态，若仍为 pending 则自动取消并回滚库存。
    若订单已支付或已取消，则什么都不做。

    使用事务保证取消操作与库存回滚的原子性。

    Args:
        order_id: 订单 ID

    Returns:
        bool: 是否执行了取消操作
    """
    try:
        with transaction.atomic():
            order = Order.objects.select_for_update().get(id=order_id)

            if order.status != "pending":
                logger.info("订单无需取消，状态已变更: order_id={}, status={}", order_id, order.status)
                return False

            order.status = "cancelled"
            order.save()

            # 回滚库存和销量
            for item in order.items.all():
                item.product.stock = F("stock") + item.quantity
                item.product.sales_count = F("sales_count") - item.quantity
                item.product.save()

        logger.info("订单超时自动取消: order_id={}, order_no={}", order_id, order.order_no)
        return True

    except Order.DoesNotExist:
        logger.warning("订单不存在，跳过取消: order_id={}", order_id)
        return False

    except Exception as exc:
        logger.error("订单超时取消失败: order_id={}, exception={}", order_id, exc)
        if self.request.retries < self.max_retries:
            raise self.retry(exc=exc, countdown=60) from exc
        return False


@shared_task
def auto_ship_orders():
    """
    自动发货

    扫描支付时间超过 SHOP_AUTO_SHIP_MINUTES 的订单，逐单调用 ship_order 发货。
    单笔失败只记录日志，不影响其余订单；并发下由服务层行锁与状态判断保证幂等。

    Returns:
        int: 本次成功发货的订单数
    """
    deadline = timezone.now() - timedelta(minutes=settings.SHOP_AUTO_SHIP_MINUTES)
    order_ids = list(Order.objects.filter(status="paid", paid_at__lte=deadline).values_list("id", flat=True))

    shipped = 0
    for order_id in order_ids:
        try:
            order = Order.objects.get(id=order_id)
            if ship_order(order).status == "shipped":
                shipped += 1
        except Order.DoesNotExist:
            continue
        except Exception as exc:
            logger.error("自动发货失败: order_id={}, exception={}", order_id, exc)

    logger.info("自动发货任务完成: 待处理={}, 成功={}", len(order_ids), shipped)
    return shipped


@shared_task
def auto_confirm_receipt():
    """
    自动确认收货

    扫描已到 auto_confirm_at 的已发货订单，逐单调用 confirm_receipt 完成订单。
    单笔失败只记录日志，超时未确认的订单不会被重复处理（服务层幂等）。

    Returns:
        int: 本次自动确认收货的订单数
    """
    order_ids = list(
        Order.objects.filter(status="shipped", auto_confirm_at__lte=timezone.now()).values_list("id", flat=True)
    )

    completed = 0
    for order_id in order_ids:
        try:
            order = Order.objects.get(id=order_id)
            if confirm_receipt(order, operator="system").status == "completed":
                completed += 1
        except Order.DoesNotExist:
            continue
        except Exception as exc:
            logger.error("自动确认收货失败: order_id={}, exception={}", order_id, exc)

    logger.info("自动确认收货任务完成: 待处理={}, 成功={}", len(order_ids), completed)
    return completed
