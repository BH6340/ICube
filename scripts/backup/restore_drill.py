#!/usr/bin/env python3
"""ICube 备份恢复演练脚本。

从最新备份恢复 MySQL、GlitchTip PostgreSQL 到临时容器并校验，
对 Redis RDB 做加载校验、对 AOF 压缩包做完整性校验。
只读备份文件，不触碰生产容器与数据卷；失败时写状态并发送邮件告警。
"""

import argparse
import gzip
import html
import json
import os
import re
import shutil
import socket
import subprocess
import sys
import tarfile
import tempfile
import time
from datetime import datetime, timedelta
from pathlib import Path

try:
    import fcntl
except ImportError:
    fcntl = None

PROJECT_DIR = Path(__file__).resolve().parents[2]
LOG_DIR = PROJECT_DIR / 'logs'
STATE_FILE = LOG_DIR / 'restore-drill-state.json'
LOG_FILE = LOG_DIR / 'restore-drill.log'
LOCK_FILE = LOG_DIR / 'restore-drill.lock'

MYSQL_IMAGE = 'mysql:8.0'
POSTGRES_IMAGE = 'postgres:18'
REDIS_IMAGE = 'redis:7-alpine'
MYSQL_PASSWORD = 'drill_root_pw'
POSTGRES_PASSWORD = 'drill_pg_pw'

MYSQL_READY_TIMEOUT = 120
POSTGRES_READY_TIMEOUT = 60
REDIS_READY_TIMEOUT = 30
IMPORT_TIMEOUT = 600
QUERY_TIMEOUT = 30
CONTAINER_CLEANUP_TIMEOUT = 30
FAILURE_RETRY_HOURS = 24
USE_PATTERN = re.compile(r'^USE\s+`([^`]+)`\s*;', re.IGNORECASE)


def log(message, level='INFO'):
    timestamp = datetime.now().astimezone().strftime('%Y-%m-%d %H:%M:%S')
    line = f'[{timestamp}] [{level}] {message}'
    print(line)
    try:
        LOG_DIR.mkdir(parents=True, exist_ok=True)
        with open(LOG_FILE, 'a', encoding='utf-8') as handle:
            handle.write(line + '\n')
    except OSError:
        pass


def now_local():
    return datetime.now().astimezone()


def parse_time(value):
    if not value:
        return None
    try:
        parsed = datetime.fromisoformat(value)
    except (TypeError, ValueError):
        return None
    if parsed.tzinfo is None:
        parsed = parsed.astimezone()
    return parsed


def load_state():
    if not STATE_FILE.is_file():
        return None
    try:
        data = json.loads(STATE_FILE.read_text(encoding='utf-8'))
    except (OSError, json.JSONDecodeError):
        return None
    return data if isinstance(data, dict) else None


def save_state(state):
    LOG_DIR.mkdir(parents=True, exist_ok=True)
    temp_file = STATE_FILE.with_name(f'{STATE_FILE.name}.tmp.{os.getpid()}')
    temp_file.write_text(
        json.dumps(state, ensure_ascii=False, indent=2) + '\n',
        encoding='utf-8',
    )
    os.replace(temp_file, STATE_FILE)


def check_due(state, interval_days):
    now = now_local()
    last_success = parse_time((state or {}).get('last_success_at'))
    if last_success:
        elapsed = now - last_success
        if elapsed < timedelta(days=interval_days):
            return False, f'距上次成功 {elapsed.days} 天，未到期（间隔 {interval_days} 天）'
    if state and state.get('last_result') == 'failed':
        last_attempt = parse_time(state.get('last_attempt_at'))
        if last_attempt:
            elapsed = now - last_attempt
            if elapsed < timedelta(hours=FAILURE_RETRY_HOURS):
                hours = elapsed.total_seconds() / 3600
                return False, f'上次失败仅 {hours:.1f} 小时，{FAILURE_RETRY_HOURS} 小时内不重试'
    return True, '已到期，开始执行恢复演练'


