"""
Home 模块测试

测试首页模块的核心功能，包括：
    - 首页数据聚合接口
    - 轮播图、公告等展示内容
"""

from apps.home.models import Banner, NavigationMenu
from django.core.cache import cache
from django.test import TestCase
from rest_framework import status


class HomeAPITest(TestCase):
    """首页 API 测试"""

    def setUp(self):
        super().setUp()
        cache.clear()

    def tearDown(self):
        cache.clear()
        super().tearDown()

    def test_banner_list_api(self):
        """测试轮播图列表接口"""
        response = self.client.get("/api/home/banners/")
        self.assertEqual(response.status_code, status.HTTP_200_OK)

    def test_banner_cache_hit_and_save_invalidation(self):
        """轮播图列表缓存命中，轮播图保存后失效"""
        banner = Banner.objects.create(title="轮播一", image="banners/test.png", is_active=True)
        url = "/api/home/banners/"

        first = self.client.get(url).data["data"]
        self.assertEqual(first[0]["title"], "轮播一")

        # 绕过信号直接改库，验证命中缓存
        Banner.objects.filter(pk=banner.pk).update(title="轮播直接改库")
        second = self.client.get(url).data["data"]
        self.assertEqual(second[0]["title"], "轮播一")

        # 正常保存通过信号清理缓存
        banner.title = "轮播二"
        banner.save()
        third = self.client.get(url).data["data"]
        self.assertEqual(third[0]["title"], "轮播二")

    def test_navigation_menu_cache_hit_and_save_invalidation(self):
        """导航菜单缓存命中，菜单保存后失效"""
        menu = NavigationMenu.objects.create(index="home", label="首页", path="/", category="main")
        url = "/api/home/navigation/menus/"

        first = self.client.get(url).data["data"]
        self.assertEqual(first[0]["label"], "首页")

        NavigationMenu.objects.filter(pk=menu.pk).update(label="菜单直接改库")
        second = self.client.get(url).data["data"]
        self.assertEqual(second[0]["label"], "首页")

        menu.label = "主页"
        menu.save()
        third = self.client.get(url).data["data"]
        self.assertEqual(third[0]["label"], "主页")
