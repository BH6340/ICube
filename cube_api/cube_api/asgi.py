"""
ASGI config for cube_api project.

暴露 ASGI 可调用对象，支持 HTTP 和 WebSocket。
"""

import os

from django.core.asgi import get_asgi_application

os.environ.setdefault("DJANGO_SETTINGS_MODULE", "cube_api.settings.prod")

django_asgi_app = get_asgi_application()

# 在 Django 初始化后导入 channels 相关模块
from apps.notifications.routing import websocket_urlpatterns
from channels.auth import AuthMiddlewareStack
from channels.routing import ProtocolTypeRouter, URLRouter

application = ProtocolTypeRouter(
    {
        "http": django_asgi_app,
        "websocket": AuthMiddlewareStack(URLRouter(websocket_urlpatterns)),
    }
)