class DrillLock:
    def __init__(self):
        self._handle = None

    def acquire(self):
        LOG_DIR.mkdir(parents=True, exist_ok=True)
        self._handle = open(LOCK_FILE, 'a+', encoding='utf-8')
        if fcntl is None:
            return True
        try:
            fcntl.flock(self._handle.fileno(), fcntl.LOCK_EX | fcntl.LOCK_NB)
        except BlockingIOError:
            self._handle.close()
            self._handle = None
            return False
        self._handle.seek(0)
        self._handle.truncate()
        self._handle.write(str(os.getpid()))
        self._handle.flush()
        return True

    def release(self):
        if self._handle is None:
            return
        try:
            if fcntl is not None:
                fcntl.flock(self._handle.fileno(), fcntl.LOCK_UN)
        except OSError:
            pass
        try:
            self._handle.close()
        except OSError:
            pass
        self._handle = None


def decode_output(data):
    if data is None:
        return ''
    if isinstance(data, bytes):
        return data.decode('utf-8', errors='replace')
    return data


def tail_text(text, max_lines=5):
    lines = decode_output(text).strip().splitlines()
    return '\n'.join(lines[-max_lines:]) if lines else ''


def run_text(cmd, timeout=QUERY_TIMEOUT):
    return subprocess.run(
        cmd,
        capture_output=True,
        text=True,
        encoding='utf-8',
        errors='replace',
        timeout=timeout,
    )


def run_with_input(cmd, input_path, timeout=IMPORT_TIMEOUT):
    with open(input_path, 'rb') as stdin_handle:
        return subprocess.run(
            cmd,
            stdin=stdin_handle,
            capture_output=True,
            timeout=timeout,
        )


def display_path(path):
    if path is None:
        return '-'
    try:
        return str(Path(path).resolve().relative_to(PROJECT_DIR))
    except (OSError, ValueError):
        return str(path)


def resolve_override_path(env_name):
    value = os.environ.get(env_name, '').strip()
    if not value:
        return None
    path = Path(value).expanduser()
    if not path.is_absolute():
        path = PROJECT_DIR / path
    return path


def docker_available():
    try:
        result = run_text(['docker', 'info'], timeout=15)
    except Exception as exc:
        raise RuntimeError(f'Docker 不可用: {exc}')
    if result.returncode != 0:
        detail = tail_text(result.stderr or result.stdout, 3)
        raise RuntimeError(f'Docker 不可用: {detail}')


def require_image(image):
    result = run_text(['docker', 'image', 'inspect', image], timeout=15)
    if result.returncode != 0:
        raise RuntimeError(f'缺少镜像 {image}，请先完成部署或拉取镜像')


def container_name(kind):
    return f'icube_restore_drill_{kind}_{os.getpid()}_{int(time.time())}'


def container_running(name):
    result = run_text(['docker', 'inspect', '-f', '{{.State.Running}}', name], timeout=10)
    return result.returncode == 0 and result.stdout.strip() == 'true'


def docker_logs(name, lines=20):
    try:
        result = run_text(['docker', 'logs', '--tail', str(lines), name], timeout=15)
    except Exception:
        return ''
    return tail_text(f'{result.stdout}\n{result.stderr}', max_lines=lines)


def cleanup_container(name):
    try:
        subprocess.run(
            ['docker', 'rm', '-f', name],
            capture_output=True,
            timeout=CONTAINER_CLEANUP_TIMEOUT,
        )
    except Exception:
        pass


def find_mysql_backup():
    override = resolve_override_path('RESTORE_DRILL_MYSQL_FILE')
    if override is not None:
        return override
    primary = PROJECT_DIR / 'data' / 'init_data.sql'
    if primary.is_file() and primary.stat().st_size > 0:
        return primary
    backups = [
        path
        for path in (PROJECT_DIR / 'data').glob('init_data.sql.backup_*')
        if path.is_file()
    ]
    if backups:
        return max(backups, key=lambda path: (path.stat().st_mtime, path.name))
    return primary


def analyze_mysql_dump(path):
    if not path.is_file():
        raise RuntimeError(f'MySQL 备份文件不存在: {display_path(path)}')
    size = path.stat().st_size
    if size <= 0:
        raise RuntimeError(f'MySQL 备份文件为空: {display_path(path)}')
    expected_tables = 0
    db_name = 'icube_db'
    with open(path, 'r', encoding='utf-8', errors='replace') as handle:
        for line in handle:
            if line.startswith('CREATE TABLE '):
                expected_tables += 1
            elif line.startswith('USE '):
                match = USE_PATTERN.match(line)
                if match:
                    db_name = match.group(1)
    if expected_tables == 0:
        raise RuntimeError(f'MySQL 备份未包含 CREATE TABLE 语句: {display_path(path)}')
    return db_name, expected_tables, size


