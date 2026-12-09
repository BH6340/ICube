"""
通知 WebSocket 消费者测试

使用 InMemoryChannelLayer 测试连接、接收通知推送等功能。
"""

import pytest
from apps.notifications.consumers import NotificationConsumer
from channels.db import database_sync_to_async
from channels.testing import WebsocketCommunicator
from django.contrib.auth import get_user_model

User = get_user_model()


@database_sync_to_async
def _create_user(email, username, password="test123456"):
    return User.objects.create_user(email=email, username=username, password=password)


async def _get_communicator(email="wsuser@test.com", username="wsuser"):
    from rest_framework_simplejwt.tokens import AccessToken

    user = await _create_user(email=email, username=username)
    token = AccessToken.for_user(user)
    communicator = WebsocketCommunicator(
        NotificationConsumer.as_asgi(),
        f"/ws/notifications/?token={token}",
    )
    return communicator, user


@pytest.mark.django_db
async def test_connect_without_auth_rejected():
    """未认证用户连接后立即被 4001 关闭

    认证失败采用先 accept 再 close 的方式，客户端能拿到明确关闭码；
    握手阶段直接 close 会被 ASGI 服务器转成 HTTP 403（客户端只见 1006）。
    """
    communicator = WebsocketCommunicator(NotificationConsumer.as_asgi(), "/ws/notifications/")
    connected, _ = await communicator.connect()
    assert connected is True

    message = await communicator.receive_output()
    assert message["type"] == "websocket.close"
    assert message["code"] == 4001


@pytest.mark.django_db
async def test_connect_with_blacklisted_token_rejected():
    """登出后 access token 进入黑名单，连接被 4001 关闭"""
    from apps.accounts.services import JWTCacheService
    from rest_framework_simplejwt.tokens import AccessToken

    user = await _create_user("wsblack@test.com", "wsblack")
    token = AccessToken.for_user(user)
    JWTCacheService.add_to_blacklist(token.payload)

    communicator = WebsocketCommunicator(
        NotificationConsumer.as_asgi(),
        f"/ws/notifications/?token={token}",
    )
    connected, _ = await communicator.connect()
    assert connected is True

    message = await communicator.receive_output()
    assert message["type"] == "websocket.close"
    assert message["code"] == 4001


@pytest.mark.django_db
async def test_force_disconnect_via_channel_layer():
    """服务端（如登出）通过 channel layer 主动断开连接"""
    from channels.layers import get_channel_layer

    communicator, user = await _get_communicator("wsuser4@test.com", "wsuser4")
    connected, _ = await communicator.connect()
    assert connected is True

    await get_channel_layer().group_send(
        f"user_{user.id}_notifications",
        {"type": "force_disconnect", "code": 4002},
    )

    message = await communicator.receive_output()
    assert message["type"] == "websocket.close"
    assert message["code"] == 4002


@pytest.mark.django_db
async def test_connect_with_query_token():
    """通过 query 参数 token 认证连接成功"""
    communicator, _ = await _get_communicator()
    connected, _ = await communicator.connect()
    assert connected is True
    await communicator.disconnect()


@pytest.mark.django_db
async def test_ping_pong():
    """心跳 ping/pong"""
    communicator, _ = await _get_communicator("wsuser2@test.com", "wsuser2")
    connected, _ = await communicator.connect()
    assert connected is True

    await communicator.send_json_to({"type": "ping"})
    response = await communicator.receive_json_from()
    assert response["type"] == "pong"

    await communicator.disconnect()


@pytest.mark.django_db
async def test_receive_notification_via_channel_layer():
    """通过 channel layer 推送通知到客户端"""
    from channels.layers import get_channel_layer

    communicator, user = await _get_communicator("wsuser3@test.com", "wsuser3")
    connected, _ = await communicator.connect()
    assert connected is True

    channel_layer = get_channel_layer()
    await channel_layer.group_send(
        f"user_{user.id}_notifications",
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
