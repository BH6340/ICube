"""
商城售后功能测试

覆盖 P3 售后全流程：
    1. 售后申请校验（订单状态、订单项归属、重复申请、金额上限）
    2. 用户撤销与填写退回物流
    3. 管理端同意 / 拒绝 / 支付宝退款成功与失败 / 人工标记退款
    4. 仅退款、退货退款、换货三条完整链路
    5. 售后接口权限与进度节点
"""

from decimal import Decimal
from unittest.mock import patch

from apps.shop.models import OrderItem, OrderStatusLog, Shipment
from apps.shop.services import (
    approve_after_sale,
    cancel_after_sale,
    create_after_sale,
    get_after_sale_progress,
    mark_after_sale_refunded,
    process_after_sale_refund,
    reject_after_sale,
    reship_exchange,
    submit_return_tracking,
)
from apps.shop.tests.base import ShopAPITestCase


class AfterSaleTestBase(ShopAPITestCase):
    """售后测试公共辅助"""

    def create_order_with_item(self, status="paid", quantity=1):
        """创建带订单项的订单"""
        order = self.create_test_order(status=status, total_amount=self.product.price * quantity)
        item = OrderItem.objects.create(
            order=order,
            product=self.product,
            price=self.product.price,
            quantity=quantity,
            selected_spec={},
        )
        return order, item

    def make_after_sale(self, status="paid", type="refund_only", **kwargs):
        """直接创建售后单（用于管理端流程测试）"""
        order, item = self.create_order_with_item(status=status)
        after_sale = create_after_sale(order, order_item_id=item.id, type=type, reason="质量问题", **kwargs)
        return after_sale, order, item


class AfterSaleCreateTest(AfterSaleTestBase):
    """售后申请校验测试"""

    def test_create_refund_only_default_amount(self):
        """仅退款默认按订单项实付金额，订单售后状态同步为待审核"""
        order, item = self.create_order_with_item(status="paid", quantity=2)

        after_sale = create_after_sale(order, order_item_id=item.id, type="refund_only", reason="不想要了")

        self.assertEqual(after_sale.status, "applying")
        self.assertEqual(after_sale.refund_amount, self.product.price * 2)
        self.assertEqual(after_sale.user, self.user)
        order.refresh_from_db()
        self.assertEqual(order.after_sale_status, "applying")

    def test_create_exchange_ignores_refund_amount(self):
        """换货不产生退款金额"""
        order, item = self.create_order_with_item(status="shipped")

        after_sale = create_after_sale(
            order, order_item_id=item.id, type="exchange", reason="尺码不合适", refund_amount=Decimal("50.00")
        )

        self.assertIsNone(after_sale.refund_amount)

    def test_reject_pending_order(self):
        """待付款订单不支持售后"""
        order, item = self.create_order_with_item(status="pending")

        with self.assertRaises(ValueError):
            create_after_sale(order, order_item_id=item.id, type="refund_only", reason="不想要了")

    def test_reject_order_item_not_in_order(self):
        """订单项不属于该订单时拒绝"""
        order, _ = self.create_order_with_item(status="paid")
        _, other_item = self.create_order_with_item(status="paid")

        with self.assertRaises(ValueError):
            create_after_sale(order, order_item_id=other_item.id, type="refund_only", reason="不想要了")

    def test_reject_refund_amount_over_item_total(self):
        """退款金额超过订单项实付金额时拒绝"""
        order, item = self.create_order_with_item(status="paid")

        with self.assertRaises(ValueError):
            create_after_sale(
                order, order_item_id=item.id, type="refund_only", reason="质量问题", refund_amount=Decimal("999.00")
            )

    def test_reject_duplicate_active_after_sale(self):
        """同一订单项已有进行中的售后时禁止重复申请"""
        order, item = self.create_order_with_item(status="paid")
        create_after_sale(order, order_item_id=item.id, type="refund_only", reason="质量问题")

        with self.assertRaises(ValueError):
            create_after_sale(order, order_item_id=item.id, type="return_refund", reason="质量问题")

    def test_allow_new_after_sale_after_closed(self):
        """已关闭的售后单不阻塞再次申请"""
        order, item = self.create_order_with_item(status="paid")
        first = create_after_sale(order, order_item_id=item.id, type="refund_only", reason="质量问题")
        cancel_after_sale(first)

        second = create_after_sale(order, order_item_id=item.id, type="refund_only", reason="质量问题")

        self.assertNotEqual(first.after_sale_no, second.after_sale_no)
        self.assertEqual(second.status, "applying")


