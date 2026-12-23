"""
通知模块模型

定义通知数据模型，支持多种通知类型和阅读状态追踪。

通知类型：
    - like_post: 帖子被点赞
    - comment_post: 帖子被评论
    - like_comment: 评论被点赞
    - collect_post: 帖子被收藏
    - follow: 收到新关注
    - order_paid / order_shipped / order_completed / order_refunded: 商城订单状态通知
    - after_sale_approved / after_sale_rejected / after_sale_refunded / after_sale_reshipped: 商城售后状态通知

设计特点：
    - 使用 GenericRelation 思路，用 type + 关联 ID 区分不同来源
    - 仅存必要的冗余信息（actor 用户名、帖子标题片段），便于列表展示
    - is_read 字段支持批量标记已读
"""

from django.contrib.auth import get_user_model
from django.db import models

User = get_user_model()


class Notification(models.Model):
    """
    通知模型

    存储用户的各种通知，支持点赞、评论、关注等类型。
    通过 recipient + is_read + created_at 索引优化查询性能。
    """

    TYPE_CHOICES = [
        ("like_post", "帖子点赞"),
        ("comment_post", "帖子评论"),
        ("like_comment", "评论点赞"),
        ("collect_post", "帖子收藏"),
        ("follow", "新关注"),
        ("order_paid", "订单已付款"),
        ("order_shipped", "订单已发货"),
        ("order_completed", "订单已完成"),
        ("order_refunded", "订单已退款"),
        ("after_sale_approved", "售后已通过"),
        ("after_sale_rejected", "售后已拒绝"),
        ("after_sale_refunded", "售后退款成功"),
        ("after_sale_reshipped", "换货已重发"),
    ]

    recipient = models.ForeignKey(
        User,
        on_delete=models.CASCADE,
        related_name="notifications",
        verbose_name="接收者",
    )
    type = models.CharField("通知类型", max_length=20, choices=TYPE_CHOICES)
    actor = models.ForeignKey(
        User,
        on_delete=models.CASCADE,
        related_name="sent_notifications",
        verbose_name="触发者",
        null=True,
        blank=True,
    )
    # 关联资源的 ID，根据 type 不同指向不同模型
    # like_post / comment_post / collect_post → post_id
    # like_comment → comment_id
    # follow → 空
    target_id = models.IntegerField("目标资源ID", null=True, blank=True)
    # 冗余存储的展示信息，避免列表页联表查询
    extra = models.JSONField("额外信息", default=dict, blank=True)
    is_read = models.BooleanField("是否已读", default=False)
    created_at = models.DateTimeField("创建时间", auto_now_add=True)

    class Meta:
        app_label = "notifications"
        db_table = "notifications"
        verbose_name = "通知"
        verbose_name_plural = "通知"
        ordering = ["-created_at"]
        indexes = [
            models.Index(fields=["recipient", "-created_at"]),
            models.Index(fields=["recipient", "is_read"]),
        ]
