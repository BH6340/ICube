"""
商城履约服务层单元测试

覆盖订单主链路：支付落库、发货、确认收货、退款，重点验证：
    1. 状态流转与时间字段写入
    2. 支付流水与状态日志落库
    3. 重复调用的幂等性
    4. 未发货退款回滚库存 / 已发货退款不回滚
"""

from datetime import timedelta

from apps.shop.models import AfterSale, OrderItem, OrderStatusLog, PaymentRecord, Shipment
from apps.shop.services import confirm_receipt, mark_paid, refund, ship_order
from apps.shop.tests.base import ShopBaseTestCase


class OrderServiceTestBase(ShopBaseTestCase):
    """服务层测试公共辅助"""

    def create_order_with_items(self, status="pending", quantity=2):
        """创建带订单项的订单"""
        order = self.create_test_order(status=status, total_amount=self.product.price * quantity)
        OrderItem.objects.create(
            order=order,
            product=self.product,
            price=self.product.price,
            quantity=quantity,
            selected_spec={},
        )
        return order

    def deduct_stock(self, quantity=2):
        """模拟下单时的库存扣减"""
        self.product.stock -= quantity
        self.product.sales_count += quantity
        self.product.save()


class MarkPaidServiceTest(OrderServiceTestBase):
    """支付落库服务测试"""

    def test_mark_paid_pending_order(self):
        """pending 订单支付后写入 paid、支付流水与状态日志"""
        order = self.create_order_with_items()
        result = mark_paid(
            order, trade_no="2026121022001", source="notify", raw_data={"trade_status": "TRADE_SUCCESS"}
        )

        self.assertEqual(result.status, "paid")
        self.assertIsNotNone(result.paid_at)
        payment = PaymentRecord.objects.get(order=order)
        self.assertEqual(payment.trade_no, "2026121022001")
        self.assertEqual(payment.source, "notify")
        self.assertEqual(payment.amount, order.total_amount)
        self.assertTrue(OrderStatusLog.objects.filter(order=order, to_status="paid").exists())

    def test_mark_paid_is_idempotent(self):
        """重复标记支付不产生第二条流水与日志"""
        order = self.create_order_with_items()
        mark_paid(order, trade_no="T1")
        mark_paid(order, trade_no="T2")

        self.assertEqual(PaymentRecord.objects.filter(order=order).count(), 1)
        self.assertEqual(OrderStatusLog.objects.filter(order=order, to_status="paid").count(), 1)

    def test_mark_paid_ignores_non_pending_order(self):
        """非待付款订单不会被标记为已支付"""
        order = self.create_order_with_items(status="cancelled")
        result = mark_paid(order)

        self.assertEqual(result.status, "cancelled")
        self.assertFalse(PaymentRecord.objects.filter(order=order).exists())


class ShipOrderServiceTest(OrderServiceTestBase):
    """发货服务测试"""

    def test_ship_paid_order(self):
        """已付款订单发货后生成物流单并写入自动确认时间"""
        order = self.create_order_with_items(status="paid")
        result = ship_order(order)

        self.assertEqual(result.status, "shipped")
        self.assertIsNotNone(result.shipped_at)
        shipment = Shipment.objects.get(order=order)
        self.assertEqual(shipment.shipment_type, "original")
        self.assertEqual(shipment.status, "in_transit")
        self.assertTrue(shipment.tracking_no.startswith("SF"))
        self.assertEqual(result.auto_confirm_at - result.shipped_at, timedelta(hours=24))

    def test_ship_is_idempotent(self):
        """重复发货不生成第二条物流单与日志"""
        order = self.create_order_with_items(status="paid")
        ship_order(order)
        ship_order(order)

        self.assertEqual(Shipment.objects.filter(order=order).count(), 1)
        self.assertEqual(OrderStatusLog.objects.filter(order=order, to_status="shipped").count(), 1)

    def test_ship_pending_order_ignored(self):
        """待付款订单不可发货"""
        order = self.create_order_with_items(status="pending")
        result = ship_order(order)

        self.assertEqual(result.status, "pending")
        self.assertFalse(Shipment.objects.filter(order=order).exists())


