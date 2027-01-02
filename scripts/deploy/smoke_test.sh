#!/bin/bash
# ICube 部署后只读 Smoke 测试
# 功能：部署/发布后用只读 GET 请求验证前端、文档、核心 API、FastAPI、Admin 与 GlitchTip
# 原则：
#   1. 只发 GET 请求，避免产生写库/支付等副作用
#   2. 核心项失败返回非 0（由 deploy_update.sh 触发回滚）
#   3. GlitchTip 为提示级，失败只输出 WARN，不阻断部署
#
# 常用调用：
#   bash scripts/deploy/smoke_test.sh
#   SMOKE_BASE_URL=http://127.0.0.1 SMOKE_HOST=bh6340.me SMOKE_RETRIES=3 SMOKE_WAIT=2 bash scripts/deploy/smoke_test.sh

set -uo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(cd "$SCRIPT_DIR/../.." && pwd)"
cd "$PROJECT_DIR" 2>/dev/null || true

SMOKE_BASE_URL="${SMOKE_BASE_URL:-http://127.0.0.1}"
SMOKE_RETRIES="${SMOKE_RETRIES:-3}"
SMOKE_WAIT="${SMOKE_WAIT:-2}"
SMOKE_TIMEOUT="${SMOKE_TIMEOUT:-10}"
SMOKE_GLITCHTIP_URL="${SMOKE_GLITCHTIP_URL:-http://127.0.0.1:3100/}"

resolve_smoke_host() {
    local host="${SMOKE_HOST:-}"
    local line

    if [ -z "$host" ] && [ -n "${ICUBE_HEALTHCHECK_HOST:-}" ]; then
        host="$ICUBE_HEALTHCHECK_HOST"
    fi

    if [ -z "$host" ] && [ -f .env ]; then
        while IFS= read -r line || [ -n "$line" ]; do
            line="${line%$'\r'}"
            case "$line" in
                ALLOWED_HOSTS=*)
                    host="${line#ALLOWED_HOSTS=}"
                    break
                    ;;
            esac
        done < .env
    fi

    host="${host#\"}"
    host="${host%\"}"
    host="${host#\'}"
    host="${host%\'}"
    host="${host%%,*}"
    host="${host//[[:space:]]/}"
    host="${host#.}"

    if [ "$host" = "*" ] || [ -z "$host" ]; then
        host="localhost"
    fi
    echo "$host"
}

SMOKE_HOST="$(resolve_smoke_host)"

PASS_COUNT=0
FAIL_COUNT=0
WARN_COUNT=0

# 输出辅助（避免依赖 deploy_update.sh 中的函数）
smoke_pass() { echo "  [PASS] $1"; PASS_COUNT=$((PASS_COUNT + 1)); }
smoke_fail() { echo "  [FAIL] $1"; FAIL_COUNT=$((FAIL_COUNT + 1)); }
smoke_warn() { echo "  [WARN] $1"; WARN_COUNT=$((WARN_COUNT + 1)); }

# GET 请求并写出 HTTP 状态码，响应体写入临时文件
request_code() {
    local url="$1"
    local method="$2"
    local body_file="$3"
    local use_host="$4"
    local code

    if [ "$use_host" = "yes" ]; then
        code=$(curl -sS --max-time "$SMOKE_TIMEOUT" -X "$method" \
            -H "Host: $SMOKE_HOST" \
            -o "$body_file" -w "%{http_code}" "$url" 2>/dev/null) || code="000"
    else
        code=$(curl -sS --max-time "$SMOKE_TIMEOUT" -X "$method" \
            -o "$body_file" -w "%{http_code}" "$url" 2>/dev/null) || code="000"
    fi
    echo "$code"
}

json_code_ok() {
    local body_file="$1"
    grep -Eq '"code"[[:space:]]*:[[:space:]]*100' "$body_file" 2>/dev/null
}

# 核心检查：URL + 期望状态码 + 可选 JSON code=100
check_core() {
    local name="$1"
    local path="$2"
    local expected="$3"
    local require_json="$4"
    local attempt=1
    local code="000"
    local body_file
    body_file=$(mktemp)

    while [ "$attempt" -le "$SMOKE_RETRIES" ]; do
        code=$(request_code "${SMOKE_BASE_URL}${path}" GET "$body_file" yes)
        if echo "$code" | grep -Eq "^($expected)$"; then
            if [ "$require_json" = "yes" ] && ! json_code_ok "$body_file"; then
                code="${code}(invalid-json-code)"
            else
                smoke_pass "$name -> $code"
                rm -f "$body_file"
                return 0
            fi
        fi
        [ "$attempt" -lt "$SMOKE_RETRIES" ] && sleep "$SMOKE_WAIT"
        attempt=$((attempt + 1))
    done

    smoke_fail "$name -> $code (${SMOKE_BASE_URL}${path})"
    rm -f "$body_file"
    return 1
}

# 提示级检查：失败只 WARN，不计入 FAIL
check_optional() {
    local name="$1"
    local url="$2"
    local attempt=1
    local code="000"
    local body_file
    body_file=$(mktemp)

    while [ "$attempt" -le "$SMOKE_RETRIES" ]; do
        code=$(request_code "$url" GET "$body_file" no)
        if echo "$code" | grep -Eq '^(200|204|301|302|307|308)$'; then
            smoke_pass "$name -> $code"
            rm -f "$body_file"
            return 0
        fi
        [ "$attempt" -lt "$SMOKE_RETRIES" ] && sleep "$SMOKE_WAIT"
        attempt=$((attempt + 1))
    done

    smoke_warn "$name -> $code (${url})，跳过（不阻断部署）"
    rm -f "$body_file"
    return 1
}

echo "========================================"
echo " ICube 部署后 Smoke 检查"
echo " 目标: $SMOKE_BASE_URL (Host: $SMOKE_HOST)"
echo "========================================"

# 核心检查（任一失败返回非 0）
check_core "前端首页" "/" "200" "no" || true
check_core "文档站" "/docs/" "200" "no" || true
check_core "首页 Banners API" "/api/home/banners/" "200" "yes" || true
check_core "公式分类 API" "/api/formula/categories/" "200" "yes" || true
check_core "商城商品 API" "/api/shop/products/" "200" "yes" || true
check_core "FastAPI 打乱健康检查" "/api/scramble/health" "200" "no" || true
check_core "Django Admin 登录页" "/admin/login/" "200|302" "no" || true

# 提示级检查（不阻断部署）
check_optional "GlitchTip 内部健康检查" "$SMOKE_GLITCHTIP_URL" || true

echo "----------------------------------------"
echo "Smoke 汇总: PASS=$PASS_COUNT FAIL=$FAIL_COUNT WARN=$WARN_COUNT"
echo "========================================"

if [ "$FAIL_COUNT" -gt 0 ]; then
    echo "Smoke 检查失败：存在 $FAIL_COUNT 个核心检查未通过"
    exit 1
fi

echo "Smoke 检查通过"
exit 0
