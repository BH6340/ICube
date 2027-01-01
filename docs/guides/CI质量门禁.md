# CI 质量门禁

> 状态：已实施并生效（第 2 项自动化优化）。
> 目标：让每次 push 到 `dev` / `main` 的 CI 自动守住「迁移一致、覆盖率不倒退、依赖无已知高危漏洞、依赖持续更新」，减少人工 review 和上线后才发现的问题。

## 1. 为什么需要质量门禁

当前 [cicd.yml](/code/.github/workflows/cicd.yml) 已经能跑 Ruff、pytest + coverage、前端 build 和 Docker 构建验证，但仍有几个缺口：

| 缺口 | 现状 | 风险 |
| --- | --- | --- |
| 迁移检查 | 没有在 CI 校验 `models.py` 改动是否生成了迁移文件 | 部署时才发现缺迁移，甚至线上表结构不一致 |
| 覆盖率门槛 | 只上传 `coverage.xml`，没有 `--cov-fail-under` | 覆盖率可以悄悄一路下滑，没人发现 |
| 依赖安全 | 没有 `pip-audit` / `npm audit` | 依赖出现已知 CVE 时只能靠人工关注 |
| 依赖更新 | 手工升级 requirements / package.json | 依赖长期滞后，一次性大升级风险高 |
| Ruff | 原 `continue-on-error: true`，只提示不阻断（现已改为阻断） | 代码规范问题可以一路带进 main |

质量门禁的核心思路不是“多跑几个命令”，而是：**把可自动判定的标准前移到 CI，失败即阻断合并/部署，并在文档里写清楚如何修复和例外处理**。

## 2. 各项门禁的原理、做法与用法

### 2.1 迁移一致性检查

**原理**：Django 的 `makemigrations --check --dry-run` 会比较当前 `models.py` 与已有迁移文件，如果有模型变更却没生成迁移，命令以非零退出码结束。CI 中把它作为一步，任何“改了模型忘了迁移”的提交都会直接失败。

**CI 环境注意点**：`makemigrations` 默认会连接数据库读取已应用迁移；GitHub Actions 没有 MySQL 服务，直接执行可能因连不上数据库报错。推荐做法是在测试环境（pytest 检测下自动使用 SQLite 内存库）里执行检查，例如增加一个 pytest 用例：

```python
# cube_api/cube_api/tests/test_migrations.py
import pytest
from django.core.management import call_command


@pytest.mark.django_db
def test_no_missing_migrations():
    """有模型变更但未生成迁移时让 CI 失败"""
    call_command('makemigrations', check_changes=True, dry_run=True)
```

这样和现有测试共用 SQLite 内存库、Mock Redis 与测试配置，不需要新增 CI 服务或数据库连接；本地也可以用同一个命令验证。

**实现位置（已落地）**：
- 新增 [cube_api/tests/test_migrations.py](/code/cube_api/cube_api/tests/test_migrations.py)（含 `__init__.py`），用 `call_command('makemigrations', check_changes=True, dry_run=True, verbosity=0)`；
- CI 的 `backend-check` Job 中自然的 `pytest` 步骤会自动执行它，无需额外 YAML 步骤；
- 已验证：正常情况下测试通过；缺迁移时 `makemigrations` 抛 `SystemExit` 导致测试失败。

**用法**：
- 本地发现 `test_no_missing_migrations` 失败时，在 `cube_api` 下执行：
  ```bash
  python manage.py makemigrations
  # 检查生成内容后再提交
  ```
- 如果只是测试数据/临时调试改模型，确保提交前已 `migrate` 并带上迁移文件。

**误报/例外**：正常不需要忽略；如果确实遇到 Django 版本或动态字段的已知误报，先确认 `makemigrations --dry-run` 输出，再在测试中加注释说明，而不是直接删测试。

### 2.2 覆盖率阈值

**原理**：`pytest-cov` 在收集覆盖率后可以按 `fail_under` 判定；低于阈值时 pytest 以非零退出码结束。之前 CI 只生成报告不设阈值，等于没有门禁。

**做法（已落地）**：
1. 本地实测有效覆盖率基线约 **77%**（排除 tests / migrations / management commands 后）；此前未排除时表面覆盖率约 82%，含测试文件导致虚高；
2. 在 [cube_api/pyproject.toml](/code/cube_api/pyproject.toml) 增加 `[tool.coverage.run] omit`，排除 `*/tests/*`、`*/migrations/*`、`*/management/commands/*`；
3. 在 [cicd.yml](/code/.github/workflows/cicd.yml) 的 pytest 命令增加 `--cov-fail-under=75`（基线向下取整）；
4. 阈值按“只升不降”维护：每次新功能带测试，如果覆盖率提升，后续手动上调阈值。

**CI 命令**：

```bash
pytest --cov=cube_api/apps --cov=cube_api/utils \
  --cov-report=xml --cov-report=term-missing \
  --cov-fail-under=75
```

**用法**：
- 本地跑同样命令检查自己是否拉低覆盖率；
- 新增模块/功能时同步补测试，而不是靠调低阈值过关；
- 查看 `term-missing` 或上传的 `coverage.xml` 定位未覆盖分支。

