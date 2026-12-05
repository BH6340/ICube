"""
商城模块异步任务

提供以下异步任务：
    1. cancel_expired_order：订单超时未支付自动取消并回滚库存
"""

from apps.shop.models import Order
from celery import shared_task
from django.db import transaction
from django.db.models import F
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
