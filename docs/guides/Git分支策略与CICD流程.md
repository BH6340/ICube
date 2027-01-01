# Git 分支策略与 CI/CD 流程

> 本文面向小白，用通俗的话讲清楚 CI/CD 是什么、为什么要用、它在背后是怎么干活的。看完你就能理解 GitHub Actions 里那些绿色对勾和红色叉叉到底在干嘛。

## 目录

- [CI/CD 是什么（小白必读）](#cicd-是什么小白必读)
- [GitHub Actions 工作原理](#github-actions-工作原理)
- [Docker 构建缓存原理](#docker-构建缓存原理)
- [两套发版方案：一句话看懂](#两套发版方案一句话看懂)
- [分支模型](#分支模型)
- [现方案：Tag 发版流程](#现方案tag-发版流程)
- [原方案：PR 合并流程](#原方案pr-合并流程)
- [紧急修复流程](#紧急修复流程)
- [两套方案对比](#两套方案对比)
- [GitHub 仓库配置](#github-仓库配置)
- [CI/CD 总览](#cicd-总览)
- [CI 触发规则与路径过滤](#ci-触发规则与路径过滤)
- [CI Jobs 详解](#ci-jobs-详解)
- [CD 自动部署详解](#cd-自动部署详解)
- [部署日志持久化](#部署日志持久化)
- [自动 CHANGELOG](#自动-changelog)
- [部署通知](#部署通知)
- [本地测试环境](#本地测试环境)
- [首次配置步骤](#首次配置步骤)
- [注意事项](#注意事项)

---

## CI/CD 是什么（小白必读）

### 用生活中的例子理解

想象你在一家奶茶店打工：

- **没有 CI/CD 时**：你做好一杯奶茶，自己尝一口（手动测试），觉得没问题就端给客人（手动部署）。但你有时候会忘放糖、或者用错茶底，客人喝了一口就吐了。

- **有了 CI/CD 后**：你每做一杯奶茶，旁边有一台自动检测机：
  - **CI（持续集成）**：自动检测糖度、茶底温度、配料对不对，全部合格才允许出餐
  - **CD（持续部署）**：检测合格后，自动通过传送带送到客人桌上，不用你端

### 用程序员的话讲

| 概念 | 全称 | 通俗解释 | 在本项目中做什么 |
|------|------|---------|----------------|
| **CI** | Continuous Integration 持续集成 | "代码提交后自动检查有没有问题" | 跑测试、构建前端、验证 Docker 镜像 |
| **CD** | Continuous Deployment 持续部署 | "检查通过后自动上线" | SSH 到服务器执行部署脚本 |

### 为什么要用 CI/CD

1. **防止"我本地明明能跑啊"** — 你电脑上能跑不代表服务器上能跑，CI 在一个干净的环境里重新构建一遍
2. **不用手动 SSH 上去敲命令部署** — 点一下合并，自动上线
3. **部署失败能自动回滚** — 不用半夜爬起来手动救场
4. **每次提交都有记录** — 哪次提交引入了 bug，一目了然

---

## GitHub Actions 工作原理

### 它到底是什么

GitHub Actions 就是 GitHub 提供的"免费机器人"。你告诉它"什么时候做什么事"，它就乖乖照做。

### 核心概念（从大到小）

```
Workflow（工作流）          ← 一个 .yml 文件，描述整套流程
  └── Job（任务）            ← 一个独立的"小项目"，比如"后端测试"
       └── Step（步骤）      ← 一条条具体命令，比如"安装依赖"、"跑测试"
```

| 概念 | 类比奶茶店 | 说明 |
|------|-----------|------|
| **Workflow** | 整套出餐流程 | 存在 `.github/workflows/` 目录下的 `.yml` 文件 |
| **Job** | 一个操作台 | 比如"泡茶台"、"配料台"，可以同时干（并行） |
| **Step** | 一个动作 | 比如"放茶叶"、"加热水"、"过滤茶渣" |
| **Runner** | 操作员 | GitHub 提供的虚拟机，Ubuntu 系统，2 核 7GB 内存 |
| **Action** | 专用工具 | 别人写好的步骤包，比如"上传文件"、"设置 Node 环境" |

### 一次 CI 运行的完整过程

```
1. 你 push 代码到 GitHub
   │
2. GitHub 检测到："哦，这个仓库有 workflow 文件，触发条件匹配"
   │
3. GitHub 分配一台虚拟机（Runner）
   │  ↳ 全新的 Ubuntu 系统，什么都没有
   │  ↳ 免费版有使用时间限制（公开仓库无限制，私有仓库每月 2000 分钟）
   │
4. 虚拟机启动，拉取你的代码（git checkout）
   │
5. 按顺序执行每个 Job 的每个 Step
   │  ↳ 安装依赖、跑测试、构建镜像...
   │  ↳ 每一步都有日志输出
   │
6. 全部成功 → 打个绿色对勾 ✅
   有一个失败 → 打个红色叉叉 ❌
   │
7. 虚拟机销毁（什么都不留下，下次又是全新的）
```

> **为什么每次都要从头开始？** 因为干净环境才能保证"你本地能跑、CI 也能跑"。如果虚拟机上残留了上次的东西，可能会掩盖问题。但这也是为什么 CI 有时候慢——每次都要重新装依赖。

### 并行 Job 是什么

多个 Job 之间是**同时运行**的，就像奶茶店里"泡茶的"和"备料的"可以同时开工。

```
push 代码
  │
  ├─ backend-check（后端测试） ← 同时跑
  ├─ frontend-check（前端构建） ← 同时跑
  └─ docker-build-api（后端 Docker）← 同时跑
  └─ docker-build-front（前端 Docker）← 同时跑
```

但如果一个 Job 需要另一个 Job 的结果（比如"部署"必须等"测试"通过），就用 `needs` 关键字指定依赖关系：

```yaml
deploy:
  needs: [backend-check, frontend-check, docker-build-api, docker-build-front]
```

### Artifact 是什么

前面说了，虚拟机跑完就销毁了。那如果你想保留测试报告、部署日志这些文件怎么办？

用 **Artifact**（产物）—— 把文件上传到 GitHub 的服务器上存着，之后可以下载查看。

类比：奶茶做完后拍个照存档，客人说"这奶茶不对"时可以翻照片查当时的状态。

```
虚拟机里生成文件
  ↓
actions/upload-artifact 上传
  ↓
GitHub 服务器保存（有过期时间，默认 90 天）
  ↓
Actions 页面可以下载查看
```

---

## Docker 构建缓存原理

### 为什么 Docker 构建有时候快有时候慢

Docker 镜像是**一层一层**叠起来的，每一层对应 Dockerfile 里的一条指令：

```
第 1 层：基础系统（python:3.13-slim）   ← 几百 MB，最慢
第 2 层：安装系统依赖（gcc 等）
第 3 层：复制 requirements.txt
第 4 层：pip 安装 Python 依赖        ← 也很慢，要下载编译
第 5 层：复制项目代码                 ← 很快，只是复制文件
第 6 层：创建日志目录
```

**缓存的魔法**：如果某一层的输入（文件内容、命令内容）没变，Docker 就直接用上次的结果，跳过执行。

```
第一次构建（全量）：
  ✅ 拉取基础镜像（2 分钟）
  ✅ 安装系统依赖（1 分钟）
  ✅ pip 安装依赖（2 分钟）
  ✅ 复制代码（几秒）
  总计：~5 分钟

第二次构建（只改了代码，依赖没变）：
  🟡 基础镜像（缓存命中，跳过）
  🟡 系统依赖（缓存命中，跳过）
  🟡 pip 依赖（缓存命中，跳过）
  ✅ 复制代码（几秒）← 只有这层重新执行
  总计：~30 秒
```

### 为什么之前 CI 构建慢

GitHub Actions 每次用全新的虚拟机，**默认没有 Docker 缓存**。所以每次构建都要从头来，5 分钟起步。

### 现在怎么解决的

用了 `docker/build-push-action` 的 `cache-from` / `cache-to` 功能，把 Docker 每一层的缓存保存到 GitHub Actions Cache 里：

```yaml
cache-from: type=gha,scope=api     # 从 GitHub Cache 读缓存
cache-to: type=gha,scope=api,mode=max  # 把新的缓存写回 GitHub Cache
```

- `scope=api` / `scope=front`：后端和前端各有各的缓存，互不干扰
- `mode=max`：缓存所有中间层（不只是最终镜像），加速效果最好

### Dockerfile 怎么写才能最大化缓存效果

关键原则：**把不容易变的放前面，容易变的放后面**。

```dockerfile
# ✅ 好的写法：依赖在前，代码在后
FROM python:3.13-slim          # 很少变 → 最前面
RUN apt-get install gcc ...    # 很少变
COPY requirements.txt .        # 偶尔变（加新依赖时才变）
RUN pip install -r requirements.txt  # 跟着 requirements.txt 变
COPY . .                       # 每次改代码都变 → 最后面
```

如果反过来写：

```dockerfile
# ❌ 坏的写法：代码在前，依赖在后
FROM python:3.13-slim
COPY . .                       # 每次改代码都变 → 后面全部失效
COPY requirements.txt .
RUN pip install -r requirements.txt  # 每次都要重新装，白瞎了缓存
```

本项目的 Dockerfile 已经是正确的顺序了，所以缓存效果会很好。

---

## 两套发版方案：一句话看懂

ICube 的 Web 上线演进过两套方案，**当前主力方案整合在 `cicd.yml` 中**，原 web-deploy.yml 已停用并归档到 `disabled/` 目录：

| 方案 | 工作流文件 | 怎么触发上线 | 一句话描述 |
|------|-----------|------------|-----------|
| **现方案（`cicd.yml` 统一管理）** | `.github/workflows/cicd.yml` | 三种触发：打 `web-v*` tag / dev push 含 `[deploy]` / 手动触发 | "CI 检查 + 自动合并 dev→main + 部署 + sync-dev + changelog 全在一个 workflow" |
| **原方案（PR 合并流程）** | `.github/workflows/cicd.yml`（历史模式） | 发一个 PR 合并到 main，push 到 main 后自动部署 | "提交代码 → 手动发 PR 合并 → 合并后自动部署" |

**当前主力是现方案**：日常开发 push 到 dev → CI 检查通过 → 自动合并到 main（不部署）；需要部署时打 tag 或加 `[deploy]`。原方案（PR 流程）作为历史路径保留，需要走代码评审时仍可用。

> **CI（检查）部分两套共用同一套 Job**：`backend-check`、`frontend-check`、`docker-build-api`、`docker-build-front`。差异只在"如何触发上线（CD）"。本文后续会分开讲两套 CD 流程，并在 [两套方案对比](#两套方案对比) 给出详细对照表。

---

## 分支模型

```
feature/xxx（可选）     dev               main
    │                   │                  │
    └── 合并到 dev ────→│                  │
                        │                  │
   【日常】push dev     │ CI 通过后         │
                        │ auto-merge ─────→│ （不部署，保持 main 最新）
                        │                  │
   【发版】Tag 发版     │  打 web-v* tag ─→│ → merge + 部署 → sync-dev → changelog
   【快速】[deploy]     │  push 含 [deploy] →│ → merge + 部署 → sync-dev → changelog
   【手动】Actions 页面  │                  │ → 手动触发部署 → sync-dev → changelog
   【原方案】PR 发版     └── PR 到 main ───→│ → （历史模式，push main 不自动部署）
                        hotfix/xxx ───────→│ → 合并到 main
                              │             │
                              └── 反合并 → dev
```

| 分支 | 用途 | 保护 | CI | 部署 |
|------|------|------|-----|------|
| `main` | 生产环境代码 | 禁止直接 push，auto-merge 自动同步 | ✅ | 仅 tag/[deploy]/手动触发 |
| `dev` | 日常开发 | 不保护 | ✅ | `[deploy]` 触发 |
| `feature/*` | 临时功能分支（可选） | 不保护 | - | - |
| `hotfix/*` | 紧急修复（可选） | 不保护 | - | - |

---

## 现方案：`cicd.yml` 统一管理 + 三种部署触发

> 工作流文件：`.github/workflows/cicd.yml`。**当前主力方案**，CI 检查 + auto-merge + 部署全在一个 workflow 里，部署有三种触发方式。

### 1. 日常开发（push dev → CI → 自动合并到 main）

```bash
git checkout dev
git pull origin dev

# 写代码...
git add .
git commit -m "feat: xxx"
git push origin dev
```

push 到 dev 后，自动执行以下流程：

```
push dev
  │
  ├─ CI 检查（后端测试 + 前端构建 + Docker 构建）
  │
  └─ 检查通过 → auto-merge Job 自动合并 dev → main
     （含 [deploy] 的提交跳过 auto-merge，走部署流程）
     （纯文档变更 CI 跳过，但仍执行 auto-merge）
     （合并失败自动跳过，不阻塞）
```

> **为什么日常开发也要合并到 main？** main 分支始终保持最新代码，确保想部署时随时可以从 main 直接部署，不需要等合并。auto-merge 只合并不部署，不影响线上环境。

### 2. 打 tag 发版

确认 dev 上功能开发完成、CI 全绿后，**只需打一个 tag 并推送**：

```bash
# 本地打 tag（先拉最新 dev）
git pull origin dev

# 版本号命名建议：
#   新功能：minor+1 → web-v1.1.0
#   修复补丁：patch+1 → web-v1.0.2
#   大版本：major+1 → web-v2.0.0
git tag web-v1.1.0
git push origin web-v1.1.0
```

### 3. 自动发版流水线

推送 tag 后，`cicd.yml` 的 deploy Job 自动执行（全自动，无需人工介入）：

```
push tag web-v1.1.0
  │
  ├─ CI 检查（后端测试 + 前端构建 + Docker 构建）
  │
  ├─ 部署模式判定：发版模式（tag 触发）
  ├─ 检查 dev 与 main 是否有差异
  │    └─ 无差异 → 跳过 merge
  ├─ 合并 dev 到 main（release 模式 merge commit）→ push main
  ├─ 经 Cloudflare Tunnel SSH 部署到本地 WSL（deploy_update.sh）
  ├─ 同步 dev 到 main（git reset --hard + force push）
  ├─ 生成 CHANGELOG → 推到 dev
  └─ 微信通知（失败时通知）
```

> **为什么用 PAT 而非默认 Token？** `cicd.yml` 需要把代码 push 到 `main`（受保护分支）并触发后续操作，默认的 `GITHUB_TOKEN` push 到受保护分支可能受限，也无法触发其他 workflow，因此需要配置 `WEB_DEPLOY_TOKEN`（个人访问令牌 PAT）来鉴权推送。

### 4. 快速部署：`[deploy]` 模式

小修小补、文档更新等**不需要发版、不需要 merge 到 main**，但想立刻更新服务器时，在 commit message 里加 `[deploy]` 直接推 dev：

```bash
git commit -m "fix: 修复登录验证码显示 [deploy]"
git push origin dev
```

push 到 dev 后，`web-deploy.yml` 检测到 commit message 含 `[deploy]`，自动走**快速部署流程**：

- 跑 CI 检查（backend/frontend/docker）
- 全绿后直接部署（走同一套 `deploy_update.sh`）
- **不打 tag、merge main、sync-dev、生成 changelog 全都走**
- commit message 含 `[deploy]` 即触发（检查所有 commit）
- 合并到 main 的 commit 消息前缀为 `deploy: 快速部署` + 时间戳

> **注意**：多 commit push 时检查所有 commit message，任意一条含 `[deploy]` 即触发。`[deploy]` 提交会跳过 auto-merge（因为 deploy Job 内部会做 merge）。

### 5. 手动部署（workflow_dispatch）

不打 tag、也不需要走 `[deploy]` 快速部署时，可在 Actions 页面手动运行 `cicd.yml` 的 `workflow_dispatch`，部署 main 当前代码。手动触发**不做 merge**，直接部署当前分支。

> 纯文档变更等小更新想同步到服务器，用手动部署最方便。

---

## 原方案：PR 合并流程

> 工作流文件：`.github/workflows/cicd.yml`。作为**历史路径保留**，适用于需要人工代码评审、精确控制合并时机的场景。

### 1. 切换到 dev 分支开发

```bash
git checkout dev
git pull origin dev

# 写代码...
git add .
git commit -m "feat: xxx"
git push origin dev
```

push 到 dev 后，CI 自动触发检查（后端测试 + 前端构建 + Docker 构建），**不会部署**。

### 2. 发起 PR 合并到 main

1. 打开 `https://github.com/BH6340/ICube`
2. 点击 **"Compare & pull request"**（GitHub 会自动提示 dev 有新提交）
3. 确认 PR 方向：`base: main` ← `compare: dev`
4. 点击 **"Create pull request"**
5. CI 自动跑检查
6. CI 全绿后，点击 **"Merge pull request"** → **"Confirm merge"**
7. main 收到合并 → 自动触发部署

### 3. 合并后自动同步

合并到 main 后，CI 自动执行两个后续 Job：

1. **sync-dev**：将 dev 分支强制同步到 main 的最新 commit（`git reset --hard origin/main` + `git push --force`），确保下次 dev 上的 PR 只包含新提交
2. **changelog**：从 git log 自动生成 `CHANGELOG.md`，提交到 dev 分支（随下次 PR 进入 main）

本地只需：

```bash
git checkout dev
git pull origin dev
```

---

## 紧急修复流程

生产环境出 bug 需要紧急修复时，从 main 拉临时分支：

```bash
# 1. 从 main 创建 hotfix 分支
git checkout main
git pull origin main
git checkout -b hotfix/fix-xxx

# 2. 修复 bug
git add .
git commit -m "fix: 紧急修复 xxx"
git push origin hotfix/fix-xxx

# 3. 发 PR: hotfix/fix-xxx → main，CI 通过后合并 → 自动部署

# 4. 部署完成后，把修复同步回 dev（sync-dev 会自动处理，手动也可）
git checkout dev
git merge origin/main
git push origin dev

# 5. 删除 hotfix 分支
git branch -d hotfix/fix-xxx
git push origin --delete hotfix/fix-xxx
```

---

## 两套方案对比

| 维度 | 现方案：`cicd.yml` 统一管理 | 原方案：PR 合并（历史模式） |
|------|---------------------------|---------------------------|
| **工作流文件** | `.github/workflows/cicd.yml`（web-deploy.yml 已归档到 `disabled/`） | `.github/workflows/cicd.yml` |
| **触发方式** | 三种：打 `web-v*` tag / dev push 含 `[deploy]` / workflow_dispatch 手动 | push 到 main（PR 合并后自动触发） |
| **日常开发合并** | ✅ auto-merge：CI 通过后自动合并 dev→main（不部署） | ❌ 需手动发 PR |
| **发版命令** | `git tag web-v1.1.0 && git push origin web-v1.1.0` | 手动创建 PR → 网页上点 Merge |
| **快速部署（不发版）** | ✅ commit 加 `[deploy]` 推 dev → merge + 部署 + changelog | ❌（需手动触发 workflow_dispatch） |
| **手动部署** | ✅ workflow_dispatch → 直接部署 main | ✅ workflow_dispatch |
| **合并 main 的方式** | 自动 merge（tag 走 release commit，[deploy] 走快速部署 commit） | 手动在 GitHub 上合并 |
| **代码评审** | 无需评审，一条命令发版 | 可走评审（Require review） |
| **通知** | ✅（仅失败时通知） | ✅（仅失败时通知） |
| **部署脚本** | `deploy_update.sh`（同一套） | `deploy_update.sh`（同一套） |
| **同步 dev 到 main** | ✅ sync-dev Job | ✅ sync-dev Job |
| **自动 CHANGELOG** | ✅ changelog Job | ✅ changelog Job |
| **适合场景** | 个人开发、快速迭代、main 始终保持最新 | 需要人工把控合并、团队评审 |

### 发版命令对比（最常用到的差异）

```bash
# 现方案：Tag 发版（主推）
git pull origin dev
git tag web-v1.1.0
git push origin web-v1.1.0

# 原方案：PR 合并（历史）
git push origin dev
# → 打开 GitHub → 手动发 PR dev→main → 点 Merge
```

### 什么情况选哪套

- **日常功能迭代** → 用现方案，打 tag 一条命令搞定
- **需要代码评审 / 精确控制合并时机** → 用原方案发 PR
- **紧急修 bug** → 走 [紧急修复流程](#紧急修复流程)（从 main 拉分支 → PR → 合并）
- **只更新文档 / 小配置，不发版** → 手动触发 `cicd.yml` 的 `workflow_dispatch`

---

## GitHub 仓库配置

### 分支保护规则

进入 `Settings` → `Branches` → `Add branch protection rule`：

| 配置项 | 值 | 说明 |
|--------|-----|------|
| Branch name pattern | `main` | 保护 main 分支 |
| Require a pull request before merging | ✅ | 禁止直接 push |
| Require approvals | ❌ | 个人开发不需要审批 |
| Dismiss stale pull request approvals when new commits are pushed | ❌ | 无审批需求 |
| Require review from Code Owners | ❌ | 无 Code Owner |
| Require approval of the most recent reviewable push | ❌ | 个人开发 |
| Require status checks to pass before merging | ✅ | CI 必须通过才能合并 |
| Require branches to be up to date before merging | ❌ | 个人开发不需要 |
| Do not allow bypassing the above settings | ✅ | 防止管理员绕过 |

> **注意**：分支保护是 GitHub Free 公开仓库的功能。私有仓库需升级到 Pro。

### 合并策略

进入 `Settings` → `General` → `Pull Requests`：

- ✅ **Allow squash merging**（推荐）
- ❌ Allow merge commits
- ❌ Allow rebase merging

Squash merge 把 PR 的所有 commit 压成一个，main 历史干净整洁。

### GitHub Secrets

在 `Settings` → `Secrets and variables` → `Actions` 中配置：

| Secret | 用途 |
|--------|------|
| `SERVER_HOST` | SSH 目标域名（当前为 `ssh.bh6340.me`，经 Cloudflare Tunnel，**不是公网 IP**） |
| `SERVER_USER` | SSH 登录用户名（当前为 `bh`） |
| `SSH_PRIVATE_KEY` | SSH 私钥（当前为 `icube_deploy`） |
| `DEPLOY_PATH` | 服务器项目路径（当前为 `/home/bh/ICube`） |
| `SERVERCHAN_KEY` | Server酱微信通知密钥 |
| `WEB_DEPLOY_TOKEN` | 个人访问令牌 PAT，供 `cicd.yml` 推送受保护的 main 分支（auto-merge + 部署 merge 都需要） |

> **部署链路（Cloudflare Tunnel）**：部署目标是本地 WSL，家庭宽带回环地址，无法直接暴露 22 端口。`cloudflared/config.yml` 增加 `ssh.bh6340.me → tcp://host.docker.internal:22` 的 ingress，Cloudflare DNS 添加 `ssh` 的 CNAME 指向隧道；CI 中安装 `cloudflared`，用 `ssh -o ProxyCommand="cloudflared access ssh --hostname %h"` 连接，无需公网 IP、端口映射或开启路由器端口。

> Secrets 是什么？就是存密码的地方。你不想把服务器密码写进代码里吧？那就存在 GitHub 的 Secrets 里，CI 运行时才能读取到，代码里看不到明文。

---

## CI/CD 总览

**CI 检查部分两套方案共用**，差异在"如何触发上线"：

```
                            ┌─ 打 web-v* tag（现方案：web-deploy.yml）
开发完成 → push dev → CI 检查┤              │自动 merge + 部署
                            └─ 发 PR 合并 main（原方案：cicd.yml）
                                              │
                                              ▼
                             自动部署流水线（公共）
                                        │
                                        ├─ SSH 部署脚本（deploy_update.sh）
                                        ├─ 数据库迁移检查 + 备份
                                        ├─ 健康检查 + 自动回滚
                                        ├─ 部署日志 artifact
                                        ├─ 微信通知（仅失败时）
                                        │
                                        ▼
                                      sync-dev（dev 同步到 main）
                                        │
                                        ▼
                                      changelog（生成 CHANGELOG.md → 推到 dev）
```

### CI/CD 产物

| 产物 | 保留时长 | 用途 |
|------|---------|------|
| `coverage-report` artifact | 30 天 | XML 覆盖率报告 |
| `deploy-log-{run_id}` artifact | 90 天 | 部署完整 stdout，排查部署失败 |

---

## CI 触发规则与路径过滤

### 顶层路径过滤

CI 仅在以下路径有变更时触发：

```
cube_api/**    后端代码
cube_front/**  前端代码
docker-compose.yml
**/Dockerfile
scripts/**     部署脚本
.github/workflows/cicd.yml
docs/**        文档（触发部署，CI Job 自动跳过）
README.md
```

> **为什么文档变更不再触发部署？** 现方案中日常开发 auto-merge 会把文档变更也同步到 main，但 push 到 main 不再自动部署。想同步文档到服务器，走手动部署（workflow_dispatch）或加 `[deploy]` 触发。

### 触发矩阵

**现方案（`cicd.yml` 统一管理）触发**：

| 事件 | 后端检查 | 前端构建 | Docker 构建 | auto-merge | 部署 |
|------|:-------:|:-------:|:----------:|:----------:|:----:|
| push 到 `dev`（普通提交） | ✅ | ✅ | ✅ | ✅ | - |
| push 到 `dev`（含 `[deploy]`） | ✅ | ✅ | ✅ | ⏭（跳过，deploy 内做 merge） | ✅ |
| push 到 `main`（auto-merge 合并） | ✅ | ✅ | ✅ | - | -（不自动部署） |
| 打 `web-v*` tag | ✅ | ✅ | ✅ | - | ✅ |
| PR: `dev` → `main` | ✅ | ✅ | ✅ | - | - |
| 手动触发 `workflow_dispatch` | ✅ | ✅ | ✅ | - | ✅ |
| 纯文档变更（push dev） | ⏭ | ⏭ | ⏭ | ✅ | - |
| 纯文档变更（tag / [deploy] / 手动） | ⏭ | ⏭ | ⏭ | - | ✅ |

> push 到 main 不再自动部署（避免 auto-merge 每次都触发部署），部署统一由 tag / [deploy] / workflow_dispatch 三种方式触发。

### Job 内部路径过滤

每个 Job 内部用 `git diff` + `grep` 二次判断，仅相关文件变更时才实际执行：

| 文件变更 | 后端检查 | 前端构建 | 后端 Docker | 前端 Docker |
|---------|:-------:|:-------:|:----------:|:----------:|
| `cube_api/**` | ✅ 执行 | ⏭ 跳过 | ⏭ 跳过 | ⏭ 跳过 |
| `cube_front/**` | ⏭ 跳过 | ✅ 执行 | ⏭ 跳过 | ⏭ 跳过 |
| `cube_api/Dockerfile` / `docker-compose.yml` | ⏭ 跳过 | ⏭ 跳过 | ✅ 执行 | ✅ 执行 |
| `cube_front/Dockerfile` | ⏭ 跳过 | ⏭ 跳过 | ⏭ 跳过 | ✅ 执行 |
| `docs/**` / `*.md` | ⏭ 跳过 | ⏭ 跳过 | ⏭ 跳过 | ⏭ 跳过 |

> **工作原理**：用 `git diff --name-only HEAD~1 HEAD` 列出变更文件，再用 `grep -c '^cube_api/'` 数匹配的行数。如果行数大于 0，说明有相关变更，就执行后面的步骤。否则就跳过。

---

## CI Jobs 详解

### 1. backend-check（后端 Lint + Test）

| 步骤 | 命令 | 说明 |
|------|------|------|
| 拉取代码 | `actions/checkout@v5` | `fetch-depth: 2` 以便和上一个 commit 比较 |
| 路径检测 | `git diff` + `grep` | 仅 `cube_api/**` 变更时执行后续步骤 |
| 系统依赖 | `apt-get install default-libmysqlclient-dev` | mysqlclient 编译需要 |
| Python 环境 | `actions/setup-python@v5` | 设置 Python 版本，缓存 pip 下载 |
| Python 依赖 | `pip install -r requirements.txt` + `ruff` | 含 pytest/pytest-django/pytest-cov |
| Ruff 检查 | `ruff check cube_api/`（工作目录 `cube_api`） | 质量门禁，失败阻断 |
| 全量测试 | `pytest --cov=cube_api/apps --cov=cube_api/utils --cov-report=xml --cov-report=term-missing --cov-fail-under=75` | 含迁移一致性测试；覆盖率低于 75% 失败 |
| 依赖安全审计 | `pip install pip-audit && pip-audit -r requirements.txt --progress-spinner off` | 后端依赖漏洞阻断 |
| 覆盖率上传 | `actions/upload-artifact@v5` | `coverage-report`，保留 30 天 |

### 2. frontend-check（前端 Build 验证）

| 步骤 | 命令 | 说明 |
|------|------|------|
| 拉取代码 | `actions/checkout@v5` | |
| 路径检测 | `git diff` + `grep` | 仅 `cube_front/**` 变更时执行 |
| Node 环境 | `actions/setup-node@v5` | 设置 Node 版本，缓存 npm |
| 前端依赖 | `npm ci` | 基于 package-lock.json，严格一致 |
| 依赖安全审计 | `npm audit --omit=dev --audit-level=high --registry=https://registry.npmjs.org` | 生产依赖 high/critical 阻断 |
| 构建验证 | `npm run build` | Vite 生产构建 |

### 3. docker-build-api（后端 Docker 镜像构建验证）

| 步骤 | 说明 |
|------|------|
| 拉取代码 | `actions/checkout@v5` |
| 路径检测 | 仅 `cube_api/Dockerfile` 或 `docker-compose.yml` 变更时执行 |
| 设置 Buildx | `docker/setup-buildx-action@v3` | 启用 BuildKit 高级功能 |
| 构建镜像 | `docker/build-push-action@v6` | 带层缓存（`type=gha,scope=api`），依赖不变时 ~30s |

### 4. docker-build-front（前端 Docker 镜像构建验证 + compose 校验）

| 步骤 | 说明 |
|------|------|
| 拉取代码 | `actions/checkout@v5` |
| 路径检测 | 仅 `cube_front/Dockerfile` 或 `docker-compose.yml` 变更时执行 |
| 设置 Buildx | `docker/setup-buildx-action@v3` | 启用 BuildKit |
| 构建镜像 | `docker/build-push-action@v6` | 带层缓存（`type=gha,scope=front`） |
| compose 校验 | `docker compose config -q` | 验证 compose 配置语法正确 |

> **为什么拆成两个 Job？** 因为可以并行构建，总时间取两者最大值，而不是相加。后端构建慢（要编译 Python 原生扩展），前端快，并行的话总耗时基本等于后端构建时间。

---

## CD 自动部署详解

### 触发条件

现方案的部署逻辑整合在 `cicd.yml` 的 deploy Job 中，有三种触发方式：

| 触发方式 | 场景 | merge dev→main |
|---------|------|:--------------:|
| **tag `web-v*`** | 正式发版 | ✅（release commit） |
| **push dev 含 `[deploy]`** | 快速部署 | ✅（快速部署 commit） |
| **workflow_dispatch** | 手动部署 | ❌（直接部署当前分支） |

触发条件的核心逻辑：

```
!cancelled()
&& CI Job 全部通过（或被跳过）
&& (
     workflow_dispatch
     || startsWith(github.ref, 'refs/tags/web-v')
     || (github.ref == 'refs/heads/dev' && commits contain '[deploy]')
   )
```

无论哪种方式触发，落地到服务器上的部署步骤完全一致（都由 `deploy_update.sh` 执行）：

### 部署流程（5 步）

```
[0/5] 强制同步远程代码
  ├── git fetch origin main
  ├── 记录 PREV_COMMIT（用于回滚）
  ├── 检测本地改动 → 备份为 /tmp/local_changes_*.patch
  └── git reset --hard origin/main

[1/5] 变更分析与增量构建
  ├── git diff 判断哪些文件变了
  ├── 前端变了 → 重新构建 front 镜像
  ├── 后端变了 → 重新构建 api 镜像
  ├── compose 变了 → docker compose up -d 重新应用
  └── nginx 变了 → 重启 nginx 容器

[2/5] 数据库迁移
  ├── git diff 检测 migration 文件；无变更时用 showmigrations --plan 兜底检测未应用迁移
  ├── 有待应用迁移 → mysqldump 备份数据库 → migrate --noinput
  │   ├── 迁移成功 → 清理备份文件
  │   └── 迁移失败 → 恢复数据库 + 代码回滚 → exit 1
  └── 无迁移 → 跳过

[3/5] 健康检查（5 次重试，每次间隔 3s）
  ├── curl http://localhost/          → 前端 200
  ├── curl http://localhost/api/home/banners/ → API 200
  ├── 通过 → 继续
  └── 失败 → 代码回滚到 PREV_COMMIT → 回滚后健康检查 → exit 1

[4/5] 部署成功
  ├── collectstatic 收集静态文件
  ├── 后端变了则重启 api 容器
  └── 输出当前 commit 和时间

[5/5] 异步全量备份（部署成功后）
  └── nohup ./scripts/backup.sh > /tmp/backup_deploy.log 2>&1 &
```

> CI 部署 job 的 SSH 调用带隧道瞬断重试：仅当 SSH 退出码为 255（如 `websocket: bad handshake`）时最多重试 3 次、间隔 15 秒；部署脚本本身失败（非 255）不重试，避免重复执行已部分完成的部署。镜像构建默认不再强制 `--pull`，基础镜像缺失时由 BuildKit 自动拉取。

### 自动回滚机制

**代码回滚**（`rollback_code`）：
1. `git reset --hard $PREV_COMMIT` 回退到部署前 commit
2. 重新构建镜像并启动服务
3. 等待 3s 后进入健康检查

**数据库回滚**（`rollback_db`）：
1. `mysql < $DB_BACKUP_FILE` 从备份恢复数据库
2. 配合代码回滚一起执行

**回滚触发条件**：
- 健康检查 5 次全部失败 → 代码回滚
- 数据库迁移失败 → 数据库回滚 + 代码回滚

**本地改动保护**：
- `git reset --hard` 前检测 `git status --porcelain`
- 有本地改动时生成 `/tmp/local_changes_$(date +%Y%m%d_%H%M%S).patch` 备份
- 避免强制覆盖服务器上的手动修改

---

## 部署日志持久化

部署过程的 SSH stdout 保存为 GitHub Actions artifact，便于排查部署失败：

```yaml
- name: 保存部署日志
  if: always()
  env:
    DEPLOY_STDOUT: ${{ steps.deploy.outputs.stdout }}
  run: printf '%s\n' "$DEPLOY_STDOUT" > deploy.log
  continue-on-error: true

- name: 上传部署日志
  if: always()
  uses: actions/upload-artifact@v5
  with:
    name: deploy-log-${{ github.run_id }}
    path: deploy.log
    retention-days: 90
  continue-on-error: true
```

**使用方式**：
- 部署失败时在 Actions run 页面直接下载 `deploy-log-{run_id}` artifact
- 日志保留 90 天，无需登录服务器查看

> **`always()` 是什么？** 就是"不管前面成功还是失败，都要执行我"。部署失败了更需要日志来排查原因，所以日志保存必须在任何情况下都执行。
>
> **`continue-on-error: true` 呢？** 就是"就算我失败了也别影响整体流程"。保存日志是次要任务，不能因为日志没存上反而把部署标红。

---

## 自动 CHANGELOG

部署成功且 sync-dev 完成后，自动从 git log 生成 `CHANGELOG.md`。现方案（`web-deploy.yml`）将其内置于 workflow，原方案（`cicd.yml`）作为独立 `changelog` Job，两者逻辑一致：

```bash
# 按 conventional commit 类型分组
for entry in "feat:新功能" "fix:修复" "docs:文档" "refactor:重构" ...
  COMMITS=$(git log --pretty=format:"- %s (%h)" --no-merges --grep="^${type}")
  # 有提交才输出对应分组
```

**提交目标**：推送到 dev 分支（main 受保护无法直接 push），随下次 PR 合并进入 main。

**与 `docs/修改日志.md` 的区别**：

| 维度 | `CHANGELOG.md`（自动） | `docs/修改日志.md`（手动） |
|------|----------------------|------------------------|
| 生成方式 | CI 从 git log 自动生成 | 人工编写 |
| 内容 | commit message 汇总 | 修改原因、影响范围 |
| 更新频率 | 每次 main 合并 | 每次重要改动 |
| 用途 | 技术改动归档 | 业务决策记录 |

---

## 部署通知

通过 Server酱（微信推送）**仅在部署失败时**通知。成功部署不发送通知，避免打扰（Server酱免费版每天仅 5 条配额）。两套方案一致。

**部署失败**（可能已自动回滚）：
```
title: ICube 部署失败
des:   Commit: <commit message>
       时间: 2026-08-31 18:00:00
       状态: ❌ 部署失败（可能已自动回滚）
       [查看详情](Actions 链接)
```

---

## 本地测试环境

### 测试命令

```bash
# 使用 pytest（推荐）
cd cube_api
pytest                                          # 全量测试
pytest cube_api/apps/accounts/tests/            # 指定模块
pytest cube_api/apps/timer/tests/test_models.py # 指定文件
pytest -v --tb=short                            # 详细输出

# 覆盖率报告
pytest --cov=cube_api/apps --cov=cube_api/utils --cov-report=term-missing
pytest --cov=cube_api/apps --cov-report=html    # HTML 报告 → htmlcov/index.html

# 兼容 manage.py test（仍可用）
python manage.py test
python manage.py test apps.forum.tests.test_models
```

### 测试环境配置

`settings/dev.py` 通过 `_IS_TEST = 'test' in sys.argv or 'pytest' in sys.modules` 自动检测，兼容两种运行方式：

| 组件 | 生产环境 | 测试环境 | 用途 |
|------|---------|---------|------|
| 数据库 | MySQL 8.0 | SQLite 内存库 | 隔离测试数据 |
| Django cache | Redis（RedisCache） | LocMemCache | 帖子缓存、API 缓存 |
| Redis 直连 | 真实 Redis | fakeredis.FakeRedis() | JWT 黑名单、关注集合、限流计数 |
| 邮件 | SMTP | locmem backend | 不实际发送邮件 |
| 限流 | 正常限流值 | 1000/minute | 测试不触发限流 |
| 密码哈希 | PBKDF2 | MD5 | 加速测试 |

> 双 Redis 模拟机制详见 [测试文档](测试文档.md#5-测试环境配置)。

---

## 首次配置步骤

```bash
# 1. 从 main 创建 dev 分支
git checkout main
git pull origin main
git checkout -b dev
git push origin dev

# 2. 设置本地默认跟踪 dev
git branch --set-upstream-to=origin/dev dev

# 3. 后续开发在 dev 上进行
git checkout dev
```

---

## 注意事项

1. **部署脚本**：`deploy_update.sh` 支持 `--non-interactive`、`--backup-db`、`--post-backup`、`--rollback-to=<commit>` 等参数
2. **Secrets**：共 6 个 GitHub Secret（`SERVER_HOST`、`SERVER_USER`、`SSH_PRIVATE_KEY`、`DEPLOY_PATH`、`SERVERCHAN_KEY`、`WEB_DEPLOY_TOKEN`）
3. **dev 上 CI 失败不阻塞**：只是通知测试挂了，不影响任何环境
4. **PR 可以自己合并**：个人开发时，自己发 PR 自己合并，GitHub 允许这样做
5. **Squash merge 后 dev 的处理**：合并后 GitHub 会提示 "Delete branch"，**不要删 dev**，只删 feature/hotfix 分支
6. **服务器上的 main 分支**：服务器上 checkout 的是 main，部署脚本 `git reset --hard origin/main` 同步到最新
7. **sync-dev 用 force push**：合并到 main 后 dev 会被强制同步到 main，本地 dev 需 `git pull --force` 或 `git reset --hard origin/dev`
8. **CHANGELOG 推到 dev 而非 main**：main 受保护无法直接 push，CHANGELOG 提交到 dev 随下次 PR 进入 main
9. **部署日志 artifact 在 `always()` 条件下执行**：即使部署失败也会保存日志，且 `continue-on-error: true` 避免日志保存失败影响整体流程
10. **覆盖率报告不阻塞 CI**：Ruff 检查设为 `continue-on-error: true`，不阻塞测试和部署
11. **Docker 缓存用 GitHub Cache 存储**：有 10GB 空间限制和 7 天过期，不用担心占满，缓存失效了大不了下次重新构建
12. **路径过滤用 git diff 实现**：不依赖第三方 action，避免 Node.js 版本弃用警告
13. **现方案打 tag 发版（web-deploy.yml）**：push 的 tag 名必须匹配 `web-v*`（如 `web-v1.1.0`），否则不触发；版本号向后递增，不要覆盖旧 tag
14. **`WEB_DEPLOY_TOKEN` 权限**：该 PAT 需具备 repo 内容写权限；若换 PAT，需同时更新这边与 GitHub 的 Secret 值
15. **两套方案共用 CI 检查**：CI Job（backend/frontend/docker）由 `cicd.yml` 维护，改了 CI 逻辑只需改这一份，两套 CD 都继承检查结果
