"""
forum 异步任务单元测试

测试：
    1. sync_all_post_views 正常同步浏览量
    2. 无浏览量数据时任务正常结束
    3. Beat 调度配置正确注册
    4. process_post_image_task 图片异步处理
"""

from io import BytesIO

from apps.forum.models import PostImage
from apps.forum.tasks import process_post_image_task, sync_all_post_views
from apps.forum.tests.base import ForumServiceTestCase
from django.conf import settings
from django.core.files.uploadedfile import SimpleUploadedFile
from django.test import TestCase
from PIL import Image


class SyncAllPostViewsTaskTest(ForumServiceTestCase):
    """帖子浏览量同步任务测试"""

    def setUp(self):
        super().setUp()
        # 清空 fakeredis 数据
        from django_redis import get_redis_connection

        self.redis = get_redis_connection("default")
        self.redis.flushall()

    def test_sync_views_updates_database(self):
        """同步任务将 Redis 中的浏览量写入数据库"""
        post = self.create_test_post()
        initial_views = post.view_count

        # 直接往 fakeredis 里写浏览量增量
        key = f"forum:post:{post.id}:view"
        self.redis.set(key, 5)

        # 执行同步任务
        result = sync_all_post_views.apply()
        assert result.result == 1  # 同步了 1 个帖子

        # 验证数据库已更新
        post.refresh_from_db()
        assert post.view_count == initial_views + 5

        # 验证 Redis 键已删除
        assert self.redis.get(key) is None

    def test_sync_multiple_posts(self):
        """同步多个帖子的浏览量"""
        post1 = self.create_test_post(title="帖子1")
        post2 = self.create_test_post(title="帖子2")

        self.redis.set(f"forum:post:{post1.id}:view", 3)
        self.redis.set(f"forum:post:{post2.id}:view", 7)

        result = sync_all_post_views.apply()
        assert result.result == 2

        post1.refresh_from_db()
        post2.refresh_from_db()
        assert post1.view_count == 3
        assert post2.view_count == 7

    def test_sync_empty_no_error(self):
        """Redis 中无浏览量数据时，任务正常返回 0"""
        result = sync_all_post_views.apply()
        assert result.result == 0
        assert result.successful()

    def test_sync_nonexistent_post_skipped(self):
        """不存在的帖子 ID 同步时跳过，不报错"""
        self.redis.set("forum:post:99999:view", 10)

        result = sync_all_post_views.apply()
        # 任务不报错，成功数为 0（帖子不存在，更新 0 行）
        assert result.successful()


class BeatScheduleTest(TestCase):
    """Celery Beat 调度配置测试"""

    def test_beat_schedule_contains_view_sync(self):
        """Beat 调度中包含浏览量同步任务"""
        schedule = settings.CELERY_BEAT_SCHEDULE
        assert "sync-post-views-every-5-minutes" in schedule

        task = schedule["sync-post-views-every-5-minutes"]
        assert task["task"] == "apps.forum.tasks.sync_all_post_views"
        assert task["schedule"] == 300  # 5 分钟


def _create_test_image(name="test.jpg", size=(800, 600), color="red"):
    """创建一张测试用的 JPEG 图片"""
    img = Image.new("RGB", size, color)
    buf = BytesIO()
    img.save(buf, format="JPEG", quality=95)
    buf.seek(0)
    return SimpleUploadedFile(name, buf.read(), content_type="image/jpeg")


class ProcessPostImageTaskTest(TestCase):
    """帖子图片异步处理任务测试"""

    def test_process_image_creates_webp(self):
        """处理任务将原图转为 WebP 并替换"""
        image_file = _create_test_image("photo.jpg", size=(1600, 1200))
        post_image = PostImage.objects.create(image=image_file, alt="测试图片")

        # 执行任务
        result = process_post_image_task.apply(args=[post_image.id, False])
        assert result.result is True

        # 验证：文件变成了 webp 格式（Django ImageField 可能自动追加随机后缀避免重名）
        post_image.refresh_from_db()
        assert post_image.image.name.endswith(".webp")

    def test_process_image_with_crop_square(self):
        """裁剪为正方形参数生效"""
        image_file = _create_test_image("wide.jpg", size=(1200, 600))
        post_image = PostImage.objects.create(image=image_file, alt="宽图")

        result = process_post_image_task.apply(args=[post_image.id, True])
        assert result.result is True

        # 验证：处理后的图片是正方形
        post_image.refresh_from_db()
        with post_image.image.open("rb") as f:
            img = Image.open(f)
            assert img.width == img.height

    def test_process_nonexistent_image_returns_false(self):
        """图片记录不存在时任务返回 False，不报错"""
        result = process_post_image_task.apply(args=[99999, False])
        assert result.result is False
        assert result.successful()

    def test_process_image_size_reduced(self):
        """大图处理后尺寸缩小（1200px 限制）"""
        image_file = _create_test_image("big.jpg", size=(3000, 2000))
        post_image = PostImage.objects.create(image=image_file, alt="大图")

        result = process_post_image_task.apply(args=[post_image.id, False])
        assert result.result is True

        post_image.refresh_from_db()
        with post_image.image.open("rb") as f:
            img = Image.open(f)
            assert img.width <= 1200
            assert img.height <= 1200