class AfterSaleUserActionTest(AfterSaleTestBase):
    """用户侧操作测试"""

    def test_cancel_applying_and_approved(self):
        """待审核与已同意阶段可撤销，撤销后关闭"""
        after_sale, order, _ = self.make_after_sale()
        result = cancel_after_sale(after_sale)
        self.assertEqual(result.status, "closed")
        self.assertIsNotNone(result.closed_at)
        order.refresh_from_db()
        self.assertEqual(order.after_sale_status, "closed")

        after_sale2, _, _ = self.make_after_sale()
        approve_after_sale(after_sale2)
        result2 = cancel_after_sale(after_sale2)
        self.assertEqual(result2.status, "closed")

    def test_cancel_rejected_after_returning(self):
        """待寄回阶段不允许撤销"""
        after_sale, _, _ = self.make_after_sale(type="return_refund")
        approve_after_sale(after_sale)
        after_sale.refresh_from_db()
        self.assertEqual(after_sale.status, "returning")

        with self.assertRaises(ValueError):
            cancel_after_sale(after_sale)

    def test_submit_return_tracking(self):
        """待寄回状态填写物流后进入已寄回"""
        after_sale, _, _ = self.make_after_sale(type="return_refund")
        approve_after_sale(after_sale)

        result = submit_return_tracking(after_sale, return_company="中通快递", return_tracking_no="ZT123456")

        self.assertEqual(result.status, "returned")
        self.assertEqual(result.return_company, "中通快递")
        self.assertEqual(result.return_tracking_no, "ZT123456")

    def test_submit_return_requires_returning_status(self):
        """仅待寄回状态可填写退回物流"""
        after_sale, _, _ = self.make_after_sale()

        with self.assertRaises(ValueError):
            submit_return_tracking(after_sale, return_company="中通快递", return_tracking_no="ZT123456")

    def test_submit_return_rejects_blank_tracking(self):
        """退回物流信息不能为空"""
        after_sale, _, _ = self.make_after_sale(type="refund_only")
        approve_after_sale(after_sale)

        with self.assertRaises(ValueError):
            submit_return_tracking(after_sale, return_company=" ", return_tracking_no="")


class AfterSaleAdminActionTest(AfterSaleTestBase):
    """管理端操作测试"""

    def test_approve_refund_only_goes_approved(self):
        """仅退款同意后进入已同意"""
        after_sale, _, _ = self.make_after_sale(type="refund_only")

        result = approve_after_sale(after_sale, admin_remark="同意")

        self.assertEqual(result.status, "approved")
        self.assertEqual(result.admin_remark, "同意")

    def test_approve_return_refund_goes_returning(self):
        """退货退款同意后进入待寄回"""
        after_sale, _, _ = self.make_after_sale(type="return_refund")

        result = approve_after_sale(after_sale)

        self.assertEqual(result.status, "returning")

    def test_approve_exchange_goes_returning(self):
        """换货同意后进入待寄回"""
        after_sale, _, _ = self.make_after_sale(type="exchange")

        result = approve_after_sale(after_sale)

        self.assertEqual(result.status, "returning")

    def test_reject_after_sale(self):
        """拒绝后状态为已拒绝并记录关闭时间"""
        after_sale, _, _ = self.make_after_sale()

        result = reject_after_sale(after_sale, admin_remark="不符合条件")

        self.assertEqual(result.status, "rejected")
        self.assertIsNotNone(result.closed_at)
        self.assertEqual(result.admin_remark, "不符合条件")

    def test_reject_only_applying(self):
        """仅待审核可拒绝"""
        after_sale, _, _ = self.make_after_sale()
        approve_after_sale(after_sale)

        with self.assertRaises(ValueError):
            reject_after_sale(after_sale)

    @patch("apps.shop.services.refund_alipay_trade")
    def test_process_refund_success(self, mock_refund):
        """仅退款成功后售后单与订单均变为已退款，未发货回滚库存"""
        mock_refund.return_value = {"code": "10000", "trade_no": "ALI123"}
        after_sale, order, _ = self.make_after_sale(status="paid", type="refund_only")
        self.product.stock = 99
        self.product.save()
        approve_after_sale(after_sale)

        result = process_after_sale_refund(after_sale)

        self.assertEqual(result.status, "refunded")
        self.assertEqual(result.alipay_refund_no, "ALI123")
        self.assertIsNotNone(result.closed_at)
        order.refresh_from_db()
        self.assertEqual(order.status, "refunded")
        self.product.refresh_from_db()
        self.assertEqual(self.product.stock, 100)
        mock_refund.assert_called_once_with(
            order.order_no,
            self.product.price,
            out_request_no=after_sale.after_sale_no,
            refund_reason=after_sale.reason,
        )

    @patch("apps.shop.services.refund_alipay_trade")
    def test_process_refund_failure_keeps_refunding(self, mock_refund):
        """支付宝退款失败保持退款中并记录原因"""
        mock_refund.return_value = {"code": "40004", "sub_msg": "业务处理失败"}
        after_sale, order, _ = self.make_after_sale(type="refund_only")
        approve_after_sale(after_sale)

        result = process_after_sale_refund(after_sale)

        self.assertEqual(result.status, "refunding")
        self.assertEqual(result.admin_remark, "业务处理失败")
        order.refresh_from_db()
        self.assertEqual(order.status, "paid")

    @patch("apps.shop.services.refund_alipay_trade")
    def test_retry_refund_after_failure(self, mock_refund):
        """退款失败后允许重试，重试成功进入已退款"""
        mock_refund.side_effect = [
            {"code": "40004", "sub_msg": "业务处理失败"},
            {"code": "10000", "trade_no": "ALI456"},
        ]
        after_sale, order, _ = self.make_after_sale(type="refund_only")
        approve_after_sale(after_sale)
        process_after_sale_refund(after_sale)

        result = process_after_sale_refund(after_sale)

        self.assertEqual(result.status, "refunded")
        order.refresh_from_db()
        self.assertEqual(order.status, "refunded")

    def test_mark_refunded_manually(self):
        """人工标记已退款兜底：订单同步退款并回滚库存"""
        after_sale, order, _ = self.make_after_sale(status="paid", type="refund_only")
        self.product.stock = 99
        self.product.save()
        approve_after_sale(after_sale)

        result = mark_after_sale_refunded(after_sale, admin_remark="线下退款")

        self.assertEqual(result.status, "refunded")
        self.assertEqual(result.alipay_refund_no, after_sale.after_sale_no)
        order.refresh_from_db()
        self.assertEqual(order.status, "refunded")
        self.product.refresh_from_db()
        self.assertEqual(self.product.stock, 100)

    @patch("apps.shop.services.refund_alipay_trade")
    def test_process_refund_requires_matching_status(self, mock_refund):
        """退货退款未寄回前不能执行退款；换货不支持退款"""
        mock_refund.return_value = {"code": "10000"}
        return_sale, _, _ = self.make_after_sale(type="return_refund")
        with self.assertRaises(ValueError):
            process_after_sale_refund(return_sale)

        exchange_sale, _, _ = self.make_after_sale(type="exchange")
        approve_after_sale(exchange_sale)
        submit_return_tracking(exchange_sale, return_company="顺丰", return_tracking_no="SF001")
        with self.assertRaises(ValueError):
            process_after_sale_refund(exchange_sale)