class ConfirmReceiptServiceTest(OrderServiceTestBase):
    """确认收货服务测试"""

    def test_confirm_shipped_order(self):
        """已发货订单确认收货后变为已完成"""
        order = self.create_order_with_items(status="shipped")
        result = confirm_receipt(order)

        self.assertEqual(result.status, "completed")
        self.assertIsNotNone(result.completed_at)
        self.assertTrue(OrderStatusLog.objects.filter(order=order, to_status="completed").exists())

    def test_confirm_is_idempotent(self):
        """重复确认收货不改变完成时间、不重复写日志"""
        order = self.create_order_with_items(status="shipped")
        first = confirm_receipt(order)
        completed_at = first.completed_at
        second = confirm_receipt(order)

        self.assertEqual(second.completed_at, completed_at)
        self.assertEqual(OrderStatusLog.objects.filter(order=order, to_status="completed").count(), 1)

    def test_confirm_unshipped_order_ignored(self):
        """未发货订单不可确认收货"""
        order = self.create_order_with_items(status="paid")
        result = confirm_receipt(order)

        self.assertEqual(result.status, "paid")
        self.assertFalse(OrderStatusLog.objects.filter(order=order, to_status="completed").exists())


class RefundServiceTest(OrderServiceTestBase):
    """退款服务测试"""

    def test_refund_unshipped_order_rolls_back_stock(self):
        """未发货订单退款后库存与销量回滚"""
        initial_stock = self.product.stock
        initial_sales = self.product.sales_count
        self.deduct_stock(quantity=2)
        order = self.create_order_with_items(status="paid")

        result = refund(order, remark="售后单 AS20261210001")

        self.assertEqual(result.status, "refunded")
        self.assertEqual(result.after_sale_status, "refunded")
        self.product.refresh_from_db()
        self.assertEqual(self.product.stock, initial_stock)
        self.assertEqual(self.product.sales_count, initial_sales)
        self.assertTrue(OrderStatusLog.objects.filter(order=order, to_status="refunded").exists())

    def test_refund_shipped_order_keeps_stock(self):
        """已发货订单退款不回滚库存"""
        stock_before = self.product.stock
        order = self.create_order_with_items(status="shipped")

        refund(order)

        self.product.refresh_from_db()
        self.assertEqual(self.product.stock, stock_before)

    def test_refund_is_idempotent(self):
        """重复退款不重复写状态日志"""
        order = self.create_order_with_items(status="paid")
        refund(order)
        refund(order)

        self.assertEqual(OrderStatusLog.objects.filter(order=order, to_status="refunded").count(), 1)

    def test_refund_cancelled_order_ignored(self):
        """已取消订单不可退款"""
        order = self.create_order_with_items(status="cancelled")
        result = refund(order)

        self.assertEqual(result.status, "cancelled")


class ShopFulfillmentModelTest(ShopBaseTestCase):
    """新增模型基础行为测试"""

    def test_generate_after_sale_no(self):
        """售后单号以 AS 开头且不重复"""
        no1 = AfterSale.generate_after_sale_no()
        no2 = AfterSale.generate_after_sale_no()

        self.assertTrue(no1.startswith("AS"))
        self.assertEqual(len(no1), 24)
        self.assertNotEqual(no1, no2)

    def test_product_rating_avg(self):
        """商品平均评分按总和与次数计算"""
        self.assertEqual(self.product.rating_avg, 0)
        self.product.rating_sum = 9
        self.product.rating_count = 2
        self.assertEqual(self.product.rating_avg, 4.5)

    def test_order_new_fields_default(self):
        """订单新增字段默认值正确"""
        order = self.create_test_order()

        self.assertEqual(order.after_sale_status, "")
        self.assertIsNone(order.auto_confirm_at)
