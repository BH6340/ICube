# 24 Celery 异步任务系统

> 本文档介绍 ICube 的 Celery 异步任务系统架构、配置、现有任务清单和部署方式。
>
> 入口文件：[celery.py](file:///e:/BH/PyStudy/ICube/cube_api/cube_api/celery.py)

***

## 24.1 概述

### 24.1.1 为什么引入 Celery

ICube 引入 Celery 主要解决以下问题：

- **异步处理耗时操作，不阻塞用户请求**：邮件发送、图片压缩处理等 I/O 密集型操作放到后台执行，接口立即返回
- **支持定时任务**：如每 5 分钟将 Redis 缓存的帖子浏览量批量同步到数据库
- **失败自动重试**：网络抖动等临时故障可自动重试，提升系统鲁棒性
- **水平扩展 worker**：任务量大时可通过增加 worker 实例或并发数横向扩展

### 24.1.2 架构组成

| 组件 | 作用 | 实现 |
| --- | --- | --- |
| **Broker** | 任务队列，存储待执行任务 | Redis（db 2），与缓存（db 0/1）和 Channel Layer（db 3）隔离 |
| **Worker** | 执行任务的进程 | `celery worker`，并发数 2 |
| **Beat** | 定时任务调度器 | `celery beat`，按 `CELERY_BEAT_SCHEDULE` 周期触发任务 |
| **结果后端** | 存储任务执行结果 | 未配置（`None`），所有任务不需要获取返回值 |

### 24.1.3 与 Django 集成

Celery 入口在 [celery.py](file:///e:/BH/PyStudy/ICube/cube_api/cube_api/celery.py)：

```python
import os
from celery import Celery

os.environ.setdefault("DJANGO_SETTINGS_MODULE", "cube_api.settings.dev")

app = Celery("cube_api")

# 从 Django settings 读取以 CELERY_ 开头的配置
app.config_from_object("django.conf:settings", namespace="CELERY")

# 自动发现各 app 的 tasks.py
app.autodiscover_tasks()
```

集成要点：

1. 通过 `DJANGO_SETTINGS_MODULE` 环境变量指定 Django 配置模块（生产环境通过容器环境变量覆盖为 `prod`）
2. `config_from_object` + `namespace="CELERY"`：统一从 Django settings 读取配置，避免多配置源
3. `autodiscover_tasks()`：自动扫描各 app 下的 `tasks.py`，新 app 新增任务无需手动注册

***

## 24.2 配置

### 24.2.1 核心配置

开发环境配置见 [dev.py](file:///e:/BH/PyStudy/ICube/cube_api/cube_api/settings/dev.py#L442-L490)，生产环境见 [prod.py](file:///e:/BH/PyStudy/ICube/cube_api/cube_api/settings/prod.py#L115-L132)。

| 配置项 | 值 | 说明 |
| --- | --- | --- |
| `CELERY_BROKER_URL` | `redis://127.0.0.1:6379/2`（dev）<br>`redis://redis:6379/2`（prod） | Broker 使用 Redis db 2，与缓存和 Channel Layer 隔离 |
| `CELERY_RESULT_BACKEND` | `None` | 不配置结果后端，任务不需要获取返回值 |
| `CELERY_TASK_SERIALIZER` | `"json"` | 任务参数序列化为 JSON |
| `CELERY_ACCEPT_CONTENT` | `["json"]` | 只接受 JSON 格式任务（安全，禁用 pickle） |
| `CELERY_RESULT_SERIALIZER` | `"json"` | 结果序列化为 JSON（虽未启用结果后端，但配置一致） |
| `CELERY_TIMEZONE` | `TIME_ZONE`（`Asia/Shanghai`） | 时区与 Django 保持一致 |

### 24.2.2 测试环境特殊配置

测试环境（`_IS_TEST = True`）在 [dev.py](file:///e:/BH/PyStudy/ICube/cube_api/cube_api/settings/dev.py#L494-L497) 中开启 eager 模式：

```python
if _IS_TEST:
    CELERY_TASK_ALWAYS_EAGER = True
    CELERY_TASK_EAGER_PROPAGATES = True
    CELERY_BROKER_URL = "memory://"
```

| 配置 | 作用 |
| --- | --- |
| `CELERY_TASK_ALWAYS_EAGER = True` | 任务同步执行（在调用者进程中立即执行），不依赖 Broker |
| `CELERY_TASK_EAGER_PROPAGATES = True` | 任务异常直接抛出，方便单元测试断言 |
| `CELERY_BROKER_URL = "memory://"` | 使用内存传输，完全不依赖 Redis |

同时测试环境还使用 `fakeredis` Mock Redis（[requirements.txt](file:///e:/BH/PyStudy/ICube/cube_api/requirements.txt#L21)），确保测试不依赖外部服务。

### 24.2.3 定时任务调度（CELERY_BEAT_SCHEDULE）

当前调度配置见 [dev.py](/code/cube_api/cube_api/settings/dev.py)（prod.py 继承）：

| 任务名 | 任务函数 | 周期 | 说明 |
| --- | --- | --- | --- |
| `sync-post-views-every-5-minutes` | `apps.forum.tasks.sync_all_post_views` | 300 秒 | 将 Redis 帖子浏览量增量批量写入数据库 |
| `auto-ship-orders-every-minute` | `apps.shop.tasks.auto_ship_orders` | 60 秒 | 扫描支付超时订单自动发货 |
| `auto-confirm-receipt-every-hour` | `apps.shop.tasks.auto_confirm_receipt` | 3600 秒 | 扫描到期已发货订单自动确认收货 |
| `reconcile-payments-every-10-minutes` | `apps.shop.tasks.reconcile_payments` | 600 秒 | 支付对账补偿漏回调/漏同步订单 |

配置在 [dev.py](file:///e:/BH/PyStudy/ICube/cube_api/cube_api/settings/dev.py#L495-L513)：

```python
CELERY_BEAT_SCHEDULE = {
    "sync-post-views-every-5-minutes": {
        "task": "apps.forum.tasks.sync_all_post_views",
        "schedule": 300,
    },
    "auto-ship-orders-every-minute": {
        "task": "apps.shop.tasks.auto_ship_orders",
        "schedule": 60,
    },
    "auto-confirm-receipt-every-hour": {
        "task": "apps.shop.tasks.auto_confirm_receipt",
        "schedule": 3600,
    },
    "reconcile-payments-every-10-minutes": {
        "task": "apps.shop.tasks.reconcile_payments",
        "schedule": 600,
    },
}
```

生产环境的 `prod.py` 未单独定义 `CELERY_BEAT_SCHEDULE`，继承自 `dev.py`。

### 24.2.4 其他配置

```python
CELERY_WORKER_ENABLE_MINGLE = False
```

**为什么禁用 mingle**（[dev.py L481-482](file:///e:/BH/PyStudy/ICube/cube_api/cube_api/settings/dev.py#L481-L482) / [prod.py L131-132](file:///e:/BH/PyStudy/ICube/cube_api/cube_api/settings/prod.py#L131-L132)）：

- 单 worker 场景下不需要 worker 间的 mingle 同步
- kombu 5.4.x 在 Redis 7.x 下存在 Lua 脚本兼容问题，禁用 mingle 可避免该问题

### 24.2.5 依赖版本

Celery 及相关依赖版本见 [requirements.txt](file:///e:/BH/PyStudy/ICube/cube_api/requirements.txt)：

| 包 | 版本 | 用途 |
| --- | --- | --- |
| `celery` | 5.4.0 | Celery 核心 |
| `redis` | 7.4.0 | Redis Python 客户端（Celery Broker + Django Cache） |
| `django-redis` | 6.0.0 | Django Redis 缓存后端 |
| `fakeredis` | 2.28.0 | 测试环境 Mock Redis |

***

## 24.3 现有任务清单

### 24.3.1 accounts — 验证码邮件异步发送

**任务函数**：`send_verification_email_task`
**文件**：[accounts/tasks.py](file:///e:/BH/PyStudy/ICube/cube_api/cube_api/apps/accounts/tasks.py)

```python
@shared_task(bind=True, max_retries=3, default_retry_delay=60)
def send_verification_email_task(self, email, code, action):
```

**配置**：

| 参数 | 值 | 说明 |
| --- | --- | --- |
| `bind=True` | - | 任务绑定到实例，可通过 `self` 访问重试信息 |
| `max_retries` | 3 | 最多重试 3 次 |
| `default_retry_delay` | 60 秒 | 重试间隔 60 秒（指数退避由 Celery 控制） |

**使用场景**：

| action | 邮件主题 | 触发时机 |
| --- | --- | --- |
| `register` | ICube 注册验证码 | 用户注册 |
| `login` | ICube 登录验证码 | 邮箱登录 |
| `reset` | ICube 重置密码验证码 | 重置密码 |

**调用位置**：[accounts/services.py L365-368](file:///e:/BH/PyStudy/ICube/cube_api/cube_api/apps/accounts/services.py#L365-L368)

```python
send_verification_email_task.delay(email, code, action)
```

验证码已先存入 Redis，接口立即返回，邮件在后台异步发送。

### 24.3.2 forum — 帖子图片异步处理

**任务函数**：`process_post_image_task`
**文件**：[forum/tasks.py](file:///e:/BH/PyStudy/ICube/cube_api/cube_api/apps/forum/tasks.py#L35-L91)

```python
@shared_task(bind=True, max_retries=2)
def process_post_image_task(self, image_id, crop_square=False):
```

**配置**：

| 参数 | 值 | 说明 |
| --- | --- | --- |
| `bind=True` | - | 任务绑定到实例 |
| `max_retries` | 2 | 最多重试 2 次 |
| 重试间隔 | 60 秒（`countdown=60`） | 手动指定重试倒计时 |

**处理流程**：

1. 根据 `image_id` 查询 `PostImage` 记录，不存在则记录警告并跳过
2. 读取原图文件，调用 `process_image()` 执行：
   - 缩放（最大 1200x1200）
   - 质量压缩（85%）
   - 可选 1:1 正方形裁剪（`crop_square` 参数）
   - WebP 格式转换
3. 删除旧文件，保存新文件（`_compressed.webp` 后缀）

**调用位置**：[forum/views.py L449-452](file:///e:/BH/PyStudy/ICube/cube_api/cube_api/apps/forum/views.py#L449-L452)

```python
process_post_image_task.delay(post_image.id, crop_square=crop_square)
```

上传接口先存原图立即返回，后台异步处理图片，不阻塞用户请求。

### 24.3.3 forum — 浏览量定时同步

**任务函数**：`sync_all_post_views`
**文件**：[forum/tasks.py](file:///e:/BH/PyStudy/ICube/cube_api/cube_api/apps/forum/tasks.py#L19-L32)

```python
@shared_task
def sync_all_post_views():
```

**功能**：将 Redis 中缓存的帖子浏览量增量批量写入数据库，避免每次浏览都写库造成性能压力。

**调度方式**：定时任务，由 Celery Beat 每 5 分钟触发一次（见 [24.2.3](#2423-定时任务调度celery_beat_schedule)）。

**实现**：调用 `PostCacheService.sync_all_views()` 完成批量同步，返回成功同步的帖子数量。

### 24.3.4 shop — 订单超时取消与履约定时任务

**文件**：[shop/tasks.py](file:///e:/BH/PyStudy/ICube/cube_api/cube_api/apps/shop/tasks.py)

包含以下 4 个任务：

| 任务函数 | 触发方式 | 作用 |
| --- | --- | --- |
| `cancel_expired_order(order_id)` | 延迟任务（`countdown`，L424-L428） | 下单后超时未支付自动取消并回滚库存 |
| `auto_ship_orders()` | Beat 每 60 秒 | 支付超过 `SHOP_AUTO_SHIP_MINUTES` 的订单自动发货 |
| `auto_confirm_receipt()` | Beat 每 3600 秒 | 发货后到达 `auto_confirm_at` 的订单自动确认收货 |
| `reconcile_payments(batch_size=50)` | Beat 每 600 秒 | 查询支付宝交易状态，补偿漏回调/漏同步订单 |

#### cancel_expired_order — 订单超时自动取消

```python
@shared_task(bind=True, max_retries=1)
def cancel_expired_order(self, order_id):
```

**配置**：

| 参数 | 值 | 说明 |
| --- | --- | --- |
| `bind=True` | - | 任务绑定到实例 |
| `max_retries` | 1 | 最多重试 1 次 |
| 重试间隔 | 60 秒（`countdown=60`） | 手动指定重试倒计时 |

**功能**：下单 `SHOP_AUTO_CLOSE_MINUTES` 分钟后检查订单状态，若仍为 `pending` 则自动取消并回滚库存。

**核心逻辑**：

1. 使用 `transaction.atomic()` + `select_for_update()` 保证原子性和并发安全
2. 检查订单状态，非 `pending` 则直接返回（幂等）
3. 将订单状态改为 `cancelled`
4. 遍历订单项，回滚库存和销量（使用 `F` 表达式避免竞态）

**调用位置**：[shop/views.py L424-L428](file:///e:/BH/PyStudy/ICube/cube_api/cube_api/apps/shop/views.py#L424-L428)

```python
transaction.on_commit(
    lambda: cancel_expired_order.apply_async(args=[order.id], countdown=settings.SHOP_AUTO_CLOSE_MINUTES * 60)
)
```

注意使用 `transaction.on_commit` 确保事务提交后再调度任务，避免任务执行时订单尚未写入数据库；延迟时长由 `SHOP_AUTO_CLOSE_MINUTES` 决定（默认 30 分钟）。

#### auto_ship_orders — 自动发货

扫描 `status='paid'` 且 `paid_at <= now - SHOP_AUTO_SHIP_MINUTES` 的订单，逐单调用服务层 `ship_order(order)`，生成 `Shipment` 与物流轨迹并发送 `order_shipped` 通知。单笔失败仅记录日志，不中断其余订单；并发下由服务层行锁与状态判断保证幂等。

#### auto_confirm_receipt — 自动确认收货

扫描 `status='shipped'` 且 `auto_confirm_at <= now` 的订单，逐单调用 `confirm_receipt(order, operator='system')` 完成订单并发送 `order_completed` 通知。服务层幂等，超时未确认订单不会被重复处理。

#### reconcile_payments — 支付对账补偿

扫描 `status='pending'` 且创建超过 `SHOP_RECONCILE_MIN_AGE_MINUTES` 的订单（按创建时间升序，单次最多 `batch_size=50` 单）：

1. 调用 `query_alipay_trade(order_no)` 查询支付宝交易状态
2. `code == '10000'` 且 `trade_status` 为 `TRADE_SUCCESS`/`TRADE_FINISHED` 时继续
3. 校验 `total_amount` 与订单金额一致（`Decimal` 比较），不一致仅记录日志
4. 调用 `mark_paid(order, trade_no=..., amount=..., source='reconcile', raw_data=...)` 幂等补单

单笔查询异常或金额不匹配只记录日志，不影响其余订单；`mark_paid` 幂等保证不会重复入账。

### 24.3.5 notifications — 异步通知生成与推送

**任务函数**：`send_notification_task`
**文件**：[notifications/tasks.py](file:///e:/BH/PyStudy/ICube/cube_api/cube_api/apps/notifications/tasks.py)

```python
@shared_task
def send_notification_task(recipient_id, type, actor_id=None, target_id=None, extra=None):
```

**功能**：异步生成通知记录，并通过 Channel Layer 实时推送给在线用户。

**处理流程**：

1. 调用 `NotificationService.create()` 创建通知记录
2. 若创建成功，调用 `_push_notification()` 通过 WebSocket 推送
3. `_push_notification()` 在 Celery 同步上下文中创建新事件循环，执行 `channel_layer.group_send()` 异步调用

**触发场景**（均在 [forum/views.py](file:///e:/BH/PyStudy/ICube/cube_api/cube_api/apps/forum/views.py) 中）：

| 场景 | 通知类型 | 位置 |
| --- | --- | --- |
| 点赞帖子 | `like_post` | [L263](file:///e:/BH/PyStudy/ICube/cube_api/cube_api/apps/forum/views.py#L263-L267) |
| 收藏帖子 | `collect_post` | [L294](file:///e:/BH/PyStudy/ICube/cube_api/cube_api/apps/forum/views.py#L294-L298) |
| 评论帖子 | `comment_post` | [L530](file:///e:/BH/PyStudy/ICube/cube_api/cube_api/apps/forum/views.py#L530-L534) |
| 点赞评论 | `like_comment` | [L593](file:///e:/BH/PyStudy/ICube/cube_api/cube_api/apps/forum/views.py#L593-L597) |

***

## 24.4 任务设计规范

### 24.4.1 异步任务 vs 定时任务

| 类型 | 触发方式 | 典型场景 | 调度器 |
| --- | --- | --- | --- |
| **异步任务** | 用户操作触发，立即执行 | 邮件发送、图片处理、通知生成 | 直接 `.delay()` 或 `.apply_async()` |
| **定时任务** | 按 schedule 周期执行 | 浏览量同步、数据清理 | Celery Beat + `CELERY_BEAT_SCHEDULE` |
| **延迟任务** | 指定时间后执行 | 订单超时取消 | `.apply_async(countdown=...)` |

### 24.4.2 重试策略

项目中所有需要重试的任务遵循以下模式：

```python
@shared_task(bind=True, max_retries=N)
def some_task(self, ...):
    try:
        # 业务逻辑
        ...
    except Exception as exc:
        logger.error(...)
        if self.request.retries < self.max_retries:
            raise self.retry(exc=exc, countdown=60) from exc
        return False  # 或其他失败处理
```

**重试设计要点**：

- 使用 `bind=True` 让任务绑定到实例，通过 `self.retry()` 手动重试
- `max_retries` 控制最大重试次数，避免无限重试
- `countdown` 指定重试间隔（秒）
- 重试前记录日志，包含当前重试次数
- 超过最大重试次数后返回 `False` 或记录失败，不抛出异常（避免任务一直卡在队列中）

**重试次数对比**：

| 任务 | max_retries | 重试间隔 | 原因 |
| --- | --- | --- | --- |
| `send_verification_email_task` | 3 | 60s（`default_retry_delay`） | 邮件服务可能临时不可用，多重试几次 |
| `process_post_image_task` | 2 | 60s（`countdown`） | 图片处理失败多为临时 I/O 问题 |
| `cancel_expired_order` | 1 | 60s（`countdown`） | 订单取消是关键操作，但也不能无限重试 |
| `auto_ship_orders` / `auto_confirm_receipt` / `reconcile_payments` | 0 | — | 周期扫描任务，下一轮调度自然重试，单笔失败不影响其他订单 |

### 24.4.3 幂等性考虑

所有任务在设计时都考虑了幂等性，确保重复执行不会产生副作用：

| 任务 | 幂等保证 |
| --- | --- |
| `cancel_expired_order` | 先检查订单状态，非 `pending` 直接返回 `False`；已取消或已支付的订单不会重复操作 |
| `auto_ship_orders` | 仅筛选 `paid` 且超时订单，服务层 `ship_order` 行锁 + 状态判断 |
| `auto_confirm_receipt` | 仅筛选 `shipped` 且到期订单，服务层 `confirm_receipt` 幂等 |
| `reconcile_payments` | 仅筛选 `pending` 订单，`mark_paid` 幂等、金额校验，重复执行不会重复入账 |
| `process_post_image_task` | 图片记录不存在则跳过（`PostImage.DoesNotExist` 时记录警告并返回） |
| `send_verification_email_task` | 验证码有过期时间，重复发送不会影响业务正确性（验证码以 Redis 中最新的为准） |
| `sync_all_post_views` | 每次同步时计算增量，重复同步不会重复累加 |

***

## 24.5 部署

### 24.5.1 docker-compose 服务

Celery 在 [docker-compose.yml](file:///e:/BH/PyStudy/ICube/docker-compose.yml) 中定义了两个服务，与 `api` 服务共用同一套代码镜像（基于 `cube_api/Dockerfile`）。

#### celery_worker

```yaml
celery_worker:
  build:
    context: ./cube_api
    dockerfile: Dockerfile
  container_name: icube_celery_worker
  restart: always
  command: celery -A cube_api worker --loglevel=info --concurrency=2
  environment:
    - TZ=Asia/Shanghai
    - DJANGO_SETTINGS_MODULE=cube_api.settings.prod
    - CELERY_BROKER_URL=redis://redis:6379/2
    # ... 数据库、邮件等配置
  volumes:
    - ./cube_api/media:/app/media
    - ./cube_api/cube_api/apps/shop/keys:/app/cube_api/apps/shop/keys:ro
  depends_on:
    db:
      condition: service_healthy
    redis:
      condition: service_started
  networks:
    - icube_network
```

**要点**：

- 启动命令：`celery -A cube_api worker --loglevel=info --concurrency=2`
- 并发数 2（当前任务量较小，足够使用）
- 挂载 `media` 卷：图片处理任务需要读写媒体文件
- 挂载 `shop/keys` 卷（只读）：支付宝相关任务需要密钥文件
- 依赖 `db`（健康检查）和 `redis`（启动即可）

#### celery_beat

```yaml
celery_beat:
  build:
    context: ./cube_api
    dockerfile: Dockerfile
  container_name: icube_celery_beat
  restart: always
  command: celery -A cube_api beat --loglevel=info
  environment:
    - TZ=Asia/Shanghai
    - DJANGO_SETTINGS_MODULE=cube_api.settings.prod
    - CELERY_BROKER_URL=redis://redis:6379/2
    # ... 数据库配置
  volumes:
    - ./cube_api/media:/app/media
  depends_on:
    db:
      condition: service_healthy
    redis:
      condition: service_started
  networks:
    - icube_network
```

**要点**：

- 启动命令：`celery -A cube_api beat --loglevel=info`
- Beat 只负责调度，不执行任务（任务由 worker 执行）
- 生产环境 **只能运行一个 Beat 实例**，否则会导致定时任务重复触发

**镜像构建**：两个服务共用 [cube_api/Dockerfile](file:///e:/BH/PyStudy/ICube/cube_api/Dockerfile) 的多阶段构建产物：

1. **builder 阶段**：编译 mysqlclient 等含原生扩展的 Python 依赖为 wheel
2. **runtime 阶段**：只保留 Python、运行时动态库、项目代码和已安装依赖
3. 运行时通过 `command` 覆盖默认的 `daphne` 启动命令，改为启动 celery worker 或 beat

### 24.5.2 日志与监控

**日志**：

- 所有任务使用 `loguru` 记录日志（与 Django 一致）
- 日志输出到容器标准输出，可通过 `docker compose logs` 查看

**常用日志查看命令**：

```bash
# 查看 worker 日志（实时跟随）
docker compose logs -f celery_worker

# 查看 beat 日志
docker compose logs -f celery_beat

# 查看最近 100 行 worker 日志
docker compose logs --tail 100 celery_worker
```

### 24.5.3 扩容

当前配置为单 worker 实例、并发数 2。如果任务量增长，可通过以下方式扩容：

| 方式 | 操作 | 适用场景 |
| --- | --- | --- |
| **增加并发数** | 修改 `--concurrency` 参数（如改为 4） | 任务以 I/O 密集型为主 |
| **多 worker 实例** | `docker compose up -d --scale celery_worker=N` | 任务量大、需要水平扩展 |
| **任务路由** | 按任务类型分配到不同队列，各自独立 worker | 不同类型任务优先级差异大 |

> 注意：扩容 worker 时 Beat 仍只能有一个实例。

***

## 24.6 目录结构

```
cube_api/cube_api/
├── celery.py                  # Celery 入口，app 实例定义
├── settings/
│   ├── dev.py                 # 开发环境 Celery 配置（含 BEAT_SCHEDULE 和测试 eager 模式）
│   └── prod.py                # 生产环境 Celery 配置
└── apps/
    ├── accounts/
    │   └── tasks.py           # 验证码邮件发送任务
    ├── forum/
    │   └── tasks.py           # 帖子图片处理 + 浏览量同步任务
    ├── shop/
    │   └── tasks.py           # 订单超时取消任务
    └── notifications/
        └── tasks.py           # 通知生成与推送任务
```

**新增任务的方式**：

1. 在对应 app 的 `tasks.py` 中定义 `@shared_task` 装饰的函数
2. `autodiscover_tasks()` 会自动发现，无需手动注册
3. 在业务代码中通过 `from apps.xxx.tasks import xxx_task` 导入后调用 `.delay()` 或 `.apply_async()`
