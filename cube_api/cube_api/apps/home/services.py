"""
首页模块缓存服务

导航菜单与轮播图属于低频变更的静态配置，读取频繁，
使用固定 key 缓存并在模型保存/删除时主动失效。
"""

from django.core.cache import cache

MENU_CACHE_KEY = "home:navigation:menus"
BANNER_CACHE_KEY = "home:banners"
MENU_CACHE_TTL = 1800  # 导航菜单缓存 30 分钟
BANNER_CACHE_TTL = 600  # 轮播图缓存 10 分钟


def clear_navigation_menu_cache():
    """导航菜单变更后清理缓存"""
    cache.delete(MENU_CACHE_KEY)


def clear_banner_cache():
    """轮播图变更后清理缓存"""
    cache.delete(BANNER_CACHE_KEY)