def query_mysql_lines(name, sql):
    result = run_text(
        [
            'docker', 'exec',
            '-e', f'MYSQL_PWD={MYSQL_PASSWORD}',
            name,
            'mysql', '-uroot', '-N', '-B', '-e', sql,
        ],
        timeout=QUERY_TIMEOUT,
    )
    if result.returncode != 0:
        detail = tail_text(result.stderr or result.stdout, 3)
        raise RuntimeError(f'MySQL 查询失败: {detail}')
    return [line.strip() for line in result.stdout.splitlines() if line.strip()]


def query_mysql_scalar(name, sql):
    lines = query_mysql_lines(name, sql)
    if not lines:
        raise RuntimeError(f'MySQL 查询无结果: {sql}')
    try:
        return int(lines[0])
    except ValueError as exc:
        raise RuntimeError(f'MySQL 查询结果无法解析: {lines[0]}') from exc


def wait_for_mysql(name, timeout=MYSQL_READY_TIMEOUT):
    deadline = time.monotonic() + timeout
    last_error = ''
    while time.monotonic() < deadline:
        if not container_running(name):
            last_error = '临时容器已退出'
            break
        result = run_text(
            [
                'docker', 'exec',
                '-e', f'MYSQL_PWD={MYSQL_PASSWORD}',
                name,
                'mysql', '-h', '127.0.0.1', '-uroot', '-N', '-B', '-e', 'SELECT 1',
            ],
            timeout=10,
        )
        if result.returncode == 0 and result.stdout.strip() == '1':
            return
        last_error = tail_text(result.stderr or result.stdout, 2)
        time.sleep(2)
    logs = docker_logs(name)
    detail = f'{last_error}\n{logs}'.strip()
    raise RuntimeError(f'MySQL 临时容器未就绪: {detail or "超时"}')


def drill_mysql():
    path = find_mysql_backup()
    db_name, expected_tables, size = analyze_mysql_dump(path)
    require_image(MYSQL_IMAGE)
    name = container_name('mysql')
    log(f'[MySQL] 使用备份: {display_path(path)}（{size / 1024:.1f} KB，期望表数 {expected_tables}）')
    try:
        result = run_text(
            [
                'docker', 'run', '-d', '--rm', '--name', name,
                '-e', f'MYSQL_ROOT_PASSWORD={MYSQL_PASSWORD}',
                '-e', f'MYSQL_DATABASE={db_name}',
                MYSQL_IMAGE, '--skip-log-bin',
            ],
            timeout=60,
        )
        if result.returncode != 0:
            detail = tail_text(result.stderr or result.stdout, 3)
            raise RuntimeError(f'启动 MySQL 临时容器失败: {detail}')
        wait_for_mysql(name)
        log('[MySQL] 临时容器已就绪，开始导入...')
        import_result = run_with_input(
            [
                'docker', 'exec', '-i',
                '-e', f'MYSQL_PWD={MYSQL_PASSWORD}',
                name,
                'mysql', '-uroot', '--default-character-set=utf8mb4',
            ],
            path,
            timeout=IMPORT_TIMEOUT,
        )
        if import_result.returncode != 0:
            detail = tail_text(
                decode_output(import_result.stderr) or decode_output(import_result.stdout),
                5,
            )
            raise RuntimeError(f'导入 MySQL 备份失败: {detail}')

        actual_tables = query_mysql_scalar(
            name,
            f"SELECT COUNT(*) FROM information_schema.tables WHERE table_schema='{db_name}' AND table_type='BASE TABLE'",
        )
        if actual_tables != expected_tables:
            raise RuntimeError(f'MySQL 恢复表数不一致: 期望 {expected_tables}，实际 {actual_tables}')
        if actual_tables <= 0:
            raise RuntimeError('MySQL 恢复后表数为 0')

        table_names = set(
            query_mysql_lines(
                name,
                f"SELECT table_name FROM information_schema.tables WHERE table_schema='{db_name}' AND table_type='BASE TABLE'",
            )
        )
        required_tables = ['django_migrations', 'accounts_user', 'forum_post', 'formula_formula']
        missing = [table for table in required_tables if table not in table_names]
        if missing:
            raise RuntimeError(f'MySQL 缺少关键表: {", ".join(missing)}')

        key_row_counts = {}
        for table in ['django_migrations', 'accounts_user', 'forum_post']:
            key_row_counts[table] = query_mysql_scalar(
                name,
                f'SELECT COUNT(*) FROM `{db_name}`.`{table}`',
            )
        if key_row_counts['django_migrations'] <= 0:
            raise RuntimeError('MySQL django_migrations 表行数为 0')

        log(f'[MySQL] 恢复校验通过: 表数={actual_tables}, 行数={key_row_counts}')
        return {
            'file': display_path(path),
            'size_kb': round(size / 1024, 1),
            'expected_tables': expected_tables,
            'actual_tables': actual_tables,
            'key_row_counts': key_row_counts,
        }
    finally:
        cleanup_container(name)


