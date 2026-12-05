import os

from celery import Celery

# 设置 Django 配置模块，确保 Celery 能加载 Django 设置
os.environ.setdefault("DJANGO_SETTINGS_MODULE", "cube_api.settings.dev")

app = Celery("cube_api")

# 从 Django settings 中读取 Celery 配置，统一配置入口
# 命名空间 CELERY_ 表示只读取 settings 中以 CELERY_ 开头的配置项
app.config_from_object("django.conf:settings", namespace="CELERY")

# 自动从各 app 的 tasks.py 中发现任务
app.autodiscover_tasks()
