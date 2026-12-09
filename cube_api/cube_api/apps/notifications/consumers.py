"""
通知 WebSocket 消费者

提供实时通知推送能力。用户建立 WebSocket 连接后，
新通知生成时实时推送给对应用户。

认证方式：
    - 从 URL query 参数获取 token（ws://xxx/ws/notifications/?token=xxx）
    - 校验签名、过期时间、黑名单（登出后立即失效）和用户状态
    - 认证失败时先 accept 再以 4001 关闭，客户端可拿到明确关闭码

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

from contextlib import suppress
from urllib.parse import parse_qs

from apps.accounts.services import JWTCacheService
from channels.db import database_sync_to_async
from channels.generic.websocket import AsyncJsonWebsocketConsumer
from django.contrib.auth import get_user_model
from loguru import logger
from rest_framework_simplejwt.tokens import AccessToken

User = get_user_model()


class NotificationConsumer(AsyncJsonWebsocketConsumer):
    """通知 WebSocket 消费者"""

    async def connect(self):
        """建立连接，验证用户身份

        认证方式：从 URL query 参数获取 JWT token。
        认证失败时先 accept 再以 4001 关闭：握手阶段直接 close 会被 ASGI 服务器
        转成 HTTP 403，客户端只能看到 1006，拿不到明确的失败原因。
        """
        self.user = await self._get_user_from_query_token()

        if not self.user or not self.user.is_authenticated:
            logger.warning("通知 WebSocket 认证失败: 无效或已失效 token")
            await self.accept()
            await self.close(code=4001)
            return

        self.group_name = f"user_{self.user.id}_notifications"

        try:
            await self.channel_layer.group_add(self.group_name, self.channel_name)
            await self.accept()
            logger.info("通知 WebSocket 连接建立: user_id={}", self.user.id)
        except Exception as exc:
            logger.error("通知 WebSocket 连接异常: exception={}", exc)
            await self.close(code=4000)

    async def disconnect(self, close_code):
        """断开连接，清理分组"""
        user_id = getattr(self, "user", None)
        user_id = user_id.id if user_id and hasattr(user_id, "id") else None
        if hasattr(self, "group_name"):
            with suppress(Exception):
                await self.channel_layer.group_discard(self.group_name, self.channel_name)
        logger.info("通知 WebSocket 连接断开: user_id={}, code={}", user_id, close_code)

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

    async def force_disconnect(self, event):
        """服务端主动断开连接（如用户登出），携带关闭码"""
        await self.close(code=event.get("code", 4002))

    @database_sync_to_async
    def _get_user_from_query_token(self):
        """从 URL query 参数的 token 中获取用户

        与 HTTP 认证保持一致：校验签名、过期时间、黑名单和用户状态。
        """
        query_string = self.scope.get("query_string", b"")
        # 兼容 bytes 和 tuple 两种格式（不同 ASGI 服务器实现差异）
        if isinstance(query_string, (list, tuple)):
            query_string = query_string[0] if query_string else b""
        if isinstance(query_string, bytes):
            query_string = query_string.decode("utf-8")

        params = parse_qs(query_string)
        token_value = params.get("token", [None])[0]

        if not token_value:
            return None

        try:
            token = AccessToken(token_value)
            # 登出后 access token 进入黑名单，已失效的 token 不允许再建立连接
            if JWTCacheService.is_blacklisted(token.get("jti")):
                logger.warning("通知 WebSocket 认证失败: token 已进入黑名单")
                return None
            user = User.objects.get(id=token["user_id"])
            if not user.is_active:
                logger.warning("通知 WebSocket 认证失败: 用户已禁用, user_id={}", user.id)
                return None
            return user
        except Exception as exc:
            logger.warning("通知 WebSocket 认证失败: exception_type={}", type(exc).__name__)
            return None
