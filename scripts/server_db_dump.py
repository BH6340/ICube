#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
ICube 服务端数据库转储脚本

通过 Docker 中的 mysqldump 导出数据库结构和数据到 init_data.sql，
首行加上 USE 语句，并推送到 Git 远程仓库。

用法：
  python scripts/server_db_dump.py              # 导出 + 推送
  python scripts/server_db_dump.py --dry-run    # 预览不执行
  python scripts/server_db_dump.py --no-push    # 只导出不推送
  python scripts/server_db_dump.py --no-media   # 不提交媒体文件

环境变量（可通过 .env 或 .env.backup 加载，.env.backup 优先级更高）：
  DB_NAME             数据库名（默认 icube_db）
  DB_USER             数据库用户名（默认 root）
  DB_ROOT_PASSWORD    数据库密码（默认 icube_root123）
  DB_CONTAINER        Docker MySQL 容器名（默认 db）
  OUTPUT_FILE         输出文件路径（默认 data/init_data.sql）
  REPO_PATH           项目根目录（默认自动检测为脚本上级目录）
  MEDIA_DIR           媒体目录（默认 cube_api/media）
  BACKUP_BRANCH       备份提交的目标分支（默认 dev）
  BACKUP_KEEP_COUNT   本地 SQL 备份保留份数（默认 7，0 表示不按份数限制）
  BACKUP_KEEP_DAYS    本地 SQL 备份保留天数（默认 0 表示不按天数限制，与份数取更严格的）
  GIT_REMOTE          Git 远端名称（默认 origin）
  GIT_AUTHOR_NAME     Git 提交作者名（默认 ICube Server）
  GIT_AUTHOR_EMAIL    Git 提交作者邮箱（默认 icube@localhost）
  PUSH_MAX_RETRIES    push 失败最大重试次数（默认 5）
  PUSH_RETRY_DELAY    push 重试间隔秒数（默认 30）
  PUSH_BACKOFF_MULT   推送重试退避倍数（默认 2，指数退避）
