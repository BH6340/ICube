"""
论坛模块异步任务

提供以下异步任务：
    1. sync_all_post_views：定时同步帖子浏览量到数据库
"""

from apps.forum.services import PostCacheService
from celery import shared_task
from loguru import logger


@shared_task
def sync_all_post_views():
    """
    定时同步帖子浏览量到数据库

    将 Redis 中缓存的浏览量增量批量写入数据库，
    避免每次浏览都写库造成性能压力。

    Returns:
        int: 成功同步的帖子数量
    """
    count = PostCacheService.sync_all_views()
    logger.info("帖子浏览量同步完成: count={}", count)
    return count
