"""
通知模块视图集

提供通知列表、未读计数、标记已读等 API。
"""

from rest_framework import viewsets
from rest_framework.decorators import action
from rest_framework.permissions import IsAuthenticated
from utils.common_response import APIResponse

from .models import Notification
from .serializers import NotificationSerializer
from .services import NotificationService


class NotificationViewSet(viewsets.GenericViewSet):
    """通知视图集"""

    permission_classes = [IsAuthenticated]
    serializer_class = NotificationSerializer
    queryset = Notification.objects.all()

    def list(self, request):
        """通知列表（分页）"""
        page = int(request.query_params.get("page", 1))
        page_size = min(int(request.query_params.get("page_size", 20)), 50)

        items, total = NotificationService.list_notifications(
            user_id=request.user.id,
            page=page,
            page_size=page_size,
        )

        serializer = self.get_serializer(items, many=True)
        # 统一包进 data 字段，与前端 res.data.items / res.data.total 的读取契约对齐
        return APIResponse(
            data={
                "items": serializer.data,
                "total": total,
                "page": page,
                "page_size": page_size,
            }
        )

    @action(detail=False, methods=["get"])
    def unread_count(self, request):
        """未读通知数"""
        count = NotificationService.get_unread_count(request.user.id)
        return APIResponse(data={"count": count})

    @action(detail=False, methods=["post"])
    def mark_all_read(self, request):
        """全部标记已读"""
        count = NotificationService.mark_all_read(request.user.id)
        return APIResponse(count=count, msg="已全部标记为已读")

    @action(detail=True, methods=["post"])
    def mark_read(self, request, pk=None):
        """标记单条已读"""
        success = NotificationService.mark_read(request.user.id, int(pk))
        if not success:
            return APIResponse(code=400, msg="通知不存在")
        return APIResponse(msg="已标记为已读")
