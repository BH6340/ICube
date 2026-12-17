"""
商城模块分页器

评价与售后列表数据量大，使用游标分页避免深分页时的 count(*) 开销，
同时保持项目统一的 APIResponse 响应格式。

核心类：
    - ReviewCursorPagination: 评价列表游标分页（按创建时间倒序）
    - AfterSaleCursorPagination: 售后列表游标分页（按创建时间倒序，默认每页 10 条）
"""

from rest_framework.pagination import CursorPagination
from utils.common_response import APIResponse


class ReviewCursorPagination(CursorPagination):
    """
    评价列表游标分页

    按 (created_at, id) 倒序游标翻页，不返回总数，避免大表 count 查询。
    输出格式：
    {
        "code": 100,
        "msg": "请求成功",
        "data": {
            "next": "?cursor=...",       // 下一页游标（None 表示没有下一页）
            "previous": "?cursor=...",   // 上一页游标（None 表示没有上一页）
            "results": [...]
        }
    }
    """

    page_size = 20
    page_size_query_param = "page_size"
    max_page_size = 50
    ordering = ("-created_at", "-id")

    def get_paginated_response(self, data):
        """重写分页响应，使用 APIResponse 统一格式（不返回 count）"""
        return APIResponse(
            data={
                "next": self.get_next_link(),
                "previous": self.get_previous_link(),
                "results": data,
            }
        )


class AfterSaleCursorPagination(ReviewCursorPagination):
    """售后列表游标分页：复用评价分页逻辑，默认每页 10 条"""

    page_size = 10
    max_page_size = 50
