"""
通知模块异步任务

提供通知异步生成任务，避免阻塞主操作流程。
"""

from celery import shared_task
from loguru import logger

from .services import NotificationService


@shared_task
def send_notification_task(recipient_id, type, actor_id=None, target_id=None, extra=None):
    """
    异步生成通知

    点赞、评论、关注等操作触发此任务，后台生成通知记录，
    不影响主操作的响应速度。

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
        return bool(notification)
    except Exception as exc:
        logger.error("通知生成失败: recipient={}, type={}, exception={}", recipient_id, type, exc)
        return False
