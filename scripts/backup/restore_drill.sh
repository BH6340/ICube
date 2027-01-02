#!/usr/bin/env bash
# 备份恢复演练入口（供 cron 与手动调用）
# 用法：
#   bash scripts/backup/restore_drill.sh --force     # 立即执行
#   bash scripts/backup/restore_drill.sh --if-due    # 到期才执行（cron）

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
PROJECT_DIR="$(cd "$SCRIPT_DIR/../.." && pwd)"

PYTHON_BIN=""
if [ -x "$PROJECT_DIR/.venv/bin/python" ]; then
    PYTHON_BIN="$PROJECT_DIR/.venv/bin/python"
elif command -v python3 >/dev/null 2>&1; then
    PYTHON_BIN="$(command -v python3)"
elif command -v python >/dev/null 2>&1; then
    PYTHON_BIN="$(command -v python)"
else
    echo "[restore-drill] 找不到 python 解释器" >&2
    exit 1
fi

exec "$PYTHON_BIN" "$SCRIPT_DIR/restore_drill.py" "$@"