def find_glitchtip_backup():
    override = resolve_override_path('RESTORE_DRILL_GLITCHTIP_FILE')
    if override is not None:
        return override
    backup_dir = PROJECT_DIR / 'backups' / 'glitchtip'
    backups = [path for path in backup_dir.glob('glitchtip_*.sql.gz') if path.is_file()]
    if backups:
        return max(backups, key=lambda path: (path.stat().st_mtime, path.name))
    return None


def analyze_glitchtip_dump(path):
    if path is None:
        raise RuntimeError('未找到 GlitchTip 备份文件: backups/glitchtip/glitchtip_*.sql.gz')
    if not path.is_file():
        raise RuntimeError(f'GlitchTip 备份文件不存在: {display_path(path)}')
    size = path.stat().st_size
    if size <= 0:
        raise RuntimeError(f'GlitchTip 备份文件为空: {display_path(path)}')
    expected_tables = 0
    try:
        with gzip.open(path, 'rb') as handle:
            for line in handle:
                if line.startswith(b'CREATE TABLE '):
                    expected_tables += 1
    except (OSError, EOFError) as exc:
        raise RuntimeError(f'GlitchTip 备份 gzip 损坏: {exc}') from exc
    if expected_tables == 0:
        raise RuntimeError(f'GlitchTip 备份未包含 CREATE TABLE 语句: {display_path(path)}')
    return expected_tables, size


def query_pg_scalar(name, sql):
    result = run_text(
        ['docker', 'exec', name, 'psql', '-U', 'glitchtip', '-d', 'glitchtip', '-tAc', sql],
        timeout=QUERY_TIMEOUT,
    )
    if result.returncode != 0:
        detail = tail_text(result.stderr or result.stdout, 3)
        raise RuntimeError(f'PostgreSQL 查询失败: {detail}')
    output = result.stdout.strip()
    if not output:
        raise RuntimeError(f'PostgreSQL 查询无结果: {sql}')
    try:
        return int(output.splitlines()[0].strip())
    except ValueError as exc:
        raise RuntimeError(f'PostgreSQL 查询结果无法解析: {output}') from exc


def wait_for_postgres(name, timeout=POSTGRES_READY_TIMEOUT):
    deadline = time.monotonic() + timeout
    last_error = ''
    while time.monotonic() < deadline:
        if not container_running(name):
            last_error = '临时容器已退出'
            break
        ready = run_text(
            ['docker', 'exec', name, 'pg_isready', '-h', '127.0.0.1', '-U', 'glitchtip', '-d', 'glitchtip'],
            timeout=10,
        )
        if ready.returncode == 0:
            check = run_text(
                ['docker', 'exec', name, 'psql', '-U', 'glitchtip', '-d', 'glitchtip', '-tAc', 'SELECT 1'],
                timeout=10,
            )
            if check.returncode == 0 and check.stdout.strip() == '1':
                return
        last_error = tail_text(ready.stderr or ready.stdout, 2)
        time.sleep(1)
    logs = docker_logs(name)
    detail = f'{last_error}\n{logs}'.strip()
    raise RuntimeError(f'PostgreSQL 临时容器未就绪: {detail or "超时"}')


