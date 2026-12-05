"""
shop 异步任务单元测试

测试：
    1. cancel_expired_order 超时 pending 订单自动取消
    2. 已支付订单不会被取消
    3. 已取消订单不会重复取消
    4. 不存在的订单不报错
    5. 取消后库存正确回滚
"""

from apps.shop.models import OrderItem
from apps.shop.tasks import cancel_expired_order
from apps.shop.tests.base import ShopBaseTestCase


class CancelExpiredOrderTaskTest(ShopBaseTestCase):
    """订单超时取消任务测试"""

    def _create_pending_order_with_items(self, product=None, quantity=2):
        """创建带订单项的 pending 订单（扣减库存）"""
        if product is None:
            product = self.product

        order = self.create_test_order(
            total_amount=product.price * quantity,
            status="pending",
        )

        OrderItem.objects.create(
            order=order,
            product=product,
            price=product.price,
            quantity=quantity,
            selected_spec="标准",
        )

        # 手动扣减库存，模拟下单时的状态
        product.stock -= quantity
        product.sales_count += quantity
        product.save()

        return order

    def test_cancel_pending_order(self):
        """超时未支付的 pending 订单被取消"""
        order = self._create_pending_order_with_items(quantity=3)

        result = cancel_expired_order.apply(args=[order.id])
        assert result.result is True

        order.refresh_from_db()
        assert order.status == "cancelled"

    def test_cancel_rolls_back_stock(self):
        """取消订单后库存和销量正确回滚"""
        initial_stock = self.product.stock
        initial_sales = self.product.sales_count
        order = self._create_pending_order_with_items(quantity=5)

        cancel_expired_order.apply(args=[order.id])

        self.product.refresh_from_db()
        assert self.product.stock == initial_stock
        assert self.product.sales_count == initial_sales

    def test_paid_order_not_cancelled(self):
        """已支付的订单不会被取消"""
        order = self.create_test_order(status="paid")

        result = cancel_expired_order.apply(args=[order.id])
        assert result.result is False

        order.refresh_from_db()
        assert order.status == "paid"

    def test_cancelled_order_not_double_cancelled(self):
        """已取消的订单不会重复处理"""
        order = self.create_test_order(status="cancelled")

        result = cancel_expired_order.apply(args=[order.id])
        assert result.result is False

        order.refresh_from_db()
        assert order.status == "cancelled"

    def test_nonexistent_order_returns_false(self):
        """不存在的订单返回 False，不报错"""
        result = cancel_expired_order.apply(args=[99999])
        assert result.result is False
        assert result.successful()

    def test_multiple_items_stock_rollback(self):
        """多商品订单取消后各商品库存都正确回滚"""
        initial_stock1 = self.product.stock
        initial_stock2 = self.product2.stock

        order = self.create_test_order(
            total_amount=self.product.price * 2 + self.product2.price * 3,
            status="pending",
        )

        OrderItem.objects.create(
            order=order, product=self.product, price=self.product.price, quantity=2, selected_spec="标准"
        )
        OrderItem.objects.create(
            order=order, product=self.product2, price=self.product2.price, quantity=3, selected_spec="标准"
        )

        # 模拟下单扣库存
        self.product.stock -= 2
        self.product.sales_count += 2
        self.product.save()
        self.product2.stock -= 3
        self.product2.sales_count += 3
        self.product2.save()

        cancel_expired_order.apply(args=[order.id])

        self.product.refresh_from_db()
        self.product2.refresh_from_db()
        assert self.product.stock == initial_stock1
        assert self.product2.stock == initial_stock2
