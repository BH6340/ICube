"""
商城性能优化与支付对账测试

覆盖 P5：
    1. 商品详情 / 列表缓存命中与版本号失效
    2. 商品保存、评价提交后自动失效缓存
    3. reconcile_payments 补偿支付状态：成功补单、跳过未支付/金额不匹配/新订单、幂等
"""

from datetime import timedelta
from decimal import Decimal
from unittest.mock import patch

from apps.shop.models import Order, OrderItem, PaymentRecord, Product, ProductCategory
from apps.shop.services import (
    invalidate_category_cache,
    invalidate_product_cache,
    invalidate_review_summary_cache,
)
from apps.shop.tasks import reconcile_payments
from apps.shop.tests.base import ShopAPITestCase
from django.core.management import call_command
from django.db import connection
from django.test.utils import CaptureQueriesContext
from django.utils import timezone


class ProductCacheTest(ShopAPITestCase):
    """商品详情与列表缓存测试"""

    def test_detail_cache_hit_and_invalidation(self):
        """缓存命中返回旧数据，版本失效后返回最新数据"""
        url = f"/api/shop/products/{self.product.id}/"

        first = self.client.get(url).data["data"]
        self.assertEqual(first["name"], "三阶魔方")

        # 绕过信号直接改库，验证第二次请求命中缓存而不是查库
        Product.objects.filter(pk=self.product.pk).update(name="绕过信号改名")
        second = self.client.get(url).data["data"]
        self.assertEqual(second["name"], "三阶魔方")

        invalidate_product_cache()
        third = self.client.get(url).data["data"]
        self.assertEqual(third["name"], "绕过信号改名")

    def test_list_cache_hit_and_invalidation(self):
        """商品列表缓存命中，版本失效后更新"""
        url = "/api/shop/products/?page=1&page_size=12"

        def product_name_in_list(payload):
            item = next(row for row in payload["results"] if row["id"] == self.product.id)
            return item["name"]

        first = self.client.get(url).data["data"]
        self.assertEqual(product_name_in_list(first), "三阶魔方")

        Product.objects.filter(pk=self.product.pk).update(name="列表缓存旧名")
        second = self.client.get(url).data["data"]
        self.assertEqual(product_name_in_list(second), "三阶魔方")

        invalidate_product_cache()
        third = self.client.get(url).data["data"]
        self.assertEqual(product_name_in_list(third), "列表缓存旧名")

    def test_product_save_invalidates_cache(self):
        """商品保存触发信号使详情缓存失效"""
        url = f"/api/shop/products/{self.product.id}/"
        self.client.get(url)

        self.product.name = "三阶磁力魔方"
        self.product.save()

        data = self.client.get(url).data["data"]
        self.assertEqual(data["name"], "三阶磁力魔方")

    def test_detail_cache_hit_zero_queries(self):
        """商品详情缓存命中后不再查询数据库"""
        url = f"/api/shop/products/{self.product.id}/"
        self.client.get(url)

        with CaptureQueriesContext(connection) as ctx:
            response = self.client.get(url)

        self.assertEqual(response.data.get("code"), 100)
        self.assertEqual(len(ctx.captured_queries), 0)

    def test_order_list_query_count_constant(self):
        """订单列表预取生效，查询数不随订单数量增长（无 N+1）"""
        order = self.create_test_order(status="paid", total_amount=self.product.price)
        OrderItem.objects.create(
            order=order,
            product=self.product,
            price=self.product.price,
            quantity=1,
            selected_spec={},
        )

        with CaptureQueriesContext(connection) as ctx:
            self.client.get("/api/shop/orders/")
        base_queries = len(ctx.captured_queries)

        for _ in range(3):
            extra_order = self.create_test_order(status="paid", total_amount=self.product.price)
            OrderItem.objects.create(
                order=extra_order,
                product=self.product,
                price=self.product.price,
                quantity=1,
                selected_spec={},
            )

        with CaptureQueriesContext(connection) as ctx_more:
            response = self.client.get("/api/shop/orders/")

        payload = response.data
        results = payload.get("results")
        if results is None:
            results = payload.get("data", {}).get("results", [])
        self.assertTrue(results)
        self.assertEqual(len(ctx_more.captured_queries), base_queries)
        self.assertLessEqual(base_queries, 8)

    def test_category_cache_hit_and_invalidation(self):
        """商品分类树缓存命中，版本失效或分类保存后更新"""
        url = "/api/shop/categories/"
        first = self.client.get(url).data["data"]
        self.assertEqual(first[0]["name"], "魔方商品")

        # 绕过信号直接改库，验证命中缓存
        ProductCategory.objects.filter(pk=self.category.pk).update(name="分类缓存旧名")
        second = self.client.get(url).data["data"]
        self.assertEqual(second[0]["name"], "魔方商品")

        invalidate_category_cache()
        third = self.client.get(url).data["data"]
        self.assertEqual(third[0]["name"], "分类缓存旧名")

        # 正常保存分类通过信号失效缓存
        category = ProductCategory.objects.get(pk=self.category.pk)
        category.name = "魔方配件"
        category.save()
        fourth = self.client.get(url).data["data"]
        self.assertEqual(fourth[0]["name"], "魔方配件")

    def test_review_summary_cache_hit_and_invalidation(self):
        """评价评分汇总缓存命中，版本失效后重新统计"""
        url = f"/api/shop/products/{self.product.id}/reviews/"
        first = self.client.get(url).data["data"]["summary"]
        self.assertEqual(first["rating_count"], 0)
        self.assertEqual(first["distribution"]["5"], 0)

        # 绕过信号直接改库，验证命中缓存
        Product.objects.filter(pk=self.product.pk).update(rating_sum=10, rating_count=2, review_count=2)
        second = self.client.get(url).data["data"]["summary"]
        self.assertEqual(second["rating_count"], 0)

        invalidate_review_summary_cache()
        third = self.client.get(url).data["data"]["summary"]
        self.assertEqual(third["rating_count"], 2)
        self.assertEqual(third["rating_avg"], 5.0)

    def test_clear_shop_cache_command(self):
        """管理命令能清理直接改库后残留的商品与分类缓存"""
        product_url = f"/api/shop/products/{self.product.id}/"
        category_url = "/api/shop/categories/"
        self.client.get(product_url)
        self.client.get(category_url)

        Product.objects.filter(pk=self.product.pk).update(name="命令清理后商品名")
        ProductCategory.objects.filter(pk=self.category.pk).update(name="命令清理后分类名")
        self.assertEqual(self.client.get(product_url).data["data"]["name"], "三阶魔方")
        self.assertEqual(self.client.get(category_url).data["data"][0]["name"], "魔方商品")

        call_command("clear_shop_cache")

        self.assertEqual(self.client.get(product_url).data["data"]["name"], "命令清理后商品名")
        self.assertEqual(self.client.get(category_url).data["data"][0]["name"], "命令清理后分类名")

    def test_review_invalidates_product_cache(self):
        """评价提交后商品详情缓存失效，评分统计更新"""
        order = self.create_test_order(status="completed", total_amount=self.product.price)
        item = OrderItem.objects.create(
            order=order,
            product=self.product,
            price=self.product.price,
            quantity=1,
            selected_spec={},
        )
        url = f"/api/shop/products/{self.product.id}/"

        before = self.client.get(url).data["data"]
        self.assertEqual(before["rating_count"], 0)

        response = self.client.post(
            f"/api/shop/orders/{order.id}/reviews/",
            {"order_item": item.id, "rating": 5, "content": "很好用"},
            format="json",
        )
        self.assertEqual(response.data.get("code"), 100)

        after = self.client.get(url).data["data"]
        self.assertEqual(after["rating_count"], 1)
        self.assertEqual(after["review_count"], 1)
        self.assertEqual(float(after["rating_avg"]), 5.0)

        summary = self.client.get(f"/api/shop/products/{self.product.id}/reviews/").data["data"]["summary"]
        self.assertEqual(summary["rating_count"], 1)
        self.assertEqual(summary["distribution"]["5"], 1)