def drill_glitchtip():
    path = find_glitchtip_backup()
    expected_tables, size = analyze_glitchtip_dump(path)
    require_image(POSTGRES_IMAGE)
    name = container_name('pg')
    log(f'[GlitchTip] 使用备份: {display_path(path)}（{size / 1024:.1f} KB，期望表数 {expected_tables}）')
    try:
        with tempfile.TemporaryDirectory(prefix='icube_restore_drill_pg_') as tmpdir:
            sql_path = Path(tmpdir) / 'glitchtip.sql'
            with gzip.open(path, 'rb') as source, open(sql_path, 'wb') as target:
                shutil.copyfileobj(source, target)
            result = run_text(
                [
                    'docker', 'run', '-d', '--rm', '--name', name,
                    '-e', 'POSTGRES_USER=glitchtip',
                    '-e', f'POSTGRES_PASSWORD={POSTGRES_PASSWORD}',
                    '-e', 'POSTGRES_DB=glitchtip',
                    POSTGRES_IMAGE,
                ],
                timeout=60,
            )
            if result.returncode != 0:
                detail = tail_text(result.stderr or result.stdout, 3)
                raise RuntimeError(f'启动 PostgreSQL 临时容器失败: {detail}')
            wait_for_postgres(name)
            log('[GlitchTip] 临时容器已就绪，开始导入...')
            import_result = run_with_input(
                [
                    'docker', 'exec', '-i', name,
                    'psql', '-v', 'ON_ERROR_STOP=1', '-U', 'glitchtip', '-d', 'glitchtip',
                ],
                sql_path,
                timeout=IMPORT_TIMEOUT,
            )
            if import_result.returncode != 0:
                detail = tail_text(
                    decode_output(import_result.stderr) or decode_output(import_result.stdout),
                    5,
                )
                raise RuntimeError(f'导入 GlitchTip 备份失败: {detail}')

            actual_tables = query_pg_scalar(
                name,
                "SELECT COUNT(*) FROM information_schema.tables WHERE table_schema='public' AND table_type='BASE TABLE'",
            )
            if actual_tables != expected_tables:
                raise RuntimeError(f'GlitchTip 恢复表数不一致: 期望 {expected_tables}，实际 {actual_tables}')
            if actual_tables <= 0:
                raise RuntimeError('GlitchTip 恢复后表数为 0')

            migrations_exists = query_pg_scalar(
                name,
                "SELECT COUNT(*) FROM information_schema.tables WHERE table_schema='public' AND table_name='django_migrations'",
            )
            if migrations_exists <= 0:
                raise RuntimeError('GlitchTip 缺少 django_migrations 表')
            migrations_rows = query_pg_scalar(name, 'SELECT COUNT(*) FROM public.django_migrations')
            if migrations_rows <= 0:
                raise RuntimeError('GlitchTip django_migrations 表行数为 0')

            log(f'[GlitchTip] 恢复校验通过: 表数={actual_tables}, django_migrations={migrations_rows}')
            return {
                'file': display_path(path),
                'size_kb': round(size / 1024, 1),
                'expected_tables': expected_tables,
                'actual_tables': actual_tables,
                'django_migrations_rows': migrations_rows,
            }
    finally:
        cleanup_container(name)


def find_redis_backup_files():
    override = os.environ.get('RESTORE_DRILL_REDIS_DIR', '').strip()
    if override:
        directory = Path(override).expanduser()
        if not directory.is_absolute():
            directory = PROJECT_DIR / directory
    else:
        directory = PROJECT_DIR / 'data' / 'redis_backup'
    if not directory.is_dir():
        raise RuntimeError(f'Redis 备份目录不存在: {display_path(directory)}')
    rdb_files = [path for path in directory.glob('dump_*.rdb') if path.is_file()]
    aof_files = [path for path in directory.glob('aof_*.tar.gz') if path.is_file()]
    if not rdb_files:
        raise RuntimeError(f'未找到 Redis RDB 备份: {display_path(directory)}/dump_*.rdb')
    if not aof_files:
        raise RuntimeError(f'未找到 Redis AOF 备份: {display_path(directory)}/aof_*.tar.gz')
    rdb_file = max(rdb_files, key=lambda path: (path.stat().st_mtime, path.name))
    aof_file = max(aof_files, key=lambda path: (path.stat().st_mtime, path.name))
    return rdb_file, aof_file


