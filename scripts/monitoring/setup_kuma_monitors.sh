#!/bin/bash
# 自动准备 Uptime Kuma API 依赖并创建 ICube 监控项
# 用法：
#   KUMA_USERNAME=admin KUMA_PASSWORD=xxx bash scripts/monitoring/setup_kuma_monitors.sh
#   KUMA_USERNAME=admin KUMA_PASSWORD=xxx bash scripts/monitoring/setup_kuma_monitors.sh --dry-run
#   KUMA_NOTIFICATION_IDS=1,2 bash scripts/monitoring/setup_kuma_monitors.sh

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
VENV_DIR="${KUMA_VENV:-$HOME/.cache/icube-kuma-venv}"

if ! command -v python3 >/dev/null 2>&1; then
    echo "未找到 python3，请先安装 Python 3" >&2
    exit 1
fi

if [ ! -x "$VENV_DIR/bin/python" ]; then
    echo "创建虚拟环境: $VENV_DIR"
    python3 -m venv "$VENV_DIR"
fi

if ! "$VENV_DIR/bin/python" -c "import uptime_kuma_api" >/dev/null 2>&1; then
    echo "安装依赖 uptime-kuma-api ..."
    "$VENV_DIR/bin/python" -m pip install --quiet --upgrade pip >/dev/null 2>&1 || true
    "$VENV_DIR/bin/python" -m pip install --quiet uptime-kuma-api
fi

exec "$VENV_DIR/bin/python" "$SCRIPT_DIR/setup_kuma_monitors.py" "$@"
