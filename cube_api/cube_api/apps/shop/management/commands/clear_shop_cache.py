"""
清理商城与首页配置缓存的管理命令

适用场景：
    - 通过 SQL/外部脚本直接修改数据库，未触发 Django 模型信号导致缓存未失效
    - 批量数据导入完成后统一刷新缓存

使用方式：
    python manage.py clear_shop_cache
"""

from apps.home.services import BANNER_CACHE_KEY, MENU_CACHE_KEY
from apps.shop.services import (
    invalidate_category_cache,
    invalidate_product_cache,
    invalidate_review_summary_cache,
)
from django.core.cache import cache
from django.core.management.base import BaseCommand


class Command(BaseCommand):
    help = "清理商品、商品分类、评价汇总与首页菜单/轮播缓存（手工改库后使用）"

    def handle(self, *args, **options):
        invalidate_product_cache()
        invalidate_category_cache()
        invalidate_review_summary_cache()
        cache.delete(MENU_CACHE_KEY)
        cache.delete(BANNER_CACHE_KEY)
        self.stdout.write(self.style.SUCCESS("商城与首页缓存已清理"))
