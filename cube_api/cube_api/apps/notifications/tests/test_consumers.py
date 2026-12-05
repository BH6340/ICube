"""
通知 WebSocket 消费者测试

使用 InMemoryChannelLayer 测试连接、接收通知推送等功能。
"""

from apps.notifications.consumers import NotificationConsumer
from channels.testing import WebsocketCommunicator
from django.contrib.auth import get_user_model
from django.test import TestCase

User = get_user_model()


class NotificationConsumerTest(TestCase):
    """通知 WebSocket 消费者测试"""

    def setUp(self):
        super().setUp()
        self.user = User.objects.create_user(email="wsuser@test.com", password="test123456", username="wsuser")

    async def test_connect_without_auth_rejected(self):
        """未认证用户连接被拒绝"""
        communicator = WebsocketCommunicator(NotificationConsumer.as_asgi(), "/ws/notifications/")
        connected, _ = await communicator.connect()
        assert connected is False
        await communicator.disconnect()

    async def test_connect_with_query_token(self):
        """通过 query 参数 token 认证连接成功"""
        from rest_framework_simplejwt.tokens import AccessToken

        token = AccessToken.for_user(self.user)
        communicator = WebsocketCommunicator(
            NotificationConsumer.as_asgi(),
            f"/ws/notifications/?token={token}",
        )
        connected, _ = await communicator.connect()
        assert connected is True
        await communicator.disconnect()

    async def test_ping_pong(self):
        """心跳 ping/pong"""
        from rest_framework_simplejwt.tokens import AccessToken

        token = AccessToken.for_user(self.user)
        communicator = WebsocketCommunicator(
            NotificationConsumer.as_asgi(),
            f"/ws/notifications/?token={token}",
        )
        connected, _ = await communicator.connect()
        assert connected is True

        await communicator.send_json_to({"type": "ping"})
        response = await communicator.receive_json_from()
        assert response["type"] == "pong"

        await communicator.disconnect()

    async def test_receive_notification_via_channel_layer(self):
        """通过 channel layer 推送通知到客户端"""
        from rest_framework_simplejwt.tokens import AccessToken

        token = AccessToken.for_user(self.user)
        communicator = WebsocketCommunicator(
            NotificationConsumer.as_asgi(),
            f"/ws/notifications/?token={token}",
        )
        connected, _ = await communicator.connect()
        assert connected is True

        # 模拟从 channel layer 推送通知
        from channels.layers import get_channel_layer

        channel_layer = get_channel_layer()
        await channel_layer.group_send(
            f"user_{self.user.id}_notifications",
            {
                "type": "notification_message",
                "data": {
                    "id": 1,
                    "type": "like_post",
                    "actor_username": "other",
                    "extra": {},
                },
            },
        )

        response = await communicator.receive_json_from()
        assert response["type"] == "notification"
        assert response["data"]["type"] == "like_post"
        assert response["data"]["actor_username"] == "other"

        await communicator.disconnect()