def validate_redis_files(rdb_path, aof_path):
    if rdb_path.stat().st_size <= 0:
        raise RuntimeError(f'Redis RDB 文件为空: {display_path(rdb_path)}')
    with open(rdb_path, 'rb') as handle:
        magic = handle.read(5)
    if magic != b'REDIS':
        raise RuntimeError(f'Redis RDB 文件头非法（非 REDIS）: {display_path(rdb_path)}')

    try:
        with tarfile.open(aof_path, 'r:gz') as archive:
            members = archive.getmembers()
            for member in members:
                if member.isfile():
                    extracted = archive.extractfile(member)
                    if extracted is not None:
                        while extracted.read(1024 * 1024):
                            pass
    except (tarfile.TarError, OSError, EOFError) as exc:
        raise RuntimeError(f'Redis AOF 压缩包损坏: {exc}') from exc

    normalized = [member.name.replace('\\', '/').lstrip('./') for member in members]
    if not any(name.endswith('appendonlydir/appendonly.aof.manifest') for name in normalized):
        raise RuntimeError('Redis AOF 压缩包缺少 appendonlydir/appendonly.aof.manifest')
    return len(members)


def wait_for_redis(name, timeout=REDIS_READY_TIMEOUT):
    deadline = time.monotonic() + timeout
    last_error = ''
    while time.monotonic() < deadline:
        if not container_running(name):
            last_error = '临时容器已退出（RDB 可能损坏）'
            break
        result = run_text(['docker', 'exec', name, 'redis-cli', 'DBSIZE'], timeout=10)
        output = result.stdout.strip()
        if result.returncode == 0 and output.isdigit():
            return int(output)
        last_error = tail_text(f'{result.stdout}\n{result.stderr}', 2)
        time.sleep(1)
    raise RuntimeError(f'Redis RDB 加载校验失败: {last_error or "超时"}')


def drill_redis():
    rdb_path, aof_path = find_redis_backup_files()
    aof_members = validate_redis_files(rdb_path, aof_path)
    require_image(REDIS_IMAGE)
    name = container_name('redis')
    log(f'[Redis] 使用 RDB: {display_path(rdb_path)}，AOF: {display_path(aof_path)}（成员数 {aof_members}）')
    try:
        create_result = run_text(
            [
                'docker', 'create', '--name', name,
                REDIS_IMAGE,
                'redis-server', '--dir', '/data', '--dbfilename', 'dump.rdb',
                '--appendonly', 'no', '--save', '',
            ],
            timeout=60,
        )
        if create_result.returncode != 0:
            detail = tail_text(create_result.stderr or create_result.stdout, 3)
            raise RuntimeError(f'创建 Redis 临时容器失败: {detail}')
        copy_result = run_text(['docker', 'cp', str(rdb_path), f'{name}:/data/dump.rdb'], timeout=60)
        if copy_result.returncode != 0:
            detail = tail_text(copy_result.stderr or copy_result.stdout, 3)
            raise RuntimeError(f'复制 RDB 到 Redis 临时容器失败: {detail}')
        start_result = run_text(['docker', 'start', name], timeout=60)
        if start_result.returncode != 0:
            detail = tail_text(start_result.stderr or start_result.stdout, 3)
            raise RuntimeError(f'启动 Redis 临时容器失败: {detail}')
        rdb_keys = wait_for_redis(name)
        log(f'[Redis] RDB 加载校验通过: keys={rdb_keys}')
        return {
            'rdb_file': display_path(rdb_path),
            'rdb_keys': rdb_keys,
            'aof_file': display_path(aof_path),
            'aof_members': aof_members,
        }
    finally:
        cleanup_container(name)


