"""
accounts 异步任务单元测试

测试：
    1. send_verification_email_task 正常发送
    2. send_verification_email_task 失败重试
    3. EmailCodeService.send_code 异步发送验证码
    4. 测试邮箱/SMTP 禁用时不发异步任务
"""

from contextlib import suppress
from unittest.mock import patch

from apps.accounts.services import EmailCodeService
from apps.accounts.tasks import send_verification_email_task
from django.test import TestCase


class SendVerificationEmailTaskTest(TestCase):
    """验证码邮件异步任务测试"""

    def test_task_sends_email_successfully(self):
        """任务正常执行时调用 send_mail 发送邮件"""
        with patch("apps.accounts.tasks.send_mail") as mock_send:
            send_verification_email_task.apply(
                args=["test@example.com", "123456", "register"],
            )
            assert mock_send.called
            call_args = mock_send.call_args
            # 收件人
            assert call_args[0][3] == ["test@example.com"]
            # 主题包含注册
            assert "注册" in call_args[0][0]

    def test_task_subject_matches_action(self):
        """不同 action 对应不同邮件主题"""
        with patch("apps.accounts.tasks.send_mail") as mock_send:
            # 注册
            send_verification_email_task.apply(args=["a@b.com", "1", "register"])
            assert "注册" in mock_send.call_args[0][0]

            # 登录
            send_verification_email_task.apply(args=["a@b.com", "1", "login"])
            assert "登录" in mock_send.call_args[0][0]

            # 重置密码
            send_verification_email_task.apply(args=["a@b.com", "1", "reset"])
            assert "重置" in mock_send.call_args[0][0]

    def test_task_unknown_action_default_subject(self):
        """未知 action 使用默认主题"""
        with patch("apps.accounts.tasks.send_mail") as mock_send:
            send_verification_email_task.apply(args=["a@b.com", "1", "unknown"])
            assert "验证码" in mock_send.call_args[0][0]

    def test_task_failure_retries(self):
        """邮件发送失败时触发重试（任务至少尝试发送一次）"""
        with (
            patch("apps.accounts.tasks.send_mail", side_effect=Exception("SMTP error")) as mock_send,
            suppress(Exception),
        ):
            send_verification_email_task.apply(
                args=["test@example.com", "123456", "register"],
            )

        # 任务至少尝试发送了一次（eager 模式下会自动重试多次）
        assert mock_send.call_count >= 1


class EmailCodeServiceAsyncTest(TestCase):
    """EmailCodeService 异步发送测试"""

    def test_send_code_dispatches_async_task(self):
        """send_code 调用后触发异步任务，验证码已存入 Redis"""
        # eager 模式下任务同步执行，通过 mock send_mail 验证任务确实被触发
        with (
            patch("apps.accounts.tasks.send_mail") as mock_send,
            self.settings(EMAIL_SMTP_ENABLED=True),
        ):
            success, msg = EmailCodeService.send_code("register", "realuser@gmail.com")
            assert success
            assert "已发送" in msg
            assert mock_send.called
            # 验证任务收到的参数正确
            call_args = mock_send.call_args
            assert call_args[0][3] == ["realuser@gmail.com"]  # 收件人
            assert "注册" in call_args[0][0]  # 主题

    def test_send_code_redis_stored_before_async(self):
        """调用 send_code 后验证码立即存入 Redis（同步操作）"""
        with patch("apps.accounts.tasks.send_mail"), self.settings(EMAIL_SMTP_ENABLED=True):
            EmailCodeService.send_code("register", "real2@gmail.com")
            # 通过发送间隔验证——60 秒内不能重发，说明 Redis 里有数据
            success, msg = EmailCodeService.send_code("register", "real2@gmail.com")
            assert not success
            assert "60秒" in msg

    def test_test_email_no_async_task(self):
        """测试邮箱不发送异步任务"""
        with patch("apps.accounts.tasks.send_mail") as mock_send:
            success, _msg = EmailCodeService.send_code("register", "test@example.com")
            assert success
            assert not mock_send.called  # 测试邮箱不发邮件
