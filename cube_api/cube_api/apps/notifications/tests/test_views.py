"""
通知视图接口测试

重点校验响应结构与前端契约一致：
列表 / 未读数必须包在 data 字段内，避免前端读取 res.data.xxx 时因
data 缺失而抛出 Cannot read properties of undefined。
"""

from django.contrib.auth import get_user_model
from rest_framework.test import APITestCase

User = get_user_model()


class NotificationViewTest(APITestCase):
    """通知视图响应结构测试"""

    def setUp(self):
        super().setUp()
        self.user = User.objects.create_user(email="viewer@test.com", password="test123456", username="viewer")
        self.client.force_authenticate(user=self.user)

    def test_list_response_nests_data(self):
        """列表响应的 items / total 必须在 data 字段内"""
        resp = self.client.get("/api/notifications/?page=1&page_size=20")
        assert resp.status_code == 200
        body = resp.json()
        assert body["code"] == 100
        assert "data" in body, "列表响应必须包含 data 字段"
        assert "items" in body["data"]
        assert "total" in body["data"]
        assert isinstance(body["data"]["items"], list)

    def test_unread_count_response_nests_data(self):
        """未读数响应的 count 必须在 data 字段内"""
        resp = self.client.get("/api/notifications/unread_count/")
        assert resp.status_code == 200
        body = resp.json()
        assert body["code"] == 100
        assert "data" in body
        # 只校验结构契约（count 嵌套在 data 内），具体数值由 service 层测试覆盖
        assert "count" in body["data"]
        assert isinstance(body["data"]["count"], int)
