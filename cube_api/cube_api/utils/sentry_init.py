"""
Sentry 错误追踪初始化模块

通过环境变量配置自建 GlitchTip（兼容 Sentry SDK）：
    - SENTRY_DSN：后端 DSN，留空则不上报
    - SENTRY_ENVIRONMENT：环境标识，默认按配置模块推断
    - SENTRY_TRACES_SAMPLE_RATE：性能事务采样率，默认 0.1
    - SENTRY_RELEASE：版本标识，可选

设计要点：
    - 测试模式自动跳过，避免测试/CI 产生外部网络请求
    - 模块级幂等标志，settings 加载与多进程启动重复调用只初始化一次
    - before_send 过滤 4xx 响应，并脱敏请求头与查询参数中的敏感信息
"""

import os
import re
import sys

import sentry_sdk
from sentry_sdk.integrations.celery import CeleryIntegration
from sentry_sdk.integrations.django import DjangoIntegration

_IS_TEST = "test" in sys.argv or "pytest" in sys.modules
_initialized = False

_SENSITIVE_HEADERS = {"authorization", "cookie", "set-cookie", "x-csrftoken", "x-api-key"}
_SENSITIVE_QUERY_RE = re.compile(r"(?i)\b(token|access_token|refresh_token|password|secret|key)=([^&]*)")
_SENSITIVE_URL_RE = re.compile(r"(?i)([?&](?:token|access_token|refresh_token|password|secret|key)=)[^&]*")


def _parse_sample_rate() -> float:
    """解析并约束事务采样率到 0.0~1.0，非法值回退默认 0.1。"""
    raw = os.getenv("SENTRY_TRACES_SAMPLE_RATE", "0.1").strip()
    try:
        rate = float(raw)
    except (TypeError, ValueError):
        return 0.1
    return min(max(rate, 0.0), 1.0)


def _response_status(event: dict):
    """尝试从事件上下文或标签中读取 HTTP 响应状态码。"""
    contexts = event.get("contexts")
    if isinstance(contexts, dict):
        response = contexts.get("response")
        if isinstance(response, dict) and response.get("status_code"):
            return response.get("status_code")
    tags = event.get("tags")
    if isinstance(tags, dict) and tags.get("http.status_code"):
        return tags.get("http.status_code")
    return None


def _scrub_request(event: dict) -> None:
    """删除事件中可能包含凭据的请求头、请求体、Cookie 与查询参数。"""
    request = event.get("request")
    if not isinstance(request, dict):
        return

    headers = request.get("headers")
    if isinstance(headers, dict):
        for key in list(headers):
            if key.lower() in _SENSITIVE_HEADERS:
                headers.pop(key, None)

    request.pop("data", None)
    request.pop("cookies", None)

    query = request.get("query_string")
    if isinstance(query, str):
        request["query_string"] = _SENSITIVE_QUERY_RE.sub(r"\1=[Filtered]", query)

    url = request.get("url")
    if isinstance(url, str):
        request["url"] = _SENSITIVE_URL_RE.sub(r"\1[Filtered]", url)


def before_send(event: dict, hint: dict | None = None):
    """发送前过滤：丢弃 4xx 响应事件，并清洗敏感信息。"""
    status = _response_status(event)
    if status is not None:
        try:
            code = int(status)
        except (TypeError, ValueError):
            code = None
        if code is not None and 400 <= code < 500:
            return None
    _scrub_request(event)
    return event


def init_sentry() -> bool:
    """初始化 Sentry；测试模式或未配置 DSN 时跳过。返回是否执行了初始化。"""
    global _initialized
    if _initialized or _IS_TEST:
        return False

    dsn = os.getenv("SENTRY_DSN", "").strip()
    if not dsn:
        return False

    environment = os.getenv("SENTRY_ENVIRONMENT", "").strip()
    if not environment:
        settings_module = os.getenv("DJANGO_SETTINGS_MODULE", "")
        environment = "production" if "prod" in settings_module else "development"
    release = os.getenv("SENTRY_RELEASE", "").strip() or None

    sentry_sdk.init(
        dsn=dsn,
        environment=environment,
        release=release,
        integrations=[DjangoIntegration(), CeleryIntegration()],
        traces_sample_rate=_parse_sample_rate(),
        max_request_body_size="never",
        data_collection={
            "user_info": False,
            "cookies": {"mode": "off"},
            "http_bodies": [],
            "stack_frame_variables": False,
        },
        before_send=before_send,
    )
    _initialized = True
    return True