class ReconcilePaymentsTaskTest(ShopAPITestCase):
    """支付对账补偿任务测试"""

    def create_old_pending_order(self, minutes_ago=5):
        """创建创建时间较早的待付款订单（确保进入对账范围）"""
        order = self.create_test_order(status="pending", total_amount=self.product.price)
        Order.objects.filter(pk=order.pk).update(created_at=timezone.now() - timedelta(minutes=minutes_ago))
        return order

    @patch("apps.shop.tasks.query_alipay_trade")
    def test_reconcile_marks_paid(self, mock_query):
        """支付宝已支付的待付款订单被补单，流水来源为 reconcile"""
        order = self.create_old_pending_order()
        mock_query.return_value = {
            "code": "10000",
            "trade_status": "TRADE_SUCCESS",
            "trade_no": "ALI202612230001",
            "total_amount": str(order.total_amount),
        }

        result = reconcile_payments.apply()

        self.assertEqual(result.result, 1)
        order.refresh_from_db()
        self.assertEqual(order.status, "paid")
        payment = PaymentRecord.objects.get(order=order)
        self.assertEqual(payment.source, "reconcile")
        self.assertEqual(payment.trade_no, "ALI202612230001")

    @patch("apps.shop.tasks.query_alipay_trade")
    def test_reconcile_skips_unpaid_and_amount_mismatch(self, mock_query):
        """未支付、金额不匹配的订单保持不变"""
        order = self.create_old_pending_order()
        mock_query.return_value = {
            "code": "10000",
            "trade_status": "WAIT_BUYER_PAY",
            "total_amount": str(order.total_amount),
        }
        self.assertEqual(reconcile_payments.apply().result, 0)
        order.refresh_from_db()
        self.assertEqual(order.status, "pending")

        mock_query.return_value = {
            "code": "10000",
            "trade_status": "TRADE_SUCCESS",
            "trade_no": "ALI-AMOUNT-MISMATCH",
            "total_amount": str(Decimal(order.total_amount) - Decimal("1.00")),
        }
        self.assertEqual(reconcile_payments.apply().result, 0)
        order.refresh_from_db()
        self.assertEqual(order.status, "pending")
        self.assertFalse(PaymentRecord.objects.filter(order=order).exists())

    @patch("apps.shop.tasks.query_alipay_trade")
    def test_reconcile_skips_new_order(self, mock_query):
        """刚创建的待付款订单不会立即发起对账查询"""
        self.create_test_order(status="pending", total_amount=self.product.price)

        result = reconcile_payments.apply()

        self.assertEqual(result.result, 0)
        mock_query.assert_not_called()

    @patch("apps.shop.tasks.query_alipay_trade")
    def test_reconcile_continues_after_query_error(self, mock_query):
        """单笔查询失败不影响其余订单补单"""
        failed_order = self.create_old_pending_order(minutes_ago=10)
        paid_order = self.create_old_pending_order(minutes_ago=5)

        def fake_query(order_no):
            if order_no == failed_order.order_no:
                raise RuntimeError("网络异常")
            return {
                "code": "10000",
                "trade_status": "TRADE_SUCCESS",
                "trade_no": "ALI-SUCCESS",
                "total_amount": str(paid_order.total_amount),
            }

        mock_query.side_effect = fake_query

        result = reconcile_payments.apply()

        self.assertEqual(result.result, 1)
        failed_order.refresh_from_db()
        paid_order.refresh_from_db()
        self.assertEqual(failed_order.status, "pending")
        self.assertEqual(paid_order.status, "paid")

    @patch("apps.shop.tasks.query_alipay_trade")
    def test_reconcile_is_idempotent(self, mock_query):
        """重复执行不会重复补单或重复写入支付流水"""
        order = self.create_old_pending_order()
        mock_query.return_value = {
            "code": "10000",
            "trade_status": "TRADE_SUCCESS",
            "trade_no": "ALI-IDEMPOTENT",
            "total_amount": str(order.total_amount),
        }

        reconcile_payments.apply()
        reconcile_payments.apply()

        self.assertEqual(PaymentRecord.objects.filter(order=order).count(), 1)
