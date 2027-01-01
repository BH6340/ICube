"""Sentry 错误追踪初始化测试"""

from utils import sentry_init


def test_skip_when_test_mode(monkeypatch):
    """测试模式下即使配置 DSN 也不初始化"""
    monkeypatch.setattr(sentry_init, "_initialized", False)
    monkeypatch.setattr(sentry_init, "_IS_TEST", True)
    monkeypatch.setenv("SENTRY_DSN", "http://key@glitchtip:8000/1")
    calls = []
    monkeypatch.setattr(sentry_init.sentry_sdk, "init", lambda **kwargs: calls.append(kwargs))

    assert sentry_init.init_sentry() is False
    assert calls == []


def test_skip_when_dsn_empty(monkeypatch):
    """未配置 DSN 时不初始化"""
    monkeypatch.setattr(sentry_init, "_initialized", False)
    monkeypatch.setattr(sentry_init, "_IS_TEST", False)
    monkeypatch.delenv("SENTRY_DSN", raising=False)
    calls = []
    monkeypatch.setattr(sentry_init.sentry_sdk, "init", lambda **kwargs: calls.append(kwargs))

    assert sentry_init.init_sentry() is False
    assert calls == []


def test_init_once_with_env_config(monkeypatch):
    """配置 DSN 时按环境变量初始化，且幂等只执行一次"""
    monkeypatch.setattr(sentry_init, "_initialized", False)
    monkeypatch.setattr(sentry_init, "_IS_TEST", False)
    monkeypatch.setenv("SENTRY_DSN", "http://key@glitchtip:8000/1")
    monkeypatch.setenv("SENTRY_ENVIRONMENT", "production")
    monkeypatch.setenv("SENTRY_TRACES_SAMPLE_RATE", "0.25")
    monkeypatch.setenv("SENTRY_RELEASE", "abc123")
    calls = []
    monkeypatch.setattr(sentry_init.sentry_sdk, "init", lambda **kwargs: calls.append(kwargs))

    assert sentry_init.init_sentry() is True
    assert sentry_init.init_sentry() is False
    assert len(calls) == 1
    kwargs = calls[0]
    assert kwargs["dsn"] == "http://key@glitchtip:8000/1"
    assert kwargs["environment"] == "production"
    assert kwargs["release"] == "abc123"
    assert kwargs["traces_sample_rate"] == 0.25
    assert kwargs["max_request_body_size"] == "never"
    assert kwargs["data_collection"] == {
        "user_info": False,
        "cookies": {"mode": "off"},
        "http_bodies": [],
        "stack_frame_variables": False,
    }
    assert kwargs["before_send"] is sentry_init.before_send


def test_sample_rate_fallback_and_clamp(monkeypatch):
    """采样率非法时回退 0.1，超范围时收敛到 0~1"""
    monkeypatch.setenv("SENTRY_TRACES_SAMPLE_RATE", "not-a-number")
    assert sentry_init._parse_sample_rate() == 0.1
    monkeypatch.setenv("SENTRY_TRACES_SAMPLE_RATE", "-1")
    assert sentry_init._parse_sample_rate() == 0.0
    monkeypatch.setenv("SENTRY_TRACES_SAMPLE_RATE", "3")
    assert sentry_init._parse_sample_rate() == 1.0


def test_before_send_drops_4xx():
    """4xx 响应事件被丢弃（返回 None）"""
    event = {"contexts": {"response": {"status_code": 404}}}
    assert sentry_init.before_send(event, {}) is None


def test_before_send_scrubs_sensitive_info():
    """发送前脱敏敏感请求头、请求体、Cookie 与查询参数"""
    event = {
        "contexts": {"response": {"status_code": 500}},
        "request": {
            "headers": {
                "Authorization": "Token secret",
                "Cookie": "session=abc",
                "Content-Type": "application/json",
            },
            "data": {"password": "123456"},
            "cookies": {"session": "abc"},
            "query_string": "token=abc&page=1",
            "url": "https://bh6340.me/api/test?token=abc&page=1",
        },
    }
    result = sentry_init.before_send(event, {})
    assert result is event
    request = result["request"]
    assert "Authorization" not in request["headers"]
    assert "Cookie" not in request["headers"]
    assert request["headers"]["Content-Type"] == "application/json"
    assert "data" not in request
    assert "cookies" not in request
    assert request["query_string"] == "token=[Filtered]&page=1"
    assert request["url"] == "https://bh6340.me/api/test?token=[Filtered]&page=1"
