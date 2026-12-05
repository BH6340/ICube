"""
生产环境配置文件

该文件继承自 dev.py，仅覆盖生产环境需要修改的配置项。
通过环境变量配置敏感信息，确保生产环境安全。

配置覆盖项：
    1. DEBUG = False（禁用调试模式）
    2. SECRET_KEY（通过环境变量配置）
    3. ALLOWED_HOSTS（通过环境变量配置）
    4. CORS_ALLOWED_ORIGINS（根据环境变量生成来源列表并开启凭证支持）
    5. DATABASES（生产环境 MySQL 数据库配置及字符集设定）
    6. CACHES（生产环境 Redis 配置及独立前缀）
    7. django-unfold 配置（X_FRAME_OPTIONS 设定）
    8. STATIC_ROOT（静态文件收集目录）
    9. 邮件 SMTP 配置（生产环境邮件服务器与认证设定）
"""

import os

# 继承开发环境配置，再覆盖生产环境差异项
from .dev import *

# ==================== 安全配置 ====================

# 生产环境必须禁用调试模式
# DEBUG = True 会暴露详细错误信息，不可用于生产环境
DEBUG = False

# Django 加密签名密钥，生产环境必须通过 SECRET_KEY 覆盖
# 默认值仅作为启动兜底，不应在真实生产环境使用
SECRET_KEY = os.getenv("SECRET_KEY", SECRET_KEY)

# ALLOWED_HOSTS 使用逗号分隔的主机名，不包含协议和端口
# 额外保留 Docker 服务名、容器名和本地回环地址
ALLOWED_HOSTS = [h.strip() for h in os.getenv("ALLOWED_HOSTS", "").split(",") if h.strip()] + [
    "localhost",
    "127.0.0.1",
    "icube_api",
    "api",
    "8.136.100.251",
]

# Nginx 终止 SSL 后通过 HTTP 转发给 Django，需信任 X-Forwarded-Proto 头判断真实协议
SECURE_PROXY_SSL_HEADER = ("HTTP_X_FORWARDED_PROTO", "https")
USE_X_FORWARDED_HOST = True

# ==================== CORS 配置 ====================

# ALLOWED_ORIGIN 使用逗号分隔的主机名（不含协议），与 ALLOWED_HOSTS 格式一致
_allowed_origins = [host.strip() for host in os.getenv("ALLOWED_ORIGIN", "").split(",") if host.strip()]
CORS_ALLOWED_ORIGINS = [f"{scheme}://{host}" for host in _allowed_origins for scheme in ["http", "https"]] + [
    "http://localhost",
    "https://localhost",
]

# 显式关闭开发环境的全开放开关，使上方白名单生效
CORS_ALLOW_ALL_ORIGINS = False

# 允许跨源请求携带 Cookie、Authorization 等凭证
CORS_ALLOW_CREDENTIALS = True

# ==================== CSRF 配置 ====================

# Django 4.0+ 要求 HTTPS 请求显式声明信任来源，否则 CSRF 验证失败
# 非标准端口（如 8443）时，浏览器的 Origin 头包含端口，需在信任来源中带上端口
# 通过 HTTPS_PORT 环境变量配置，不填则不追加带端口的来源
_https_port = os.getenv("HTTPS_PORT", "").strip()
_csrf_base = [f"{scheme}://{host}" for host in _allowed_origins for scheme in ["https", "http"]]
_csrf_with_port = (
    [f"{scheme}://{host}:{_https_port}" for host in _allowed_origins for scheme in ["https", "http"]]
    if _https_port
    else []
)
CSRF_TRUSTED_ORIGINS = (
    _csrf_base
    + _csrf_with_port
    + [
        "http://localhost",
        "https://localhost",
    ]
)

# ==================== 数据库配置 ====================