"""

import os
import sys
import subprocess
import datetime
import shutil
import time

try:
    from loguru import logger
    _LOGURU = True
except ImportError:
    import logging
    _LOGURU = False
    logger = logging.getLogger("server_dump")
    if not logger.handlers:
        h = logging.StreamHandler()
        h.setFormatter(logging.Formatter("%(asctime)s | %(levelname)s | %(message)s"))
        logger.addHandler(h)
    logger.setLevel(logging.INFO)

# 脚本位于 scripts/ 子目录，向上取一层得到项目根目录
_SCRIPT_DIR = os.path.dirname(os.path.abspath(__file__))
_PROJECT_ROOT = os.path.dirname(_SCRIPT_DIR)

# ==================== 配置 ====================
DB_NAME          = os.environ.get("DB_NAME", "icube_db")
DB_USER          = os.environ.get("DB_USER", "root")
DB_ROOT_PASSWORD = os.environ.get("DB_ROOT_PASSWORD", "icube_root123")
DB_CONTAINER     = os.environ.get("DB_CONTAINER", "db")
OUTPUT_FILE      = os.environ.get("OUTPUT_FILE", "data/init_data.sql")
REPO_PATH        = os.path.abspath(os.environ.get("REPO_PATH", _PROJECT_ROOT))
MEDIA_DIR        = os.environ.get("MEDIA_DIR", "cube_api/media")
BACKUP_BRANCH    = os.environ.get("BACKUP_BRANCH", "dev")
GIT_REMOTE       = os.environ.get("GIT_REMOTE", "origin")
GIT_AUTHOR_NAME  = os.environ.get("GIT_AUTHOR_NAME", "ICube Server")
GIT_AUTHOR_EMAIL = os.environ.get("GIT_AUTHOR_EMAIL", "icube@localhost")

DRY_RUN  = "--dry-run" in sys.argv
NO_PUSH  = "--no-push" in sys.argv
NO_MEDIA = "--no-media" in sys.argv

PUSH_MAX_RETRIES  = int(os.environ.get("PUSH_MAX_RETRIES", "5"))
PUSH_RETRY_DELAY  = int(os.environ.get("PUSH_RETRY_DELAY", "30"))
PUSH_BACKOFF_MULT = float(os.environ.get("PUSH_BACKOFF_MULT", "2"))

BACKUP_KEEP_COUNT = int(os.environ.get("BACKUP_KEEP_COUNT", "7"))  # 保留最近几份 SQL 备份（0=不限制）
BACKUP_KEEP_DAYS  = int(os.environ.get("BACKUP_KEEP_DAYS", "0"))   # 保留最近几天的 SQL 备份（0=不限制）

LOG_DIR  = os.path.join(REPO_PATH, "logs")
LOG_FILE = os.path.join(LOG_DIR, f"server_dump_{datetime.datetime.now().strftime('%Y%m%d')}.log")
LOCK_FILE = os.path.join(LOG_DIR, "server_dump.lock")
# =============================================


def _setup_logger():
    os.makedirs(LOG_DIR, exist_ok=True)
    if _LOGURU:
        try:
            logger.add(LOG_FILE, rotation="00:00", retention="30 days",
                       level="INFO", encoding="utf-8", enqueue=True)
        except Exception:
            pass
    else:
        try:
            fh = logging.FileHandler(LOG_FILE, encoding="utf-8")
            fh.setFormatter(logging.Formatter("%(asctime)s | %(levelname)s | %(message)s"))
            logger.addHandler(fh)
        except Exception:
            pass


def _acquire_lock():
    """获取文件锁，防止脚本重复执行。
    成功返回锁文件句柄（持有引用避免被 GC 释放），失败返回 None。
    """
    os.makedirs(LOG_DIR, exist_ok=True)

    # 检查是否已有锁文件且进程存活
    if os.path.exists(LOCK_FILE):
        try:
            with open(LOCK_FILE, "r") as f:
                old_pid = f.read().strip()
            if old_pid and old_pid.isdigit():
                old_pid = int(old_pid)
                # 检查进程是否还在运行
                try:
                    os.kill(old_pid, 0)
                    logger.warning(f"检测到已有实例在运行 (PID={old_pid})，本次跳过")
                    return None
                except OSError:
                    # 进程不存在，锁过期，清理
                    logger.info(f"清理过期锁文件 (旧 PID={old_pid})")
                    os.remove(LOCK_FILE)
        except (IOError, ValueError):
            # 锁文件损坏，清理
            try:
                os.remove(LOCK_FILE)
            except OSError:
                pass

    # 创建新锁
    try:
        fd = open(LOCK_FILE, "w")
        fd.write(str(os.getpid()))
        fd.flush()
        return fd
    except IOError as e:
        logger.error(f"创建锁文件失败: {e}")
        return None


def _release_lock(lock_fd):
    """释放文件锁"""
    if lock_fd is None:
        return
    try:
        lock_fd.close()
        os.remove(LOCK_FILE)
    except OSError:
        pass


def _git_env():
    env = os.environ.copy()
    env.setdefault("GIT_TERMINAL_PROMPT", "0")
    env.setdefault("GIT_AUTHOR_NAME", GIT_AUTHOR_NAME)
    env.setdefault("GIT_AUTHOR_EMAIL", GIT_AUTHOR_EMAIL)
    env.setdefault("GIT_COMMITTER_NAME", GIT_AUTHOR_NAME)
    env.setdefault("GIT_COMMITTER_EMAIL", GIT_AUTHOR_EMAIL)
    return env


def _run(cmd, text=True, **kw):
    return subprocess.run(cmd, cwd=REPO_PATH, env=_git_env(),
                          capture_output=True, text=text, **kw)


def backup_original_file():
    out_path = os.path.join(REPO_PATH, OUTPUT_FILE)
    if not os.path.exists(out_path):
        # 确保输出目录存在
        os.makedirs(os.path.dirname(out_path), exist_ok=True)
        return

    # 确保输出目录存在
    os.makedirs(os.path.dirname(out_path), exist_ok=True)

    # 带时间戳的备份文件名
    ts = datetime.datetime.now().strftime("%Y%m%d_%H%M%S")
    bak = os.path.join(REPO_PATH, f"{OUTPUT_FILE}.backup_{ts}")
    shutil.copy2(out_path, bak)
    logger.info(f"已备份原文件: {bak}")

    # 清理旧备份
    import glob
    pattern = os.path.join(REPO_PATH, f"{OUTPUT_FILE}.backup_*")
    backups = sorted(glob.glob(pattern), reverse=True)

    # 先按份数清理
    if BACKUP_KEEP_COUNT > 0 and len(backups) > BACKUP_KEEP_COUNT:
        for old in backups[BACKUP_KEEP_COUNT:]:
            try:
                os.remove(old)
                logger.info(f"清理旧备份（份数超限）: {os.path.basename(old)}")
            except OSError as e:
                logger.warning(f"清理旧备份失败 {old}: {e}")
        # 重新获取列表
        backups = sorted(glob.glob(pattern), reverse=True)

    # 再按天数清理
    if BACKUP_KEEP_DAYS > 0:
        cutoff = datetime.datetime.now() - datetime.timedelta(days=BACKUP_KEEP_DAYS)
        # 从文件名中解析时间戳：init_data.sql.backup_YYYYMMDD_HHMMSS
        for bak_file in backups:
            basename = os.path.basename(bak_file)
            # 提取时间戳部分
            ts_match = basename.split(".backup_")[-1]
            try:
                bak_time = datetime.datetime.strptime(ts_match, "%Y%m%d_%H%M%S")
                if bak_time < cutoff:
                    os.remove(bak_file)
                    logger.info(f"清理旧备份（天数超限）: {basename}")
            except ValueError:
                # 文件名格式不匹配，跳过
                continue


def export_database():
    logger.info(f"正在导出数据库 {DB_NAME}（通过 Docker mysqldump）...")

    cmd = [
        "docker", "compose", "exec", "-T",
        "-e", f"MYSQL_PWD={DB_ROOT_PASSWORD}",
        DB_CONTAINER,
        "mysqldump",
        f"-u{DB_USER}",
        "--opt",
        "--hex-blob",
        "--routines",
        "--triggers",
        "--set-charset",
        "--default-character-set=utf8mb4",
        DB_NAME,
    ]

    result = _run(cmd, text=False)

    if result.returncode != 0:
        stderr = result.stderr.decode("utf-8", errors="replace")
        logger.error(f"mysqldump 失败: {stderr}")
        return False

    sql_content = result.stdout.decode("utf-8", errors="replace")

    # 校验导出内容非空且包含有效 SQL
    stripped = sql_content.strip()
    if not stripped:
        logger.error("mysqldump 输出为空，拒绝写入文件")
        return False
    if "CREATE TABLE" not in stripped and "INSERT INTO" not in stripped:
        logger.error("mysqldump 输出未检测到表结构或数据，疑似导出失败")
        logger.error(f"输出前 500 字符: {stripped[:500]}")
        return False

    # 首行加上 USE 语句
    header = f"USE `{DB_NAME}`;\n"
    full_content = header + sql_content

    out_path = os.path.join(REPO_PATH, OUTPUT_FILE)

    # 确保输出目录存在
    os.makedirs(os.path.dirname(out_path), exist_ok=True)

    if DRY_RUN:
        logger.info(f"[DRY-RUN] 跳过写入 {OUTPUT_FILE}（{len(full_content)} 字符）")
    else:
        with open(out_path, "w", encoding="utf-8") as f:
            f.write(full_content)
        size_kb = os.path.getsize(out_path) / 1024
        logger.info(f"导出成功: {OUTPUT_FILE}（{size_kb:.2f} KB）")

    return True


def _save_orig_ref():
    """记录当前 HEAD 引用，返回 (ref_type, ref_value)
    ref_type: 'branch' 或 'detached'
    """
    # 先尝试获取分支名
    r = _run(["git", "rev-parse", "--abbrev-ref", "HEAD"])
    name = r.stdout.strip()
    if name and name != "HEAD":
        return ("branch", name)
    # detached HEAD，记录 commit hash
    r = _run(["git", "rev-parse", "HEAD"])
    return ("detached", r.stdout.strip())


def _restore_ref(ref_type, ref_value):
    """切回原始引用"""
    if ref_type == "branch":
        r = _run(["git", "checkout", ref_value])
        if r.returncode != 0:
            logger.error(f"切回原分支 {ref_value} 失败: {r.stderr.strip()}")
            return False
    else:
        r = _run(["git", "checkout", ref_value])
        if r.returncode != 0:
            logger.error(f"切回原 commit {ref_value} 失败: {r.stderr.strip()}")
            return False
    return True


def _ensure_backup_branch():
    """确保备份分支存在且与远端同步。
    切换到 BACKUP_BRANCH，失败则从远端创建，远端也没有则新建。
    返回 True 表示切换成功。
    """
    # 尝试直接切换到本地备份分支
    r = _run(["git", "checkout", BACKUP_BRANCH])
    if r.returncode == 0:
        logger.info(f"已切换到本地分支: {BACKUP_BRANCH}")
        # 尝试从远端同步（远端可能不存在，不存在也没关系）
        _git_pull_rebase(silent_on_no_remote=True)
        return True

    # 本地分支不存在，尝试从远端创建
    logger.info(f"本地分支 {BACKUP_BRANCH} 不存在，尝试从远端创建...")
    r = _run(["git", "fetch", GIT_REMOTE, BACKUP_BRANCH])
    if r.returncode == 0:
        r2 = _run(["git", "checkout", "-b", BACKUP_BRANCH, f"{GIT_REMOTE}/{BACKUP_BRANCH}"])
        if r2.returncode == 0:
            logger.info(f"已从远端创建分支: {BACKUP_BRANCH}")
            return True
        logger.warning(f"从远端创建分支失败: {r2.stderr.strip()}")

    # 远端也没有，新建本地分支
    logger.info(f"远端也无 {BACKUP_BRANCH}，新建本地分支...")
    r = _run(["git", "checkout", "-b", BACKUP_BRANCH])
    if r.returncode == 0:
        logger.info(f"已新建分支: {BACKUP_BRANCH}")
        return True

    logger.error(f"无法创建或切换到分支 {BACKUP_BRANCH}: {r.stderr.strip()}")
    return False


def git_push():
    logger.info("正在提交并推送到远程仓库...")

    targets = [OUTPUT_FILE]
    if not NO_MEDIA:
        targets.append(MEDIA_DIR)

    # 记录当前引用（分支或 commit hash），提交后切回
    orig_ref_type, orig_ref = _save_orig_ref()
    on_backup_branch = (orig_ref_type == "branch" and orig_ref == BACKUP_BRANCH)

    # 切换到备份分支（main 受保护不能直接 push）
    if not on_backup_branch:
        logger.info(f"切换到备份分支: {BACKUP_BRANCH}")
        # 保存导出的文件内容到内存，切分支后写回
        out_path = os.path.join(REPO_PATH, OUTPUT_FILE)
        saved_content = None
        if os.path.isfile(out_path):
            with open(out_path, "r", encoding="utf-8") as f:
                saved_content = f.read()

        # stash 所有本地改动（含未跟踪文件），避免 checkout 时因文件差异被拒绝
        # 比逐个 checkout -- 更稳妥，防止 app_version.json 等运行时文件产生的修改
        stash_name = f"backup-stash-{datetime.datetime.now().strftime('%Y%m%d_%H%M%S')}"
        r = _run(["git", "stash", "push", "-u", "-m", stash_name])
        stash_applied = False
        if r.returncode == 0:
            logger.info("本地改动已 stash")
        else:
            # stash 失败（通常是无改动），不阻塞
            logger.warning(f"git stash 跳过: {r.stderr.strip() or r.stdout.strip()}")

        if not _ensure_backup_branch():
            # 切分支失败，尝试恢复 stash
            _run(["git", "stash", "pop"])
            logger.error("切换备份分支失败，终止推送")
            return False

        # 恢复导出的内容（untracked 的媒体文件不受 checkout 影响）
        if saved_content is not None:
            with open(out_path, "w", encoding="utf-8") as f:
                f.write(saved_content)

    if not DRY_RUN:
        for t in targets:
            r = _run(["git", "add", t])
            if r.returncode != 0:
                logger.warning(f"git add {t}: {r.stderr.strip()}")

    # 检查是否有变更
    r = _run(["git", "status", "--porcelain"] + targets)
    if not r.stdout.strip():
        logger.info("无变更，跳过提交")
        if not on_backup_branch:
            _restore_ref(orig_ref_type, orig_ref)
        return True

    timestamp = datetime.datetime.now().strftime("%Y-%m-%d %H:%M:%S")
    commit_msg = f"server backup: {timestamp}"
    logger.info(f"提交: {commit_msg}")

    if DRY_RUN:
        logger.info("[DRY-RUN] 跳过 commit / push")
        if not on_backup_branch:
            _restore_ref(orig_ref_type, orig_ref)
        return True

    # --no-verify：跳过 pre-commit 钩子，避免 WSL 环境缺少 pre-commit 或钩子换行符异常导致备份提交失败
    cr = _run(["git", "commit", "-m", commit_msg, "--no-verify"])
    if cr.returncode != 0:
        logger.error(f"git commit 失败: {cr.stderr.strip() or cr.stdout.strip()}")
        if not on_backup_branch:
            _restore_ref(orig_ref_type, orig_ref)
        return False

    commit_hash = _run(["git", "rev-parse", "--short", "HEAD"]).stdout.strip()
    logger.info(f"commit: {commit_hash}")

    if NO_PUSH:
        logger.info("--no-push，跳过推送")
        if not on_backup_branch:
            _restore_ref(orig_ref_type, orig_ref)
        return True

    # push 前先 pull --rebase，避免远端有新提交时冲突
    if not _git_pull_rebase():
        logger.warning("git pull --rebase 失败，仍尝试推送")

    # push，显式指定远端和分支，失败自动重试（指数退避）
    pr = None
    delay = PUSH_RETRY_DELAY
    for attempt in range(1, PUSH_MAX_RETRIES + 1):
        pr = _run(["git", "push", GIT_REMOTE, BACKUP_BRANCH])
        if pr.returncode == 0:
            logger.info("成功推送到远程仓库")
            break

        stderr = pr.stderr.strip()
        logger.warning(f"第 {attempt} 次 push 失败: {stderr}")

        # 诊断常见错误原因
        if "Permission denied" in stderr or "permission denied" in stderr:
            logger.error("权限被拒绝：请检查 SSH key 是否配置正确、是否有仓库推送权限")
        elif "could not read Username" in stderr or "Authentication failed" in stderr:
            logger.error("认证失败：请检查 Git 凭据配置")
        elif "repository not found" in stderr:
            logger.error("仓库不存在：请检查 GIT_REMOTE 配置和远端仓库地址")
        elif "non-fast-forward" in stderr or "rejected" in stderr:
            logger.warning("远端有新提交，将在重试前 pull --rebase 同步")

        if attempt < PUSH_MAX_RETRIES:
            logger.info(f"{delay:.0f} 秒后重试（{attempt}/{PUSH_MAX_RETRIES}）...")
            time.sleep(delay)
            # 重试前先同步远端
            _git_pull_rebase()
            # 指数退避
            delay *= PUSH_BACKOFF_MULT
    else:
        logger.error(f"git push 失败，已重试 {PUSH_MAX_RETRIES} 次")

    # 切回原引用
    if not on_backup_branch:
        logger.info(f"切回原引用: {orig_ref}")
        _restore_ref(orig_ref_type, orig_ref)
        # 恢复 stash 的本地改动（如 app_version.json 等运行时文件）
        sr = _run(["git", "stash", "pop"])
        if sr.returncode == 0:
            logger.info("本地改动已从 stash 恢复")
        else:
            logger.warning(f"stash pop 跳过（可能无 stash）: {sr.stderr.strip() or sr.stdout.strip()}")

    return pr is not None and pr.returncode == 0


def _git_pull_rebase(silent_on_no_remote=False):
    """git pull --rebase，显式指定远端和分支，同步远端最新提交。
    silent_on_no_remote: 远端分支不存在时只打 info 不打 warning。
    """
    logger.info(f"执行 git pull --rebase 同步远端 {BACKUP_BRANCH}...")
    r = _run(["git", "pull", "--rebase", GIT_REMOTE, BACKUP_BRANCH])
    if r.returncode == 0:
        logger.info("pull 成功")
        return True

    stderr = r.stderr.strip() or r.stdout.strip()

    # 远端分支不存在（首次推送前）
    if "couldn't find remote ref" in stderr or "fatal: couldn't find remote ref" in stderr:
        if silent_on_no_remote:
            logger.info(f"远端尚无 {BACKUP_BRANCH} 分支，首次推送将创建")
        else:
            logger.warning(f"远端尚无 {BACKUP_BRANCH} 分支")
        return False

    logger.warning(f"pull 失败: {stderr}")

    # 如果 rebase 冲突，中止 rebase 回到原状态
    if "rebase" in stderr.lower():
        _run(["git", "rebase", "--abort"])
        logger.warning("已中止 rebase，保留本地提交")
    return False


def _check_git_env():
    """预检 Git 环境，诊断推送可能失败的原因。"""
    logger.info("预检 Git 环境...")

    # 检查是否为 Git 仓库
    r = _run(["git", "rev-parse", "--is-inside-work-tree"])
    if r.returncode != 0 or r.stdout.strip() != "true":
        logger.error("当前目录不是 Git 仓库")
        return False

    # 检查远端是否配置
    r = _run(["git", "remote", "-v"])
    if r.returncode != 0 or not r.stdout.strip():
        logger.error("未配置 Git 远端，请先 git remote add origin <url>")
        return False
    logger.info(f"Git 远端: {GIT_REMOTE}")

    # 检查当前分支
    r = _run(["git", "rev-parse", "--abbrev-ref", "HEAD"])
    if r.returncode == 0:
        logger.info(f"当前分支: {r.stdout.strip()}")

    # 尝试 fetch 远端，检查连通性
    r = _run(["git", "fetch", GIT_REMOTE, "--dry-run"])
    if r.returncode != 0:
        stderr = r.stderr.strip()
        logger.warning(f"无法连接远端 {GIT_REMOTE}: {stderr}")
        if "Permission denied" in stderr:
            logger.warning("  → SSH 权限问题：请确认服务器 SSH 公钥已添加到 Git 平台")
            logger.warning("  → 可执行: ssh -T git@<git-host> 测试连通性")
        elif "Could not resolve hostname" in stderr:
            logger.warning("  → DNS 解析失败：请检查服务器网络和 Git 远端地址")
        return False

    logger.info("Git 环境预检通过")
    return True


def main():
    _setup_logger()
    logger.info("=" * 60)
    logger.info("ICube 服务端数据库转储脚本（Docker mysqldump）")
    logger.info(f"REPO_PATH={REPO_PATH} | DB={DB_NAME}")
    logger.info(f"DRY_RUN={DRY_RUN} | NO_PUSH={NO_PUSH} | NO_MEDIA={NO_MEDIA}")
    logger.info("=" * 60)

    # 获取并发锁
    lock_fd = _acquire_lock()
    if lock_fd is None:
        logger.error("无法获取锁，退出")
        return 1

    try:
        # 检查 Docker 环境
        r = _run(["docker", "compose", "ps", "-q", DB_CONTAINER])
        if r.returncode != 0 or not r.stdout.strip():
            logger.error(f"未找到 {DB_CONTAINER} 容器，请在项目目录（含 docker-compose.yml）下运行")
            return 1

        # 检查 Git 环境（推送前预检）
        if not NO_PUSH:
            _check_git_env()

        # 1. 备份原文件
        if not DRY_RUN:
            backup_original_file()

        # 2. 导出
        ok = export_database()

        # 3. Git 提交 + 推送
        if ok:
            git_push()
        else:
            logger.warning("导出失败，跳过 Git 推送")

        logger.info("=" * 60)
        logger.info("完成！" if ok else "存在异常，请检查日志")
        logger.info("=" * 60)
        return 0 if ok else 1
    finally:
        _release_lock(lock_fd)


if __name__ == "__main__":
    sys.exit(main())