**注意**：现有测试在测试模式自动切 SQLite 内存库、LocMemCache、Mock Redis，覆盖率只统计 `cube_api/apps` 和 `cube_api/utils`；阈值应基于这个范围，不要把迁移文件/测试文件算进去。

### 2.3 依赖安全审计（pip-audit / npm audit）

**原理**：
- `pip-audit -r requirements.txt` 读取锁定依赖，查询 PyPI/OSV 等漏洞数据库，列出存在已知漏洞的包和修复版本；
- `npm audit --omit=dev --audit-level=high` 根据 `package-lock.json` 查询 npm 漏洞数据库，按严重级别筛选。`--omit=dev` 避免把仅开发期依赖的问题当成生产阻断项。

**做法**：
- 后端 `backend-check` Job 增加一步（在依赖安装后）：
  ```yaml
  - name: 依赖安全审计
    working-directory: cube_api
    run: |
      pip install pip-audit
      pip-audit -r requirements.txt
  ```
- 前端 `frontend-check` Job 增加一步（`npm ci` 后）：
  ```yaml
  - name: 前端依赖安全审计
    working-directory: cube_front
    run: npm audit --omit=dev --audit-level=high
  ```
- **实施结果**：
  - 前端：`npm audit fix --omit=dev` 修复生产依赖漏洞，`package-lock.json` 已更新；复查 `npm audit --omit=dev --audit-level=high` 为 0 vulnerabilities；
  - 后端：根据 pip-audit 基线升级了关键依赖：
    - `Django 6.0.5 → 6.0.11`
    - `djangorestframework 3.17.1 → 3.18.2`
    - `daphne 4.1.2 → 4.2.2`
    - `cryptography 49.0.0 → 51.0.1`、`pyOpenSSL 26.3.0 → 26.5.1`
    - `pillow 12.2.0 → 13.0.0`
    - `PyJWT 2.12.1 → 2.15.0`
    - `sqlparse 0.5.5 → 0.6.1`
    - `pytest 8.4.2 → 9.0.3`、`pytest-asyncio 0.25.3 → 1.5.0`、`pytest-django 4.11.0 → 4.14.0`
  - 升级后全量测试 + 覆盖率门禁通过（77.38% > 75%）；
  - 后续若出现新漏洞：优先升级依赖，确实暂时无法升级时用 `pip-audit --ignore-vuln <ID>` 或 npm 忽略方式**附注释与复核日期**登记，不得静默跳过；
  - 当前唯一忽略项：`pillow 13.0.0` 的 `CVE-2026-137940` 暂无修复版本（13.0.0 已是当前最新），CI 使用 `--ignore-vuln CVE-2026-137940` 并在 workflow 注释中登记复核时间 2027-07-01；其余直接依赖通过 OSV 复核无已知漏洞（本地用 `--no-deps --vulnerability-service osv` 验证），完整解析依赖的复核以首次 CI 运行为准。

**用法**：
- 本地可执行：
  ```bash
  cd cube_api
  pip install pip-audit
  pip-audit -r requirements.txt

  cd ../cube_front
  npm audit --omit=dev --audit-level=high
  ```
- 看到漏洞时优先看 `Fix Available` 和建议版本，升完依赖务必跑 `pytest` / `npm run build`。

### 2.4 Dependabot 自动依赖更新

**原理**：GitHub Dependabot 按 `.github/dependabot.yml` 配置，定期扫描依赖清单和锁文件，发现新版本 PR（以及安全更新 PR），由 CI 自动验证、人工确认合并。它负责“持续发现新版本”，CI 门禁负责“升级不能破坏代码”。

**建议配置**：新增 `.github/dependabot.yml`：

```yaml
version: 2
updates:
  - package-ecosystem: "pip"
    directory: "/cube_api"
    schedule:
      interval: "weekly"
      day: "monday"
      time: "09:00"
      timezone: "Asia/Shanghai"
    open-pull-requests-limit: 5
    labels: ["dependencies", "backend"]
    commit-message:
      prefix: "chore"
      include: "scope"

  - package-ecosystem: "npm"
    directory: "/cube_front"
    schedule:
      interval: "weekly"
      day: "monday"
      time: "09:00"
      timezone: "Asia/Shanghai"
    open-pull-requests-limit: 5
    labels: ["dependencies", "frontend"]
    commit-message:
      prefix: "chore"
      include: "scope"

  - package-ecosystem: "github-actions"
    directory: "/"
    schedule:
      interval: "weekly"
    labels: ["dependencies", "ci"]
    commit-message:
      prefix: "ci"
      include: "scope"
```

（Docker 镜像 tag 的更新可后续再加 `docker` ecosystem；先覆盖 pip/npm/actions 这三类主要依赖，避免一次 PR 过多。）

**用法**：
- Dependabot PR 会出现 `chore(deps): ...`，CI 自动跑 Ruff/pytest/build/审计；
- 优先合并安全更新（security advisories），版本升级 PR 逐批合并；不配置自动合并，保留人工 review；
- 合并冲突或升级失败时，在 PR 中修适配或关闭该 PR 并在下次周期重新检查，不要直接忽略所有更新。

