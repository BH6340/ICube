"""
用户认证模块异步任务

提供以下异步任务：
    1. send_verification_email_task：发送验证码邮件
"""

from celery import shared_task
from django.conf import settings
from django.core.mail import send_mail
from loguru import logger


@shared_task(bind=True, max_retries=3, default_retry_delay=60)
def send_verification_email_task(self, email, code, action):
    """
    异步发送验证码邮件

    失败自动重试 3 次，间隔 60 秒（指数退避由 Celery 控制）。

    Args:
        email: 收件人邮箱
        code: 验证码
        action: 场景（register / login / reset）
    """
    subject_map = {
        "register": "ICube 注册验证码",
        "login": "ICube 登录验证码",
        "reset": "ICube 重置密码验证码",
    }
    subject = subject_map.get(action, "ICube 验证码")
    message = f"您的验证码是：{code}，5分钟内有效。如非本人操作请忽略此邮件。"

    try:
        send_mail(subject, message, settings.DEFAULT_FROM_EMAIL, [email])
        logger.info("验证码邮件已发送: email={}, action={}", email, action)
    except Exception as exc:
        logger.error(
            "验证码邮件发送失败（第{}次）: email={}, error={}",
            self.request.retries + 1,
            email,
            str(exc),
        )
        raise self.retry(exc=exc) from exc
