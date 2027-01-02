#!/usr/bin/env python3
"""通过 Uptime Kuma API 幂等创建 ICube 监控项。

依赖：pip install uptime-kuma-api
推荐通过 scripts/monitoring/setup_kuma_monitors.sh 运行（自动创建独立 venv）。

环境变量：
    KUMA_URL                默认 http://127.0.0.1:3001
    KUMA_USERNAME           Uptime Kuma 管理员账号（必填）
    KUMA_PASSWORD           Uptime Kuma 管理员密码（必填）
    KUMA_NOTIFICATION_IDS   可选，逗号分隔的通知渠道 ID；未设置时自动复用已有通知渠道

用法：
    python3 scripts/monitoring/setup_kuma_monitors.py --dry-run
    KUMA_USERNAME=admin KUMA_PASSWORD=xxx python3 scripts/monitoring/setup_kuma_monitors.py
"""

import argparse
import os
import sys


def load_kuma_api():
    """延迟导入第三方依赖，保证 --dry-run 无需安装依赖即可运行。"""
    try:
        from uptime_kuma_api import MonitorType, UptimeKumaApi
    except ImportError:
        print(
            "缺少依赖 uptime-kuma-api，请先执行：\n"
            "  python3 -m venv ~/.cache/icube-kuma-venv\n"
            "  ~/.cache/icube-kuma-venv/bin/pip install uptime-kuma-api\n"
            "或直接运行 scripts/monitoring/setup_kuma_monitors.sh",
            file=sys.stderr,
        )
        raise SystemExit(1) from None
    return MonitorType, UptimeKumaApi


def build_monitors(base_domain: str, errors_domain: str) -> list[dict]:
    """生成需要创建的监控项定义。"""
    return [
        {
            "name": "ICube 首页",
            "url": f"https://{base_domain}/",
            "interval": 60,
            "expiryNotification": False,
        },
        {
            "name": "ICube API",
            "url": f"https://{base_domain}/api/home/banners/",
            "interval": 60,
            "keyword": '"code":100',
            "expiryNotification": False,
        },
        {
            "name": "ICube 文档",
            "url": f"https://{base_domain}/docs/",
            "interval": 300,
            "keyword": "ICube",
            "expiryNotification": False,
        },
        {
            "name": "FastAPI 打乱",
            "url": f"https://{base_domain}/api/scramble/health",
            "interval": 60,
            "expiryNotification": False,
        },
        {
            "name": "GlitchTip",
            "url": f"https://{errors_domain}/",
            "interval": 300,
            "expiryNotification": True,
        },
        {
            "name": "ICube 证书到期",
            "url": f"https://{base_domain}/",
            "interval": 3600,
            "expiryNotification": True,
        },
        {
            "name": "GlitchTip 证书到期",
            "url": f"https://{errors_domain}/",
            "interval": 3600,
            "expiryNotification": True,
        },
    ]


def resolve_notification_ids(api, raw_ids: str) -> list[int]:
    if raw_ids.strip():
        result = []
        for item in raw_ids.split(","):
            item = item.strip()
            if item:
                try:
                    result.append(int(item))
                except ValueError:
                    print(f"警告：忽略非法通知 ID: {item}", file=sys.stderr)
        return result

    try:
        notifications = api.get_notifications()
    except Exception as exc:  # noqa: BLE001
        print(f"提示：读取现有通知渠道失败，将不绑定通知：{exc}")
        return []

    ids = []
    if isinstance(notifications, list):
        for item in notifications:
            if isinstance(item, dict) and item.get("id") is not None:
                ids.append(item["id"])
    if ids:
        print(f"自动复用现有通知渠道 ID: {ids}")
    else:
        print("未发现现有通知渠道，监控项将不绑定通知（后续可在 UI 中配置）")
    return ids


def main() -> int:
    parser = argparse.ArgumentParser(description="创建 ICube 的 Uptime Kuma 监控项")
    parser.add_argument("--url", default=os.getenv("KUMA_URL", "http://127.0.0.1:3001"))
    parser.add_argument("--username", default=os.getenv("KUMA_USERNAME", "admin"))
    parser.add_argument("--password", default=os.getenv("KUMA_PASSWORD", ""))
    parser.add_argument("--base-domain", default=os.getenv("KUMA_BASE_DOMAIN", "bh6340.me"))
    parser.add_argument("--errors-domain", default=os.getenv("KUMA_ERRORS_DOMAIN", "errors.bh6340.me"))
    parser.add_argument("--dry-run", action="store_true")
    parser.add_argument("--update", action="store_true", help="已存在的同名监控项按定义更新")
    args = parser.parse_args()

    if not args.dry_run and not args.password:
        print("请设置 KUMA_PASSWORD 或传 --password", file=sys.stderr)
        return 2

    monitors = build_monitors(args.base_domain, args.errors_domain)
    print(f"目标 Uptime Kuma: {args.url}")
    print(f"计划维护监控项: {[m['name'] for m in monitors]}")

    if args.dry_run:
        for monitor in monitors:
            print(f"  [dry-run] {monitor}")
        return 0

    created = 0
    updated = 0
    skipped = 0
    failed = 0
    MonitorType, UptimeKumaApi = load_kuma_api()

    try:
        with UptimeKumaApi(args.url) as api:
            api.login(args.username, args.password)
            notification_ids = resolve_notification_ids(
                api, os.getenv("KUMA_NOTIFICATION_IDS", "")
            )
            existing_monitors = api.get_monitors()
            existing_by_name = {}
            if isinstance(existing_monitors, list):
                for item in existing_monitors:
                    if isinstance(item, dict) and item.get("name"):
                        existing_by_name[item["name"]] = item

            for spec in monitors:
                payload = {
                    "type": MonitorType.HTTP,
                    "name": spec["name"],
                    "url": spec["url"],
                    "interval": spec["interval"],
                    "retryInterval": spec["interval"],
                    "accepted_statuscodes": ["200-299"],
                    "method": "GET",
                    "maxredirects": 10,
                    "ignoreTls": False,
                    "upsideDown": False,
                    "expiryNotification": spec.get("expiryNotification", False),
                    "invertKeyword": False,
                }
                if spec.get("keyword"):
                    payload["keyword"] = spec["keyword"]
                if notification_ids:
                    payload["notificationIDList"] = notification_ids

                existing = existing_by_name.get(spec["name"])
                try:
                    if existing and args.update:
                        api.edit_monitor(existing["id"], **payload)
                        updated += 1
                        print(f"  [UPDATED] {spec['name']}")
                    elif existing:
                        skipped += 1
                        print(f"  [SKIP] {spec['name']}（已存在，使用 --update 更新）")
                    else:
                        result = api.add_monitor(**payload)
                        created += 1
                        monitor_id = result.get("monitorId") if isinstance(result, dict) else ""
                        print(f"  [CREATED] {spec['name']} (id={monitor_id})")
                except Exception as exc:  # noqa: BLE001
                    failed += 1
                    print(f"  [FAILED] {spec['name']}: {exc}", file=sys.stderr)
    except Exception as exc:  # noqa: BLE001
        print(f"连接/登录 Uptime Kuma 失败: {exc}", file=sys.stderr)
        return 1

    print(f"完成：created={created}, updated={updated}, skipped={skipped}, failed={failed}")
    return 1 if failed else 0


if __name__ == "__main__":
    raise SystemExit(main())
