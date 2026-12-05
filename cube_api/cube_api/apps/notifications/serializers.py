"""
通知模块序列化器
"""

from rest_framework import serializers

from .models import Notification


class NotificationSerializer(serializers.ModelSerializer):
    """通知序列化器"""

    actor_username = serializers.CharField(source="actor.username", read_only=True, default="")
    actor_avatar_url = serializers.SerializerMethodField()

    class Meta:
        model = Notification
        fields = [
            "id",
            "type",
            "actor_id",
            "actor_username",
            "actor_avatar_url",
            "target_id",
            "extra",
            "is_read",
            "created_at",
        ]
        read_only_fields = fields

    def get_actor_avatar_url(self, obj):
        if not obj.actor or not obj.actor.image or not obj.actor.image.name:
            return ""
        from utils.image_url import build_image_url

        return build_image_url(obj.actor.image)
