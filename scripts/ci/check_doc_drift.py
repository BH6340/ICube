#!/usr/bin/env python3
"""文档漂移检查：代码/配置变更但基线之后没有更新的文档提交时给出警告。

基线文件：docs/.last_doc_commit（内容为 commit SHA）。
判定方式：扫描基线之后（baseline..HEAD）的提交，比较最新代码提交与最新文档提交的先后。
默认警告模式恒返回 0，--strict 模式在漂移或基线无效时返回 1。
"""

import argparse
import os
import subprocess
import sys
from datetime import datetime
from pathlib import Path

BASELINE_REL_PATH = 'docs/.last_doc_commit'

INCLUDE_EXACT = {'docker-compose.yml'}
INCLUDE_PREFIXES = (
    'cube_api/cube_api/',
    'cube_fastapi/',
    'fastapi/',
    'cube_front/src/',
    'cube_app/src/',
    'scripts/',
    'nginx/',
    'cloudflared/',
    '.github/workflows/',
)
EXCLUDED_PREFIXES = ('docs/', 'data/', 'backups/', 'logs/')
EXCLUDED_SEGMENTS = {'migrations', 'tests', '__pycache__', 'media'}
EXCLUDED_FILENAMES = {'package-lock.json', '.DS_Store'}
EXCLUDED_SUFFIXES = ('.md', '.lock')


def normalize_path(path):
    return path.strip().replace('\\', '/')


def is_doc_path(path):
    path = normalize_path(path)
    return path.startswith('docs/') and path != BASELINE_REL_PATH


def is_code_path(path):
    path = normalize_path(path)
    if not path or path.startswith(EXCLUDED_PREFIXES):
        return False
    if path == '.github/dependabot.yml':
        return False
    parts = path.split('/')
    if any(part in EXCLUDED_SEGMENTS for part in parts):
        return False
    filename = parts[-1]
    if filename in EXCLUDED_FILENAMES:
        return False
    if filename.endswith(EXCLUDED_SUFFIXES):
        return False
    if filename.startswith('requirements') and filename.endswith('.txt'):
        return False
    if path in INCLUDE_EXACT:
        return True
    return any(path.startswith(prefix) for prefix in INCLUDE_PREFIXES)


def run_git(args, repo_dir, check=True):
    result = subprocess.run(
        ['git', *args],
        cwd=repo_dir,
        capture_output=True,
        text=True,
        encoding='utf-8',
        errors='replace',
    )
    if check and result.returncode != 0:
        raise RuntimeError(result.stderr.strip() or f'git {" ".join(args)} 执行失败')
    return result


def find_repo_root():
    result = subprocess.run(
        ['git', 'rev-parse', '--show-toplevel'],
        capture_output=True,
        text=True,
        encoding='utf-8',
        errors='replace',
    )
    if result.returncode != 0:
        raise RuntimeError('当前目录不是 Git 仓库')
    return result.stdout.strip()


def read_baseline(repo_dir, override):
    if override:
        return normalize_ref(override), '参数 --base'
    baseline_file = Path(repo_dir) / BASELINE_REL_PATH
    if not baseline_file.is_file():
        return None, f'基线文件不存在: {BASELINE_REL_PATH}'
    content = baseline_file.read_text(encoding='utf-8').strip()
    if not content:
        return None, f'基线文件为空: {BASELINE_REL_PATH}'
    return normalize_ref(content.splitlines()[0]), BASELINE_REL_PATH


def normalize_ref(value):
    return value.strip().replace('\\', '/')


def validate_baseline(repo_dir, baseline):
    exists = run_git(['cat-file', '-e', f'{baseline}^{{commit}}'], repo_dir, check=False)
    if exists.returncode != 0:
        return False, f'基线 commit 不存在: {baseline}'
    ancestor = run_git(['merge-base', '--is-ancestor', baseline, 'HEAD'], repo_dir, check=False)
    if ancestor.returncode != 0:
        return False, f'基线 {baseline[:7]} 不是当前 HEAD 的祖先，请更新 {BASELINE_REL_PATH}'
    return True, ''


def load_commits(repo_dir, baseline):
    result = run_git(
        ['log', '--format=%x1e%H%x1f%ct%x1f%s', '--name-only', f'{baseline}..HEAD'],
        repo_dir,
    )
    commits = []
    for record in result.stdout.split('\x1e')[1:]:
        lines = record.splitlines()
        if not lines:
            continue
        header = lines[0].split('\x1f')
        if len(header) < 3:
            continue
        sha = header[0].strip()
        timestamp = int(header[1]) if header[1].strip().isdigit() else 0
        subject = header[2].strip()
        files = [normalize_path(line) for line in lines[1:] if line.strip()]
        commits.append({'sha': sha, 'timestamp': timestamp, 'subject': subject, 'files': files})
    return commits


def analyze_commits(commits):
    latest_code = None
    latest_docs = None
    for index, commit in enumerate(commits):
        code_files = [path for path in commit['files'] if is_code_path(path)]
        doc_files = [path for path in commit['files'] if is_doc_path(path)]
        if latest_code is None and code_files:
            latest_code = {'commit': commit, 'index': index, 'files': code_files}
        if latest_docs is None and doc_files:
            latest_docs = {'commit': commit, 'index': index, 'files': doc_files}
        if latest_code is not None and latest_docs is not None:
            break
    drift = latest_code is not None and (
        latest_docs is None or latest_code['index'] < latest_docs['index']
    )
    return drift, latest_code, latest_docs


