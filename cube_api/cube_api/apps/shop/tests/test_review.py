"""
商城评价功能测试

覆盖 P2 评价流程：
    1. 仅已完成订单可评价，订单项必须属于订单，禁止重复评价
    2. 评价提交后商品评分统计按 F 表达式累加
    3. 匿名评价隐藏用户信息，图片数量受配置限制
    4. 商品评价汇总与游标分页、我的评价列表、越权访问
"""

from apps.shop.models import OrderItem, Review
from apps.shop.tests.base import ShopAPITestCase


class ReviewTestBase(ShopAPITestCase):
    """评价测试公共辅助"""

    def create_order_with_item(self, status="completed", quantity=1):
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

    def submit_review(self, order, item, **overrides):
        """调用评价接口"""
        payload = {"order_item": item.id, "rating": 5, "content": "手感很好"}
        payload.update(overrides)
        return self.client.post(f"/api/shop/orders/{order.id}/reviews/", payload, format="json")


class ReviewCreateTest(ReviewTestBase):
    """评价提交接口测试"""

    def test_create_review_success(self):
        """已完成订单可评价，商品评分统计同步累加"""
        order, item = self.create_order_with_item()

        response = self.submit_review(order, item)

        self.assertEqual(response.data.get("code"), 100)
        self.assertEqual(Review.objects.filter(order_item=item).count(), 1)
        self.product.refresh_from_db()
        self.assertEqual(self.product.rating_sum, 5)
        self.assertEqual(self.product.rating_count, 1)
        self.assertEqual(self.product.review_count, 1)

    def test_review_requires_completed_order(self):
        """未完成订单不可评价"""
        order, item = self.create_order_with_item(status="shipped")

        response = self.submit_review(order, item)

        self.assertEqual(response.data.get("code"), 400)
        self.assertFalse(Review.objects.filter(order_item=item).exists())

    def test_order_item_must_belong_to_order(self):
        """订单项不属于该订单时拒绝评价"""
        order, _ = self.create_order_with_item()
        _, other_item = self.create_order_with_item()

        response = self.submit_review(order, other_item)

        self.assertEqual(response.data.get("code"), 400)
        self.assertEqual(response.data.get("msg"), "订单项不存在")

    def test_duplicate_review_rejected(self):
        """同一订单项重复评价被拒绝且统计不重复累加"""
        order, item = self.create_order_with_item()
        self.submit_review(order, item)

        response = self.submit_review(order, item)

        self.assertEqual(response.data.get("code"), 400)
        self.assertEqual(Review.objects.filter(order_item=item).count(), 1)
        self.product.refresh_from_db()
        self.assertEqual(self.product.rating_sum, 5)
        self.assertEqual(self.product.rating_count, 1)

    def test_anonymous_review_hides_user_info(self):
        """匿名评价不返回用户名与头像"""
        order, item = self.create_order_with_item()

        response = self.submit_review(order, item, is_anonymous=True)

        self.assertEqual(response.data.get("code"), 100)
        self.assertEqual(response.data["data"]["user_name"], "匿名用户")
        self.assertIsNone(response.data["data"]["user_avatar"])

    def test_review_images_limit(self):
        """评价图片超过上限时拒绝提交"""
        order, item = self.create_order_with_item()

        response = self.submit_review(order, item, images=["/media/reviews/a.jpg"] * 10)

        self.assertEqual(response.status_code, 400)
        self.assertIn("images", response.data)
        self.assertFalse(Review.objects.filter(order_item=item).exists())

    def test_other_user_cannot_review_order(self):
        """他人订单不可评价"""
        order, item = self.create_order_with_item()
        self.authenticate(self.user2)

        response = self.submit_review(order, item)

        self.assertEqual(response.status_code, 404)


class ReviewQueryTest(ReviewTestBase):
    """评价查询接口测试"""

    def test_product_reviews_summary_and_distribution(self):
        """商品评价列表返回评分汇总与星级分布（无 count 字段）"""
        for rating in (5, 4, 3):
            order, item = self.create_order_with_item()
            self.submit_review(order, item, rating=rating)

        response = self.client.get(f"/api/shop/products/{self.product.id}/reviews/")

        self.assertEqual(response.data.get("code"), 100)
        data = response.data["data"]
        self.assertEqual(len(data["results"]), 3)
        self.assertNotIn("count", data)
        summary = data["summary"]
        self.assertEqual(summary["rating_avg"], 4.0)
        self.assertEqual(summary["rating_count"], 3)
        self.assertEqual(summary["review_count"], 3)
        self.assertEqual(summary["distribution"], {"5": 1, "4": 1, "3": 1, "2": 0, "1": 0})

    def test_my_reviews_list(self):
        """我的评价只返回当前用户的评价"""
        order, item = self.create_order_with_item()
        self.submit_review(order, item)

        response = self.client.get("/api/shop/reviews/mine/")

        self.assertEqual(response.data.get("code"), 100)
        self.assertEqual(len(response.data["data"]["results"]), 1)

    def test_product_detail_includes_rating(self):
        """商品详情返回平均分与评价数"""
        order, item = self.create_order_with_item()
        self.submit_review(order, item, rating=4)

        response = self.client.get(f"/api/shop/products/{self.product.id}/")

        self.assertEqual(response.data.get("code"), 100)
        self.assertEqual(response.data["data"]["rating_avg"], 4.0)
        self.assertEqual(response.data["data"]["rating_count"], 1)
        self.assertEqual(response.data["data"]["review_count"], 1)
