"""
通知模块单元测试

测试：
    1. NotificationService 创建通知
    2. 自己操作不发通知
    3. 未读计数及缓存
    4. 标记已读（单条/全部）
    5. 通知列表分页
    6. 异步任务生成通知
"""

from apps.notifications.models import Notification
from apps.notifications.services import NotificationService
from apps.notifications.tasks import send_notification_task
from django.contrib.auth import get_user_model
from django.test import TestCase

User = get_user_model()


class NotificationServiceTest(TestCase):
    """通知服务层测试"""

    def setUp(self):
        super().setUp()
        self.user1 = User.objects.create_user(email="user1@test.com", password="test123456", username="user1")
        self.user2 = User.objects.create_user(email="user2@test.com", password="test123456", username="user2")

    def test_create_notification(self):
        """创建通知成功"""
        notification = NotificationService.create(
            recipient_id=self.user2.id,
            type="like_post",
            actor_id=self.user1.id,
            target_id=1,
            extra={"post_title": "测试帖子"},
        )
        assert notification is not None
        assert notification.recipient_id == self.user2.id
        assert notification.type == "like_post"
        assert notification.actor_id == self.user1.id
        assert notification.is_read is False
        assert notification.extra["post_title"] == "测试帖子"

    def test_self_action_no_notification(self):
        """自己触发的操作不给自己发通知"""
        notification = NotificationService.create(
            recipient_id=self.user1.id,
            type="like_post",
            actor_id=self.user1.id,
        )
        assert notification is None

    def test_unread_count(self):
        """未读计数正确"""
        assert NotificationService.get_unread_count(self.user2.id) == 0

        NotificationService.create(recipient_id=self.user2.id, type="follow", actor_id=self.user1.id)
        NotificationService.create(recipient_id=self.user2.id, type="like_post", actor_id=self.user1.id)
        NotificationService.create(recipient_id=self.user1.id, type="follow", actor_id=self.user2.id)

        assert NotificationService.get_unread_count(self.user2.id) == 2
        assert NotificationService.get_unread_count(self.user1.id) == 1

    def test_mark_single_read(self):
        """标记单条通知已读"""
        n = NotificationService.create(recipient_id=self.user2.id, type="follow", actor_id=self.user1.id)
        assert n.is_read is False

        result = NotificationService.mark_read(self.user2.id, n.id)
        assert result is True

        n.refresh_from_db()
        assert n.is_read is True
        assert NotificationService.get_unread_count(self.user2.id) == 0

    def test_mark_read_wrong_user(self):
        """别人的通知不能标记已读"""
        n = NotificationService.create(recipient_id=self.user2.id, type="follow", actor_id=self.user1.id)
        result = NotificationService.mark_read(self.user1.id, n.id)
        assert result is False

    def test_mark_all_read(self):
        """全部标记已读"""
        for _ in range(5):
            NotificationService.create(recipient_id=self.user2.id, type="follow", actor_id=self.user1.id)

        assert NotificationService.get_unread_count(self.user2.id) == 5

        count = NotificationService.mark_all_read(self.user2.id)
        assert count == 5
        assert NotificationService.get_unread_count(self.user2.id) == 0

    def test_list_notifications(self):
        """通知列表分页"""
        for _ in range(15):
            NotificationService.create(recipient_id=self.user2.id, type="follow", actor_id=self.user1.id)

        items, total = NotificationService.list_notifications(user_id=self.user2.id, page=1, page_size=10)
        assert total == 15
        assert len(items) == 10

        items2, _ = NotificationService.list_notifications(user_id=self.user2.id, page=2, page_size=10)
        assert len(items2) == 5


class SendNotificationTaskTest(TestCase):
    """通知异步任务测试"""

    def setUp(self):
        super().setUp()
        self.user1 = User.objects.create_user(email="task1@test.com", password="test123456", username="task1")
        self.user2 = User.objects.create_user(email="task2@test.com", password="test123456", username="task2")

    def test_task_creates_notification(self):
        """异步任务成功创建通知"""
        assert Notification.objects.count() == 0

        result = send_notification_task.apply(
            kwargs={
                "recipient_id": self.user2.id,
                "type": "like_post",
                "actor_id": self.user1.id,
                "target_id": 1,
                "extra": {"key": "value"},
            }
        )
        assert result.result is True
        assert Notification.objects.count() == 1

        n = Notification.objects.first()
        assert n.recipient_id == self.user2.id
        assert n.type == "like_post"

    def test_task_self_action_returns_false(self):
        """自己触发的操作任务返回 False"""
        result = send_notification_task.apply(
            kwargs={
                "recipient_id": self.user1.id,
                "type": "like_post",
                "actor_id": self.user1.id,
            }
        )
        assert result.result is False
        assert Notification.objects.count() == 0

    def test_task_unread_count_increases(self):
        """任务创建通知后未读计数增加"""
        assert NotificationService.get_unread_count(self.user2.id) == 0

        send_notification_task.apply(
            kwargs={
                "recipient_id": self.user2.id,
                "type": "follow",
                "actor_id": self.user1.id,
            }
        )

        assert NotificationService.get_unread_count(self.user2.id) == 1
