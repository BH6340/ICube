#!/usr/bin/env bash
# --------------------------------------------------------------
# ICube 服务端数据库转储脚本（crontab 入口）
# 通过 Docker mysqldump 导出数据库到 data/init_data.sql 并推送到 Git
# 手动一键执行
# python server_db_dump.py

# 或通过 shell 包装
# bash scripts/server_backup.sh

# 预览不执行
# python server_db_dump.py --dry-run

# 只导出不推送
# python server_db_dump.py --no-push

# 用法：每天 22:00 执行
#   0 22 * * * /home/bh/ICube/scripts/server_backup.sh >> /home/bh/ICube/logs/server-backup-cron.log 2>&1
# --------------------------------------------------------------
set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
cd "$PROJECT_DIR" || exit 1

mkdir -p "$PROJECT_DIR/logs"

# 找 Python 解释器
PYTHON_BIN=""
if [ -x "$PROJECT_DIR/.venv/bin/python" ]; then
    PYTHON_BIN="$PROJECT_DIR/.venv/bin/python"
elif command -v python3 >/dev/null 2>&1; then
    PYTHON_BIN="$(command -v python3)"
elif command -v python >/dev/null 2>&1; then
    PYTHON_BIN="$(command -v python)"
else
    echo "[$(date '+%F %T')] 找不到 python 解释器" >> "$PROJECT_DIR/logs/server-backup-cron.log"
    exit 1
fi

# 先加载主 .env，再用 .env.backup 覆盖（如存在）
if [ -f "$PROJECT_DIR/.env" ]; then
    set -a
    . "$PROJECT_DIR/.env"
    set +a
fi

if [ -f "$PROJECT_DIR/.env.backup" ]; then
    set -a
    . "$PROJECT_DIR/.env.backup"
    set +a
fi

export REPO_PATH="$PROJECT_DIR"

echo ""
echo "============================================================"
echo "[$(date '+%F %T')] 开始服务端数据库转储 @ $(hostname)"
echo "  PROJECT_DIR = $PROJECT_DIR"
echo "  PYTHON_BIN  = $PYTHON_BIN"
echo "============================================================"

RC=0
"$PYTHON_BIN" "$PROJECT_DIR/scripts/server_db_dump.py" || RC=$?

# 备份 GlitchTip PostgreSQL 数据库（容器未运行/未安装时自动跳过，不影响主备份结果）
backup_glitchtip() {
    command -v docker >/dev/null 2>&1 || return 0
    docker compose ps --status running --services 2>/dev/null | grep -qx glitchtip_db || return 0

    local backup_dir="$PROJECT_DIR/backups/glitchtip"
    local backup_file="$backup_dir/glitchtip_$(date '+%Y%m%d_%H%M%S').sql.gz"
    mkdir -p "$backup_dir"

    if docker compose exec -T glitchtip_db pg_dump -U glitchtip glitchtip | gzip > "$backup_file"; then
        echo "[$(date '+%F %T')] GlitchTip 数据库已备份: $backup_file"
        # 保留最近 7 天备份，与 Redis 备份策略一致
        find "$backup_dir" -name 'glitchtip_*.sql.gz' -mtime +7 -delete
    else
        rm -f "$backup_file"
        echo "[$(date '+%F %T')] GlitchTip 数据库备份失败（不影响主备份流程）"
    fi
}
backup_glitchtip

if [ "$RC" -eq 0 ]; then
    echo "[$(date '+%F %T')] 转储成功 (exit=0)"
else
    echo "[$(date '+%F %T')] 转储失败 (exit=$RC)"
fi

exit $RC