# 生产数据库参数优先从环境变量读取
DATABASES = {
    "default": {
        "ENGINE": "django.db.backends.mysql",
        "NAME": os.getenv("DB_NAME", "icube_db"),  # 数据库名称
        "USER": os.getenv("DB_USER", "icube_api"),  # 数据库用户名
        "PASSWORD": os.getenv("DB_PASSWORD", "icube123"),  # 数据库密码（必须通过环境变量配置）
        "HOST": os.getenv("DB_HOST", "db"),  # 数据库主机（Docker 环境中使用服务名 'db'）
        "PORT": os.getenv("DB_PORT", "3306"),  # 数据库端口
        "OPTIONS": {
            "charset": "utf8mb4",  # 使用 utf8mb4 字符集，支持 emoji 表情
        },
    }
}

# ==================== 缓存配置 ====================

CACHES = {
    "default": {
        "BACKEND": "django_redis.cache.RedisCache",
        # Docker 网络内通过 redis 服务名连接
        "LOCATION": os.getenv("REDIS_URL", "redis://redis:6379/1"),
        # 复用 dev.py 的阻塞连接池与 JSON 序列化配置
        "OPTIONS": REDIS_BASE_OPTIONS,
        "KEY_PREFIX": "icube_prod",  # 生产环境使用独立的键前缀
        "TIMEOUT": 86400,  # 默认缓存有效期：24 小时
    }
}

# ==================== Celery 配置 ====================

# Broker 使用 Redis，与缓存使用不同的 db（db 2），避免互相干扰
CELERY_BROKER_URL = os.getenv("CELERY_BROKER_URL", "redis://redis:6379/2")

# 不配置结果后端，邮件类任务不需要获取返回值
CELERY_RESULT_BACKEND = None

# 任务序列化方式：JSON（安全，不使用 pickle）
CELERY_TASK_SERIALIZER = "json"
CELERY_ACCEPT_CONTENT = ["json"]
CELERY_RESULT_SERIALIZER = "json"

# 时区与 Django 保持一致
CELERY_TIMEZONE = TIME_ZONE

# 禁用 worker 间 mingle（单 worker 场景不需要，且 kombu 5.4.x 在 Redis 7.x 下有 Lua 脚本兼容问题）
CELERY_WORKER_ENABLE_MINGLE = False

# ==================== django-unfold 配置 ====================

# 允许同源页面嵌入管理后台，满足 Unfold 组件需求
X_FRAME_OPTIONS = "SAMEORIGIN"

# ==================== 静态文件配置 ====================

# collectstatic 输出目录，由 Nginx 通过共享卷提供静态资源
STATIC_ROOT = os.path.join(BASE_DIR, "collected_static")

# ==================== 邮件 SMTP 配置 ====================

# 生产环境通过环境变量覆盖邮件配置
EMAIL_HOST = os.getenv("EMAIL_HOST", "smtp.qq.com")
EMAIL_PORT = int(os.getenv("EMAIL_PORT", 465))
EMAIL_USE_SSL = os.getenv("EMAIL_USE_SSL", "True") == "True"
EMAIL_HOST_USER = os.getenv("EMAIL_HOST_USER", "")
EMAIL_HOST_PASSWORD = os.getenv("EMAIL_HOST_PASSWORD", "")
EMAIL_DISPLAY_NAME = os.getenv("EMAIL_DISPLAY_NAME", "ICube魔方平台")
DEFAULT_FROM_EMAIL = os.getenv(
    "DEFAULT_FROM_EMAIL", f'"{EMAIL_DISPLAY_NAME}" <{EMAIL_HOST_USER}>' if EMAIL_HOST_USER else EMAIL_HOST_USER
)
# 生产环境不禁用任何邮箱后缀
EMAIL_TEST_SUFFIXES = []

# SMTP 发送开关：False 时所有邮箱都用 999999 固定验证码（服务器端口被封时使用）
EMAIL_SMTP_ENABLED = os.getenv("EMAIL_SMTP_ENABLED", "True") == "True"

# ==================== Channels 配置 ====================

# Channel Layer 使用独立的 Redis db（db 3），与缓存、Celery 隔离
# 生产环境 Docker 网络内通过服务名 redis 连接
CHANNEL_LAYERS = {
    "default": {
        "BACKEND": "channels_redis.core.RedisChannelLayer",
        "CONFIG": {
            "hosts": [{"address": ("redis", 6379), "db": 3}],
            "channel_capacity": 100,
        },
    },
}