### 2.5 Ruff 阻断（已启用）

已用 `pre-commit run ruff-check --all-files` 验证全仓库通过，并已移除 `backend-check` 中 Ruff 步骤的 `continue-on-error: true`，现在 `ruff check cube_api/` 失败会真正阻断 CI。后续新增代码需保持 Ruff 通过（pre-commit 也会在提交前检查）。

注意：`cube_api/` 下同时存在 `ruff.toml` 与 `pyproject.toml`，Ruff 会优先读取 `ruff.toml`；已在 `ruff.toml` 的 `ignore` 中补充 `E402`（Django asgi/settings 脚本在 `django.setup()` 后导入属于正常写法），与 pre-commit 的 `--ignore E402` 及 `pyproject.toml` 设置保持一致。

## 3. 涉及文件与改动清单（已实施）

1. [.github/workflows/cicd.yml](/code/.github/workflows/cicd.yml)
   - 后端：pytest 加 `--cov-fail-under=75`（迁移检查由 `test_migrations.py` 自动执行）；增加 `pip-audit -r requirements.txt --progress-spinner off --ignore-vuln CVE-2026-137940` 步骤；Ruff 移除 `continue-on-error` 改为阻断；
   - 前端：`npm ci` 后增加 `npm audit --omit=dev --audit-level=high --registry=https://registry.npmjs.org`。
2. [.github/dependabot.yml](/code/.github/dependabot.yml)（新增）
   - pip / npm / github-actions 三组每周一 09:00（Asia/Shanghai）检查，pip/npm 前缀 `chore`、actions 前缀 `ci`，不自动合并。
3. [cube_api/tests/test_migrations.py](/code/cube_api/cube_api/tests/test_migrations.py)（新增）
   - `test_no_missing_migrations` 迁移一致性测试。
4. [cube_api/pyproject.toml](/code/cube_api/pyproject.toml)
   - 增加 `[tool.coverage.run] omit` 排除测试、迁移与管理命令。
5. [cube_api/requirements.txt](/code/cube_api/requirements.txt)、[cube_front/package-lock.json](/code/cube_front/package-lock.json)
   - 修复依赖安全审计基线漏洞的版本升级。
6. `docs/`：本文件 + `docs/_sidebar.md`、`docs/README.md` 索引；`docs/guides/Git分支策略与CICD流程.md` 同步 CI 步骤说明；`docs/修改日志.md` 记录本次改动。

## 4. 验证步骤

1. **本地验证**：
   - 运行 `pytest` 确认新增迁移测试通过、现有测试通过；
   - 用当前覆盖率确定阈值并本地跑一次带 `--cov-fail-under` 的命令；
   - 本地跑 `pip-audit` / `npm audit`，确认基线与处理方案。
2. **CI 验证**：
   - push 到 dev 后观察 backend-check、frontend-check 所有步骤为绿色；
   - 人为构造一次缺失迁移（本地临时改 model 不生成迁移）确认迁移测试能失败；
   - 确认覆盖率低于阈值时 CI 会失败（可用临时阈值验证，验证后恢复）。
3. **Dependabot 验证**：
   - 推送 `.github/dependabot.yml` 后在 GitHub Insights → Dependency graph → Dependabot 查看解析成功、任务已排期。

## 5. 日常使用与故障处理

| 场景 | 处理方式 |
| --- | --- |
| 改了 models 忘记迁移 | CI 的迁移测试失败；本地 `python manage.py makemigrations` 生成迁移并提交 |
| 覆盖率低于阈值 | 看 `--cov-report=term-missing` 补测试；临时不要随意降阈值，若确需调整先评审并在文档记录 |
| `pip-audit` 报高危漏洞 | 优先升级到修复版本并跑全量测试；无法立刻升级时在命令中显式 `--ignore-vuln <ID>` 并注明原因与复核日期 |
| `npm audit` 报漏洞 | 优先 `npm update` / 升级依赖并重新 build；确认是否仅 dev 依赖（`--omit=dev`） |
| Dependabot PR CI 失败 | 在 PR 中修代码或依赖版本；不要让自动 PR 长期堆积 |
| 公开注册/分支策略相关的 CI skip | 纯文档变更自动跳过测试，不触发部署；当前行为不变 |

## 6. 当前配置摘要

1. 覆盖率阈值：**75%**（实测基线 77.38%，只升不降）；
2. `pip-audit` / `npm audit`：均为阻断门禁；首次基线问题已通过升级依赖修复；`pip-audit` 保留唯一登记忽略项 `CVE-2026-137940`（pillow 13.0.0 暂无修复版本，复核日期 2027-07-01）；
3. Dependabot：每周一 09:00（Asia/Shanghai）检查 pip / npm / github-actions，不自动合并；
4. Ruff：已改为阻断门禁；
5. 验证结果：本地 `pytest --cov... --cov-fail-under=75` 通过（77.38%）；`npm run build` 通过且 `npm audit --omit=dev --audit-level=high` 为 0 vulnerabilities；`pre-commit run ruff-check --all-files` 通过；后端升级后的完整 `pip-audit` 复核待首次 CI 运行确认。
