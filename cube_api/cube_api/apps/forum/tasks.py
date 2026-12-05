"""
论坛模块异步任务

提供以下异步任务：
    1. sync_all_post_views：定时同步帖子浏览量到数据库
    2. process_post_image_task：异步处理帖子图片（压缩+裁剪+WebP转换）
"""

import os

from apps.forum.models import PostImage
from apps.forum.services import PostCacheService
from celery import shared_task
from django.core.files.uploadedfile import InMemoryUploadedFile
from loguru import logger
from utils.image_processor import process_image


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


@shared_task(bind=True, max_retries=2)
def process_post_image_task(self, image_id, crop_square=False):
    """
    异步处理帖子图片

    读取数据库中存储的原图，执行压缩、裁剪、WebP 转换后替换原文件。
    上传接口先存原图立即返回，后台异步处理，不阻塞用户请求。

    Args:
        image_id: PostImage 记录 ID
        crop_square: 是否裁剪为 1:1 正方形
    """
    try:
        post_image = PostImage.objects.get(id=image_id)
    except PostImage.DoesNotExist:
        logger.warning("图片记录不存在，跳过处理: image_id={}", image_id)
        return False

    try:
        # 读取原图
        with post_image.image.open("rb") as f:
            processed_buffer = process_image(
                f,
                max_width=1200,
                max_height=1200,
                quality=85,
                crop_square=crop_square,
                convert_webp=True,
            )

        # 构建新文件名
        original_name = os.path.basename(post_image.image.name)
        name_without_ext = os.path.splitext(original_name)[0]
        new_name = f"{name_without_ext}_compressed.webp"

        # 替换图片文件
        processed_file = InMemoryUploadedFile(
            processed_buffer,
            None,
            new_name,
            "image/webp",
            processed_buffer.tell(),
            None,
        )

        # 删除旧文件，保存新文件
        post_image.image.delete(save=False)
        post_image.image.save(new_name, processed_file, save=True)

        logger.info("帖子图片处理完成: image_id={}, file={}", image_id, new_name)
        return True

    except Exception as exc:
        logger.error("帖子图片处理失败: image_id={}, exception={}", image_id, exc)
        if self.request.retries < self.max_retries:
            raise self.retry(exc=exc, countdown=60) from exc
        return False
