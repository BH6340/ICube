"""
通知模块异步任务

提供通知异步生成任务，避免阻塞主操作流程。
通知生成后通过 Channel Layer 实时推送给在线用户。
"""

import asyncio

from celery import shared_task
from loguru import logger

from .services import NotificationService


@shared_task
def send_notification_task(recipient_id, type, actor_id=None, target_id=None, extra=None):
    """
    异步生成通知并实时推送

    点赞、评论、关注等操作触发此任务，后台生成通知记录，
    若用户在线则通过 WebSocket 实时推送。

    Args:
        recipient_id: 接收者用户 ID
        type: 通知类型
        actor_id: 触发者用户 ID
        target_id: 目标资源 ID
        extra: 额外展示信息
    """
    try:
        notification = NotificationService.create(
            recipient_id=recipient_id,
            type=type,
            actor_id=actor_id,
            target_id=target_id,
            extra=extra,
        )
        if notification:
            logger.debug("通知生成成功: recipient={}, type={}", recipient_id, type)
            _push_notification(recipient_id, notification)
        return bool(notification)
    except Exception as exc:
        logger.error("通知生成失败: recipient={}, type={}, exception={}", recipient_id, type, exc)
        return False


def _push_notification(recipient_id, notification):
    """通过 Channel Layer 推送通知给在线用户"""
    try:
        from channels.layers import get_channel_layer

        channel_layer = get_channel_layer()
        if not channel_layer:
            return

        from .serializers import NotificationSerializer

        data = NotificationSerializer(notification).data
        group_name = f"user_{recipient_id}_notifications"

        # Celery 任务在同步上下文中，创建新事件循环执行异步调用
        loop = asyncio.new_event_loop()
        try:
            loop.run_until_complete(
                channel_layer.group_send(
                    group_name,
                    {
                        "type": "notification_message",
                        "data": data,
                    },
                )
            )
        finally:
            loop.close()
    except Exception as exc:
        logger.warning("通知推送失败: recipient={}, exception={}", recipient_id, exc)