class AfterSaleFullFlowTest(AfterSaleTestBase):
    """三条售后完整链路测试"""

    @patch("apps.shop.services.refund_alipay_trade")
    def test_return_refund_full_flow(self, mock_refund):
        """退货退款：申请 → 同意 → 寄回 → 退款成功，已发货不回滚库存"""
        mock_refund.return_value = {"code": "10000", "trade_no": "ALI789"}
        after_sale, order, _ = self.make_after_sale(status="shipped", type="return_refund")
        self.product.stock = 99
        self.product.save()

        approve_after_sale(after_sale)
        submit_return_tracking(after_sale, return_company="顺丰", return_tracking_no="SF999")
        result = process_after_sale_refund(after_sale)

        self.assertEqual(result.status, "refunded")
        order.refresh_from_db()
        self.assertEqual(order.status, "refunded")
        self.product.refresh_from_db()
        self.assertEqual(self.product.stock, 99)

    def test_exchange_full_flow(self):
        """换货：申请 → 同意 → 寄回 → 重发 → 生成换货物流且订单可再次确认收货"""
        after_sale, order, _ = self.make_after_sale(status="completed", type="exchange")
        approve_after_sale(after_sale)
        submit_return_tracking(after_sale, return_company="顺丰", return_tracking_no="SF888")

        result = reship_exchange(after_sale, company="京东物流")

        self.assertEqual(result.status, "reshipped")
        self.assertIsNotNone(result.closed_at)
        order.refresh_from_db()
        self.assertEqual(order.status, "shipped")
        self.assertIsNotNone(order.auto_confirm_at)
        shipment = Shipment.objects.filter(order=order, shipment_type="exchange").first()
        self.assertIsNotNone(shipment)
        self.assertEqual(shipment.company, "京东物流")
        self.assertTrue(OrderStatusLog.objects.filter(order=order, to_status="shipped", operator="admin").exists())

    def test_reship_rejects_non_exchange(self):
        """非换货售后单不能换货重发"""
        after_sale, _, _ = self.make_after_sale(type="refund_only")

        with self.assertRaises(ValueError):
            reship_exchange(after_sale)


