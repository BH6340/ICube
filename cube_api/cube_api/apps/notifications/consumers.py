"""
通知 WebSocket 消费者

提供实时通知推送能力。用户建立 WebSocket 连接后，
新通知生成时实时推送给对应用户。

认证方式：
    - 优先从 URL query 参数获取 token（ws://xxx/ws/notifications/?token=xxx）
    - 其次从 cookie 获取 session（浏览器同源场景）

推送格式：
    {
        "type": "notification",
        "data": {
            "id": 1,
            "type": "like_post",
            "actor_username": "user1",
            "actor_avatar_url": "...",
            "extra": {...},
            "created_at": "2026-12-05T12:00:00Z"
        }
    }
"""

from channels.db import database_sync_to_async
from channels.generic.websocket import AsyncJsonWebsocketConsumer
from django.contrib.auth import get_user_model
from loguru import logger
from rest_framework_simplejwt.tokens import AccessToken

User = get_user_model()


class NotificationConsumer(AsyncJsonWebsocketConsumer):
    """通知 WebSocket 消费者"""

    async def connect(self):
        """建立连接，验证用户身份"""
        self.user = self.scope.get("user")

        # 如果 AuthMiddlewareStack 没拿到用户（没 session），尝试从 query 参数取 token
        if not self.user or not self.user.is_authenticated:
            self.user = await self._get_user_from_query_token()

        if not self.user or not self.user.is_authenticated:
            await self.close(code=4001)
            return

        self.group_name = f"user_{self.user.id}_notifications"

        await self.channel_layer.group_add(self.group_name, self.channel_name)
        await self.accept()
        logger.debug("通知 WebSocket 连接建立: user_id={}", self.user.id)

    async def disconnect(self, close_code):
        """断开连接，清理分组"""
        if hasattr(self, "group_name"):
            await self.channel_layer.group_discard(self.group_name, self.channel_name)
            logger.debug("通知 WebSocket 连接断开: user_id={}, code={}", getattr(self.user, "id", None), close_code)

    async def receive_json(self, content, **kwargs):
        """接收客户端消息（目前仅用于心跳保活）"""
        msg_type = content.get("type")
        if msg_type == "ping":
            await self.send_json({"type": "pong"})

    async def notification_message(self, event):
        """接收来自 channel layer 的通知消息，推送给客户端"""
        notification_data = event["data"]
        await self.send_json(
            {
                "type": "notification",
                "data": notification_data,
            }
        )

    @database_sync_to_async
    def _get_user_from_query_token(self):
        """从 URL query 参数的 token 中获取用户"""
        query_string = self.scope.get("query_string", b"").decode()
        token_value = None

        for param in query_string.split("&"):
            if param.startswith("token="):
                token_value = param[6:]
                break

        if not token_value:
            return None

        try:
            token = AccessToken(token_value)
            user_id = token["user_id"]
            return User.objects.get(id=user_id)
        except Exception:
            return None
