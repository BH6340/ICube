"""
商城履约流程测试

覆盖 P1 的自动发货、物流轨迹、确认收货与自动确认：
    1. auto_ship_orders 只处理支付超时订单且幂等
    2. auto_confirm_receipt 只处理超过自动确认时间的订单
    3. 物流轨迹按配置时间线推导，最新在前并同步发货单状态
    4. 物流接口权限与返回结构，确认收货接口走服务层
"""

import uuid
from datetime import timedelta

from apps.shop.models import OrderItem, OrderStatusLog, Shipment
from apps.shop.services import get_logistics_trajectory
from apps.shop.tasks import auto_confirm_receipt, auto_ship_orders
from apps.shop.tests.base import ShopAPITestCase
from django.utils import timezone


class FulfillmentTestBase(ShopAPITestCase):
    """履约测试公共辅助"""

    def create_order_with_item(self, status="paid", quantity=1, **kwargs):
        """创建带订单项的订单"""
        order = self.create_test_order(status=status, total_amount=self.product.price * quantity, **kwargs)
        OrderItem.objects.create(
            order=order,
            product=self.product,
            price=self.product.price,
            quantity=quantity,
            selected_spec={},
        )
        return order

    def create_shipment(self, order, minutes_ago=0):
        """创建发货单，shipped_at 设为 N 分钟前"""
        return Shipment.objects.create(
            order=order,
            company="顺丰速运",
            tracking_no=f"SF{uuid.uuid4().hex[:12].upper()}",
            shipped_at=timezone.now() - timedelta(minutes=minutes_ago),
        )


class AutoShipTaskTest(FulfillmentTestBase):
    """自动发货任务测试"""

    def test_ship_paid_order_after_delay(self):
        """支付超过 5 分钟的订单自动发货"""
        order = self.create_order_with_item(status="paid", paid_at=timezone.now() - timedelta(minutes=6))

        result = auto_ship_orders.apply()

        self.assertEqual(result.result, 1)
        order.refresh_from_db()
        self.assertEqual(order.status, "shipped")
        self.assertTrue(Shipment.objects.filter(order=order).exists())

    def test_skip_recent_paid_order(self):
        """刚支付的订单不会被立即发货"""
        order = self.create_order_with_item(status="paid", paid_at=timezone.now())

        result = auto_ship_orders.apply()

        self.assertEqual(result.result, 0)
        order.refresh_from_db()
        self.assertEqual(order.status, "paid")
        self.assertFalse(Shipment.objects.filter(order=order).exists())

    def test_auto_ship_is_idempotent(self):
        """重复执行不重复发货"""
        order = self.create_order_with_item(status="paid", paid_at=timezone.now() - timedelta(minutes=6))
        auto_ship_orders.apply()
        auto_ship_orders.apply()

        self.assertEqual(Shipment.objects.filter(order=order).count(), 1)


class AutoConfirmReceiptTaskTest(FulfillmentTestBase):
    """自动确认收货任务测试"""

    def test_confirm_due_order(self):
        """到达自动确认时间的订单自动完成"""
        order = self.create_order_with_item(status="shipped")
        self.create_shipment(order)
        order.auto_confirm_at = timezone.now() - timedelta(minutes=1)
        order.save(update_fields=["auto_confirm_at"])

        result = auto_confirm_receipt.apply()

        self.assertEqual(result.result, 1)
        order.refresh_from_db()
        self.assertEqual(order.status, "completed")
        self.assertTrue(OrderStatusLog.objects.filter(order=order, to_status="completed", operator="system").exists())

    def test_skip_not_due_order(self):
        """未到自动确认时间的订单保持已发货"""
        order = self.create_order_with_item(status="shipped")
        self.create_shipment(order)
        order.auto_confirm_at = timezone.now() + timedelta(hours=1)
        order.save(update_fields=["auto_confirm_at"])

        result = auto_confirm_receipt.apply()

        self.assertEqual(result.result, 0)
        order.refresh_from_db()
        self.assertEqual(order.status, "shipped")


class LogisticsTrajectoryTest(FulfillmentTestBase):
    """物流轨迹推导测试"""

    def test_nodes_grow_with_timeline(self):
        """0/30/120/180 分钟依次出现 1~4 个节点"""
        cases = [(1, 1), (31, 2), (121, 3), (181, 4)]
        titles = ["已揽收", "运输中", "派送中", "已签收"]

        for minutes_ago, expected in cases:
            with self.subTest(minutes_ago=minutes_ago):
                order = self.create_order_with_item(status="shipped")
                shipment = self.create_shipment(order, minutes_ago=minutes_ago)
                nodes = get_logistics_trajectory(shipment)

                self.assertEqual(len(nodes), expected)
                self.assertEqual(nodes[0]["title"], titles[expected - 1])
                self.assertEqual(nodes[-1]["title"], "已揽收")

    def test_shipment_status_synced(self):
        """轨迹推导后发货单状态同步到最新阶段"""
        order = self.create_order_with_item(status="shipped")
        shipment = self.create_shipment(order, minutes_ago=181)

        get_logistics_trajectory(shipment)

        shipment.refresh_from_db()
        self.assertEqual(shipment.status, "delivered")


class LogisticsAPITest(FulfillmentTestBase):
    """物流接口测试"""

    def test_logistics_without_shipment(self):
        """未发货订单返回空发货单与空节点"""
        order = self.create_order_with_item(status="paid")

        response = self.client.get(f"/api/shop/orders/{order.id}/logistics/")

        self.assertEqual(response.status_code, 200)
        data = response.data["data"]
        self.assertIsNone(data["shipment"])
        self.assertEqual(data["nodes"], [])

    def test_logistics_with_shipment_and_cache(self):
        """已发货订单返回发货单与节点，重复请求命中缓存"""
        order = self.create_order_with_item(status="shipped")
        shipment = self.create_shipment(order, minutes_ago=31)

        response = self.client.get(f"/api/shop/orders/{order.id}/logistics/")
        self.assertEqual(response.status_code, 200)
        data = response.data["data"]
        self.assertEqual(data["shipment"]["tracking_no"], shipment.tracking_no)
        self.assertEqual(len(data["nodes"]), 2)

        again = self.client.get(f"/api/shop/orders/{order.id}/logistics/")
        self.assertEqual(again.data["data"]["nodes"], data["nodes"])

    def test_other_user_cannot_view_logistics(self):
        """其他用户无法查看订单物流"""
        order = self.create_order_with_item(status="shipped")
        self.authenticate(self.user2)

        response = self.client.get(f"/api/shop/orders/{order.id}/logistics/")

        self.assertEqual(response.status_code, 404)


class CompleteReceiptAPITest(FulfillmentTestBase):
    """确认收货接口测试"""

    def test_complete_via_api_writes_log(self):
        """确认收货接口走服务层并写入状态日志"""
        order = self.create_order_with_item(status="shipped")

        response = self.client.put(f"/api/shop/orders/{order.id}/complete/")

        self.assertEqual(response.status_code, 200)
        order.refresh_from_db()
        self.assertEqual(order.status, "completed")
        self.assertTrue(OrderStatusLog.objects.filter(order=order, to_status="completed", operator="user").exists())

    def test_complete_rejects_pending_order(self):
        """非已发货订单不可确认收货"""
        order = self.create_order_with_item(status="pending")

        response = self.client.put(f"/api/shop/orders/{order.id}/complete/")

        self.assertEqual(response.data.get("code"), 400)