class AfterSaleProgressTest(AfterSaleTestBase):
    """售后进度节点测试"""

    def test_progress_for_return_refund(self):
        """退货退款进度随状态推进"""
        after_sale, _, _ = self.make_after_sale(type="return_refund")
        steps = get_after_sale_progress(after_sale)
        self.assertEqual(len(steps), 4)
        self.assertTrue(steps[0]["done"])
        self.assertTrue(steps[0]["current"])
        self.assertFalse(steps[1]["done"])

        after_sale = approve_after_sale(after_sale)
        steps = get_after_sale_progress(after_sale)
        self.assertTrue(steps[1]["done"])
        self.assertTrue(steps[1]["current"])

    def test_progress_for_rejected(self):
        """已拒绝售后只展示申请与拒绝节点"""
        after_sale, _, _ = self.make_after_sale()
        after_sale = reject_after_sale(after_sale)

        steps = get_after_sale_progress(after_sale)

        self.assertEqual([step["status"] for step in steps], ["applying", "rejected"])


class AfterSaleAPITest(AfterSaleTestBase):
    """售后接口测试"""

    def test_create_after_sale_api(self):
        """POST /orders/{id}/after-sales/ 提交售后申请"""
        order, item = self.create_order_with_item(status="paid")

        response = self.client.post(
            f"/api/shop/orders/{order.id}/after-sales/",
            {
                "order_item": item.id,
                "type": "refund_only",
                "reason": "质量问题",
                "description": "有瑕疵",
                "images": ["/media/after_sales/a.jpg"],
            },
            format="json",
        )

        self.assertEqual(response.data.get("code"), 100)
        data = response.data["data"]
        self.assertEqual(data["status"], "applying")
        self.assertEqual(data["type_display"], "仅退款")
        self.assertTrue(data["progress"][0]["done"])

    def test_create_after_sale_api_invalid_params(self):
        """参数非法（类型错误 / 缺少原因）返回校验错误"""
        order, item = self.create_order_with_item(status="paid")

        response = self.client.post(
            f"/api/shop/orders/{order.id}/after-sales/",
            {"order_item": item.id, "type": "unknown", "reason": "质量问题"},
            format="json",
        )

        self.assertEqual(response.status_code, 400)

    def test_list_and_filter_after_sales(self):
        """售后列表只返回当前用户数据，支持 status 过滤"""
        self.make_after_sale()
        response = self.client.get("/api/shop/after-sales/")
        self.assertEqual(response.data.get("code"), 100)
        self.assertEqual(len(response.data["data"]["results"]), 1)

        response = self.client.get("/api/shop/after-sales/?status=applying")
        self.assertEqual(len(response.data["data"]["results"]), 1)
        response = self.client.get("/api/shop/after-sales/?status=refunded")
        self.assertEqual(len(response.data["data"]["results"]), 0)

    def test_retrieve_by_after_sale_no(self):
        """详情按售后单号查询并返回进度节点"""
        after_sale, _, _ = self.make_after_sale()

        response = self.client.get(f"/api/shop/after-sales/{after_sale.after_sale_no}/")

        self.assertEqual(response.data.get("code"), 100)
        self.assertEqual(response.data["data"]["after_sale_no"], after_sale.after_sale_no)
        self.assertEqual(len(response.data["data"]["progress"]), 3)

    def test_cancel_after_sale_api(self):
        """用户撤销售后"""
        after_sale, _, _ = self.make_after_sale()

        response = self.client.post(f"/api/shop/after-sales/{after_sale.after_sale_no}/cancel/")

        self.assertEqual(response.data.get("code"), 100)
        self.assertEqual(response.data["data"]["status"], "closed")

    def test_submit_return_api(self):
        """填写退回物流接口"""
        after_sale, _, _ = self.make_after_sale(type="return_refund")
        approve_after_sale(after_sale)

        response = self.client.post(
            f"/api/shop/after-sales/{after_sale.after_sale_no}/return/",
            {"return_company": "顺丰", "return_tracking_no": "SF777"},
            format="json",
        )

        self.assertEqual(response.data.get("code"), 100)
        self.assertEqual(response.data["data"]["status"], "returned")
        self.assertEqual(response.data["data"]["return_tracking_no"], "SF777")

    def test_other_user_cannot_access_after_sale(self):
        """他人无法查看或操作售后单"""
        after_sale, order, item = self.make_after_sale()
        self.authenticate(self.user2)

        detail = self.client.get(f"/api/shop/after-sales/{after_sale.after_sale_no}/")
        self.assertEqual(detail.status_code, 404)

        cancel = self.client.post(f"/api/shop/after-sales/{after_sale.after_sale_no}/cancel/")
        self.assertEqual(cancel.status_code, 404)

        create = self.client.post(
            f"/api/shop/orders/{order.id}/after-sales/",
            {"order_item": item.id, "type": "refund_only", "reason": "质量问题"},
            format="json",
        )
        self.assertEqual(create.status_code, 404)
