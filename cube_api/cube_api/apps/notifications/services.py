"""
通知模块服务层

提供通知的创建、查询、标记已读等核心操作，
配合 Redis 缓存未读计数，减少数据库压力。
"""

from django.core.cache import cache
from loguru import logger

from .models import Notification


class NotificationService:
    """通知服务类"""

    # 未读计数缓存 key 前缀，TTL 5 分钟
    UNREAD_COUNT_KEY = "notifications:unread_count:{}"
    UNREAD_COUNT_TTL = 300

    @classmethod
    def create(cls, recipient_id, type, actor_id=None, target_id=None, extra=None):
        """
        创建一条通知

        Args:
            recipient_id: 接收者用户 ID
            type: 通知类型
            actor_id: 触发者用户 ID
            target_id: 目标资源 ID
            extra: 额外展示信息（dict）

        Returns:
            Notification: 创建的通知对象
        """
        # 自己触发的不给自己发通知
        if actor_id and recipient_id == actor_id:
            return None

        notification = Notification.objects.create(
            recipient_id=recipient_id,
            type=type,
            actor_id=actor_id,
            target_id=target_id,
            extra=extra or {},
        )

        # 清除未读计数缓存
        cls._clear_unread_cache(recipient_id)

        return notification

    @classmethod
    def get_unread_count(cls, user_id):
        """
        获取用户未读通知数

        优先读缓存，缓存未命中则查库并回写。
        """
        cache_key = cls.UNREAD_COUNT_KEY.format(user_id)
        count = cache.get(cache_key)

        if count is not None:
            return count

        count = Notification.objects.filter(recipient_id=user_id, is_read=False).count()
        cache.set(cache_key, count, cls.UNREAD_COUNT_TTL)
        return count

    @classmethod
    def mark_all_read(cls, user_id):
        """标记所有通知为已读"""
        updated = Notification.objects.filter(
            recipient_id=user_id,
            is_read=False,
        ).update(is_read=True)

        cls._clear_unread_cache(user_id)
        logger.info("已读全部通知: user_id={}, count={}", user_id, updated)
        return updated

    @classmethod
    def mark_read(cls, user_id, notification_id):
        """标记单条通知为已读"""
        try:
            notification = Notification.objects.get(id=notification_id, recipient_id=user_id)
        except Notification.DoesNotExist:
            return False

        if notification.is_read:
            return True

        notification.is_read = True
        notification.save()
        cls._clear_unread_cache(user_id)
        return True

    @classmethod
    def list_notifications(cls, user_id, page=1, page_size=20):
        """
        分页获取通知列表

        Returns:
            tuple: (通知列表, 总数)
        """
        queryset = Notification.objects.filter(recipient_id=user_id).select_related("actor")

        total = queryset.count()
        start = (page - 1) * page_size
        end = start + page_size
        items = list(queryset[start:end])

        return items, total

    @classmethod
    def _clear_unread_cache(cls, user_id):
        """清除未读计数缓存"""
        cache_key = cls.UNREAD_COUNT_KEY.format(user_id)
        cache.delete(cache_key)