def execute_checks():
    checks = {}
    errors = []
    try:
        docker_available()
    except Exception as exc:
        error_text = str(exc)
        log(f'[Docker] 预检失败: {error_text}', 'ERROR')
        for key in ('mysql', 'glitchtip', 'redis'):
            checks[key] = {'ok': False, 'error': error_text}
        errors.append(error_text)
        return checks, errors

    targets = (
        ('mysql', drill_mysql),
        ('glitchtip', drill_glitchtip),
        ('redis', drill_redis),
    )
    for key, func in targets:
        try:
            result = func()
            result['ok'] = True
            checks[key] = result
        except Exception as exc:
            error_text = f'{type(exc).__name__}: {exc}'
            checks[key] = {'ok': False, 'error': error_text}
            errors.append(f'{key}: {error_text}')
            log(f'[{key}] 校验失败: {error_text}', 'ERROR')
    return checks, errors


def send_failure_alert(errors):
    send_alert_script = PROJECT_DIR / 'scripts' / 'monitoring' / 'send_alert.py'
    if not send_alert_script.is_file():
        log('[告警] 未找到 send_alert.py，跳过失败告警', 'WARN')
        return
    items = ''.join(f'<li>{html.escape(error)}</li>' for error in errors)
    body = (
        '<h3>备份恢复演练失败</h3>'
        f'<ul>{items}</ul>'
        f'<p>日志: {html.escape(str(LOG_FILE))}</p>'
        f'<p>状态: {html.escape(str(STATE_FILE))}</p>'
    )
    try:
        result = subprocess.run(
            [sys.executable, str(send_alert_script), '--subject', '备份恢复演练失败', '--body', body],
            capture_output=True,
            text=True,
            encoding='utf-8',
            errors='replace',
            timeout=40,
        )
    except Exception as exc:
        log(f'[告警] 发送异常: {exc}', 'WARN')
        return
    if result.returncode != 0:
        detail = tail_text(f'{result.stdout}\n{result.stderr}', 3)
        log(f'[告警] 发送失败: {detail}', 'WARN')
    else:
        log('[告警] 失败告警邮件已触发发送')


def parse_interval_days():
    raw = os.environ.get('RESTORE_DRILL_INTERVAL_DAYS', '7').strip()
    try:
        days = int(raw)
        if days < 1:
            raise ValueError
        return days
    except ValueError:
        log(f'RESTORE_DRILL_INTERVAL_DAYS 非法（{raw}），使用默认值 7', 'WARN')
        return 7


def main(argv=None):
    parser = argparse.ArgumentParser(description='ICube 备份恢复演练')
    parser.add_argument('--if-due', action='store_true', help='仅当距上次成功 >= 间隔天数时执行（cron 模式）')
    parser.add_argument('--force', action='store_true', help='忽略间隔立即执行（默认）')
    args = parser.parse_args(argv)
    if args.if_due and args.force:
        parser.error('--if-due 与 --force 不能同时使用')

    interval_days = parse_interval_days()
    LOG_DIR.mkdir(parents=True, exist_ok=True)
    state = load_state()

    if args.if_due:
        due, reason = check_due(state, interval_days)
        log(f'[到期检查] {reason}')
        if not due:
            return 0

    lock = DrillLock()
    if not lock.acquire():
        log('[并发锁] 已有恢复演练实例在运行，跳过', 'WARN')
        return 0

    try:
        started = time.monotonic()
        attempt_time = now_local()
        log('=' * 60)
        log(f'开始备份恢复演练（间隔 {interval_days} 天）')
        checks, errors = execute_checks()
        duration = round(time.monotonic() - started, 1)

        if errors:
            new_state = {
                'last_success_at': (state or {}).get('last_success_at'),
                'last_attempt_at': attempt_time.isoformat(timespec='seconds'),
                'last_result': 'failed',
                'duration_seconds': duration,
                'hostname': socket.gethostname(),
                'error': '; '.join(errors)[:2000],
                'checks': checks,
            }
            save_state(new_state)
            log(f'恢复演练失败（耗时 {duration}s）: {" | ".join(errors)}', 'ERROR')
            send_failure_alert(errors)
            return 1

        new_state = {
            'last_success_at': attempt_time.isoformat(timespec='seconds'),
            'last_attempt_at': attempt_time.isoformat(timespec='seconds'),
            'last_result': 'success',
            'duration_seconds': duration,
            'hostname': socket.gethostname(),
            'checks': checks,
        }
        save_state(new_state)
        log(f'恢复演练成功（耗时 {duration}s）')
        return 0
    finally:
        lock.release()


if __name__ == '__main__':
    sys.exit(main())