def format_ref(commit):
    time_text = datetime.fromtimestamp(commit['timestamp']).strftime('%Y-%m-%d %H:%M')
    return f"{commit['sha'][:7]} {commit['subject']} ({time_text})"


def append_summary(summary_file, lines):
    if not summary_file:
        return
    try:
        with open(summary_file, 'a', encoding='utf-8') as handle:
            handle.write('\n'.join(lines) + '\n')
    except OSError as exc:
        print(f'[文档漂移检查] 写入 Step Summary 失败: {exc}')


def build_summary(baseline, code_info, docs_info, drift, message):
    code_text = format_ref(code_info['commit']) if code_info else '无'
    docs_text = format_ref(docs_info['commit']) if docs_info else '无'
    conclusion = '检测到文档漂移（仅警告）' if drift else message
    lines = [
        '### 文档漂移检查',
        '',
        '| 项 | 结果 |',
        '| --- | --- |',
        f'| 基线 | `{baseline[:7] if baseline else "-"}` |',
        f'| 最新代码变更 | {code_text} |',
        f'| 最新文档变更 | {docs_text} |',
        f'| 结论 | {conclusion} |',
    ]
    if drift and code_info:
        lines.extend(['', '代码变更文件（最多显示 30 个）：', ''])
        for path in code_info['files'][:30]:
            lines.append(f'- `{path}`')
    lines.append('')
    return lines


def check(args):
    repo_dir = find_repo_root()
    baseline, baseline_source = read_baseline(repo_dir, args.base)
    print(f'[文档漂移检查] 基线来源: {baseline_source}')
    if not baseline:
        message = '基线缺失或为空，跳过文档漂移判断'
        print(f'[文档漂移检查] 警告: {message}')
        print(f'::warning title=文档漂移检查::{message}')
        append_summary(
            args.summary_file,
            build_summary('', None, None, False, message),
        )
        return 1 if args.strict else 0

    print(f'[文档漂移检查] 基线: {baseline[:7]}')
    valid, reason = validate_baseline(repo_dir, baseline)
    if not valid:
        print(f'[文档漂移检查] 警告: {reason}')
        print(f'::warning title=文档漂移检查::{reason}')
        append_summary(
            args.summary_file,
            build_summary(baseline, None, None, False, reason),
        )
        return 1 if args.strict else 0

    commits = load_commits(repo_dir, baseline)
    drift, code_info, docs_info = analyze_commits(commits)

    if code_info is None:
        message = '基线之后无代码/配置变更，跳过文档同步检查'
        print(f'[文档漂移检查] {message}')
        append_summary(
            args.summary_file,
            build_summary(baseline, None, docs_info, False, message),
        )
        return 0

    print(f"[文档漂移检查] 最新代码变更: {format_ref(code_info['commit'])}")
    if docs_info is not None:
        print(f"[文档漂移检查] 最新文档变更: {format_ref(docs_info['commit'])}")
    else:
        print('[文档漂移检查] 最新文档变更: 无')

    if not drift:
        message = '通过 —— 文档更新不早于最新代码变更'
        print(f'[文档漂移检查] 结论: {message}')
        append_summary(
            args.summary_file,
            build_summary(baseline, code_info, docs_info, False, message),
        )
        return 0

    print(f"[文档漂移检查] 代码变更文件（{len(code_info['files'])} 个）:")
    for path in code_info['files'][:30]:
        print(f'  - {path}')
    if len(code_info['files']) > 30:
        print(f"  ... 其余 {len(code_info['files']) - 30} 个已省略")
    message = '检测到代码/配置变更，但基线之后没有更新的文档提交'
    print(f'[文档漂移检查] 结论: {message}')
    print('  → 请同步更新 docs/ 下对应文档，并把 docs/.last_doc_commit 更新为本次同步后的 HEAD commit')
    print(f'::warning title=文档漂移检查::{message}')
    append_summary(
        args.summary_file,
        build_summary(baseline, code_info, docs_info, True, message),
    )
    return 1 if args.strict else 0


def parse_args(argv):
    parser = argparse.ArgumentParser(description='检查代码/配置变更后是否同步更新了文档')
    parser.add_argument('--strict', action='store_true', help='发现漂移或基线无效时返回非 0')
    parser.add_argument('--base', default='', help='临时指定基线 commit（不读取基线文件）')
    parser.add_argument(
        '--summary-file',
        default=os.environ.get('GITHUB_STEP_SUMMARY', ''),
        help='追加 Markdown 摘要的文件路径（默认取 GITHUB_STEP_SUMMARY）',
    )
    return parser.parse_args(argv)


def main(argv=None):
    args = parse_args(argv)
    try:
        return check(args)
    except Exception as exc:
        print(f'[文档漂移检查] 执行失败: {type(exc).__name__}: {exc}')
        return 1 if args.strict else 0


if __name__ == '__main__':
    sys.exit(main())
