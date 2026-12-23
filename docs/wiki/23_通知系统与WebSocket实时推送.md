# 23 通知系统与 WebSocket 实时推送

> 本文档介绍 ICube 的通知系统架构、WebSocket 实时推送机制、前后端集成方式。
> 后端代码位于 [apps/notifications/](file:///e:/BH/PyStudy/ICube/cube_api/cube_api/apps/notifications/)，前端位于 [stores/notification.js](file:///e:/BH/PyStudy/ICube/cube_front/src/stores/notification.js) 与 [NotificationBell.vue](file:///e:/BH/PyStudy/ICube/cube_front/src/components/NotificationBell.vue)。

## 23.1 系统概述

### 23.1.1 通知类型

通知系统支持以下 13 种类型（5 种社交 + 4 种订单 + 4 种售后），定义于 [models.py](file:///e:/BH/PyStudy/ICube/cube_api/cube_api/apps/notifications/models.py#L35-L49) 的 `TYPE_CHOICES`：

| type 值 | 说明 | target_id 指向 | extra 关键字段 |
| ------- | ---- | -------------- | -------------- |
| `like_post` | 帖子点赞 | post_id | `post_title` |
| `comment_post` | 帖子评论 | post_id | `post_title` |
| `like_comment` | 评论点赞 | comment_id | `comment_preview`、`post_id` |
| `collect_post` | 帖子收藏 | post_id | `post_title` |
| `follow` | 新关注 | 空 | — |
| `order_paid` | 订单已付款 | order_id | `order_no` |
| `order_shipped` | 订单已发货 | order_id | `order_no`、`tracking_no` |
| `order_completed` | 订单已完成 | order_id | `order_no` |
| `order_refunded` | 订单已退款 | order_id | `order_no`、`amount` |
| `after_sale_approved` | 售后已通过 | order_id | `after_sale_no`、`order_no` |
| `after_sale_rejected` | 售后已拒绝 | order_id | `after_sale_no`、`order_no`、`remark` |
| `after_sale_refunded` | 售后退款成功 | order_id | `after_sale_no`、`order_no`、`amount` |
| `after_sale_reshipped` | 换货已重发 | order_id | `after_sale_no`、`order_no`、`tracking_no` |

### 23.1.2 整体架构

通知系统采用 **HTTP API + WebSocket 双通道** 设计：

- **异步创建**：点赞、评论、关注等操作通过 Celery 异步任务生成通知，避免阻塞主流程
- **实时推送**：通知生成后通过 Django Channels 的 Channel Layer（Redis 后端）推送到在线用户
- **未读计数缓存**：使用 Redis 缓存未读通知数（TTL 5 分钟），减少数据库查询压力

```
用户操作 → Celery 任务 → NotificationService.create() → 写入 DB
                                         ↓
                              Channel Layer (Redis db3)
                                         ↓
                              WebSocket Consumer → 前端
```

## 23.2 数据模型

### 23.2.1 Notification 模型

定义于 [models.py](file:///e:/BH/PyStudy/ICube/cube_api/cube_api/apps/notifications/models.py#L25-L75)。

| 字段 | 类型 | 说明 |
| ---- | ---- | ---- |
| `recipient` | FK → User | 接收者，CASCADE 删除，`related_name='notifications'` |
| `type` | CharField(20) | 通知类型，choices 见 23.1.1 |
| `actor` | FK → User | 触发者，可为空（系统通知场景预留），`related_name='sent_notifications'` |
| `target_id` | IntegerField | 目标资源 ID（帖子/评论/订单 ID），根据 type 指向不同模型 |
| `extra` | JSONField | 冗余存储的展示信息（如帖子标题片段），避免列表页联表查询，默认 `{}` |
| `is_read` | BooleanField | 是否已读，默认 `False` |
| `created_at` | DateTimeField | 创建时间，`auto_now_add=True` |

**设计要点**：

- 采用 **GenericRelation 思路**，用 `type + target_id` 区分不同来源，不使用 Django ContentType，性能更优
- `extra` 字段冗余存储展示所需信息（如帖子标题），列表页无需联表查询
- **索引**（[L72-L75](file:///e:/BH/PyStudy/ICube/cube_api/cube_api/apps/notifications/models.py#L72-L75)）：
  - `(recipient, -created_at)`：通知列表按时间倒序查询
  - `(recipient, is_read)`：未读计数和未读列表查询
- 默认排序：`ordering = ['-created_at']`
- 表名：`db_table = 'notifications'`

### 23.2.2 序列化器

[NotificationSerializer](file:///e:/BH/PyStudy/ICube/cube_api/cube_api/apps/notifications/serializers.py#L10-L36) 字段列表：

| 字段 | 来源 | 说明 |
| ---- | ---- | ---- |
| `id` | 模型字段 | 通知 ID |
| `type` | 模型字段 | 通知类型 |
| `actor_id` | 模型字段 | 触发者用户 ID |
| `actor_username` | `actor.username` | 触发者用户名，read_only |
| `actor_avatar_url` | SerializerMethodField | 触发者头像 URL，通过 [build_image_url](file:///e:/BH/PyStudy/ICube/cube_api/cube_api/utils/image_url.py) 生成 |
| `target_id` | 模型字段 | 目标资源 ID |
| `extra` | 模型字段 | 额外信息 JSON |
| `is_read` | 模型字段 | 是否已读 |
| `created_at` | 模型字段 | 创建时间 |

所有字段均为 `read_only`（通知由后端创建，前端只读）。

## 23.3 WebSocket 实时推送

### 23.3.1 Django Channels + Channel Layers

**配置**位于 [dev.py](file:///e:/BH/PyStudy/ICube/cube_api/cube_api/settings/dev.py#L458-L479)：

```python
ASGI_APPLICATION = "cube_api.asgi.application"

CHANNEL_LAYERS = {
    "default": {
        "BACKEND": "channels_redis.core.RedisChannelLayer",
        "CONFIG": {
            "hosts": [os.getenv("REDIS_URL", "redis://127.0.0.1:6379/3")],
        },
    },
}
```

- **Redis db 3**：与缓存（db 1）、Celery broker（db 2）隔离，互不干扰
- **测试环境**：自动切换为 `InMemoryChannelLayer`，不依赖真实 Redis，便于单元测试

**与 Django 集成**见 [asgi.py](file:///e:/BH/PyStudy/ICube/cube_api/cube_api/asgi.py)：

```python
application = ProtocolTypeRouter(
    {
        "http": django_asgi_app,
        "websocket": AuthMiddlewareStack(URLRouter(websocket_urlpatterns)),
    }
)
```

- `ProtocolTypeRouter` 根据协议类型分发：HTTP 走 Django，WebSocket 走 Channels
- `AuthMiddlewareStack` 提供 session 认证能力
- WebSocket 路由由 [notifications/routing.py](file:///e:/BH/PyStudy/ICube/cube_api/cube_api/apps/notifications/routing.py) 定义

### 23.3.2 Consumer 设计

[NotificationConsumer](file:///e:/BH/PyStudy/ICube/cube_api/cube_api/apps/notifications/consumers.py#L39-L127) 继承自 `AsyncJsonWebsocketConsumer`，全异步实现。

**认证方式**：从 URL query 参数 `token` 中解析 JWT AccessToken 获取用户，与 HTTP 认证保持一致地校验签名、过期时间、Redis 黑名单（登出后立即失效）和用户 `is_active` 状态。

认证失败时**先 accept 再以 4001 关闭**：握手阶段直接 close 会被 ASGI 服务器转成 HTTP 403，客户端只能看到 1006，拿不到明确关闭码。

**连接流程**：

```
connect()
  ├─ 从 query token 解析用户（_get_user_from_query_token）
  ├─ 校验签名 / 过期时间 / 黑名单 / is_active
  ├─ 未通过 → accept() 后 close(code=4001)
  ├─ 构造 group_name = f"user_{user_id}_notifications"
  ├─ channel_layer.group_add(group_name, channel_name)
  └─ accept()
```

**关闭码约定**：

| 关闭码 | 含义 |
| ------ | ---- |
| 4000 | 连接建立过程异常 |
| 4001 | 认证失败（token 无效 / 过期 / 进入黑名单 / 用户被禁用） |
| 4002 | 服务端主动断开（登出时通过 channel layer 发送 `force_disconnect`） |

**登出主动断开**：`logout` 接口在拉黑 token 后，向 `user_{user_id}_notifications` 分组发送 `force_disconnect` 消息，Consumer 收到后以 4002 关闭连接，不依赖前端主动关闭。

**分组命名规则**：`user_{user_id}_notifications`，每个用户一个独立的 channel group。

**断开连接**：调用 `group_discard` 从分组中移除，清理资源。

**心跳保活**：客户端发送 `{"type": "ping"}`，服务端响应 `{"type": "pong"}`，用于检测连接存活状态。

### 23.3.3 消息格式

**推送格式**（服务端 → 客户端）：

```json
{
  "type": "notification",
  "data": {
    "id": 1,
    "type": "like_post",
    "actor_id": 2,
    "actor_username": "user1",
    "actor_avatar_url": "/media/avatars/xxx.jpg",
    "target_id": 100,
    "extra": {"post_title": "..."},
    "is_read": false,
    "created_at": "2026-12-05T12:00:00Z"
  }
}
```

`data` 字段即 `NotificationSerializer` 的序列化结果。

**心跳格式**：

```json
// 客户端 → 服务端
{"type": "ping"}

// 服务端 → 客户端
{"type": "pong"}
```

## 23.4 通知服务层

[NotificationService](file:///e:/BH/PyStudy/ICube/cube_api/cube_api/apps/notifications/services.py#L14-L119) 封装了通知的核心业务逻辑。

### 23.4.1 创建通知

`NotificationService.create()` ([L21-L51](file:///e:/BH/PyStudy/ICube/cube_api/cube_api/apps/notifications/services.py#L21-L51))：

- **自己操作不给自己发通知**：若 `actor_id == recipient_id`，直接返回 `None`，避免自己点赞自己的帖子还收到通知
- 创建通知后调用 `_clear_unread_cache()` 清除未读计数缓存，确保下次查询时重新计算

### 23.4.2 异步创建任务

[send_notification_task](file:///e:/BH/PyStudy/ICube/cube_api/cube_api/apps/notifications/tasks.py#L16-L45) 是 Celery 异步任务，由点赞、评论、关注等操作触发。

> 商城订单/售后通知由 `apps/shop/services.py` 中的 `_notify()` 与各售后处理函数直接调用 `NotificationService.create()` 同步创建（在事务内完成），不走 `send_notification_task`；通知类型与 extra 字段见 23.1.1。

**执行流程**：

```
send_notification_task()
  ├─ 调用 NotificationService.create() 创建通知（写入 DB）
  ├─ 若创建成功 → 调用 _push_notification() 推送
  └─ 异常捕获，失败仅记录日志不影响主流程
```

**`_push_notification()`** ([L48-L77](file:///e:/BH/PyStudy/ICube/cube_api/cube_api/apps/notifications/tasks.py#L48-L77)) 的关键点：

- Celery 任务运行在**同步上下文**中，而 `channel_layer.group_send` 是异步 API
- 解决方式：创建新的事件循环 `asyncio.new_event_loop()`，用 `loop.run_until_complete()` 执行异步调用
- 序列化通知数据后发送到对应用户的 channel group
- 推送失败仅记录 warning 日志，不影响通知本身的持久化

### 23.4.3 未读计数

`NotificationService.get_unread_count()` ([L53-L68](file:///e:/BH/PyStudy/ICube/cube_api/cube_api/apps/notifications/services.py#L53-L68))：

- 缓存 key：`notifications:unread_count:{user_id}`
- **TTL：300 秒（5 分钟）**
- 策略：优先读缓存 → 缓存未命中查库 → 查库结果回写缓存
- 创建通知、标记已读、全部标记已读时均会清除缓存

### 23.4.4 标记已读

**单条标记已读** — `mark_read(user_id, notification_id)` ([L82-L96](file:///e:/BH/PyStudy/ICube/cube_api/cube_api/apps/notifications/services.py#L82-L96))：

- 校验通知属于当前用户，不存在返回 `False`
- 已读状态不重复操作，直接返回 `True`
- 更新后清除未读计数缓存

**全部标记已读** — `mark_all_read(user_id)` ([L70-L80](file:///e:/BH/PyStudy/ICube/cube_api/cube_api/apps/notifications/services.py#L70-L80))：

- 批量 update 所有未读通知，性能更高
- 返回更新的记录数
- 更新后清除未读计数缓存

## 23.5 API 接口

[NotificationViewSet](file:///e:/BH/PyStudy/ICube/cube_api/cube_api/apps/notifications/views.py#L17-L64) 继承自 `GenericViewSet`，所有接口均需登录（`IsAuthenticated`）。

路由通过 [DefaultRouter](file:///e:/BH/PyStudy/ICube/cube_api/cube_api/apps/notifications/urls.py) 注册，完整路径为 `/api/notifications/...`。

| 方法 | 路径 | 动作 | 说明 |
| ---- | ---- | ---- | ---- |
| GET | `/api/notifications/` | list | 通知列表（分页） |
| GET | `/api/notifications/unread_count/` | unread_count | 未读通知数 |
| POST | `/api/notifications/mark_all_read/` | mark_all_read | 全部标记已读 |
| POST | `/api/notifications/{id}/mark_read/` | mark_read | 单条标记已读 |

**列表接口参数**：
- `page`：页码，默认 1
- `page_size`：每页数量，默认 20，最大 50

**列表返回**：业务数据统一包在 `data` 字段内，形如 `{code: 100, msg, data: {items, total, page, page_size}}`。前端读取时必须走 `res.data.items` / `res.data.total`，不可直接读顶层 `items`。

**未读数返回**：`{code: 100, msg, data: {count}}`，前端读取 `res.data.count`。

> 注意：`APIResponse(items=...)` 会把 kwargs 平铺到响应顶层而不生成 `data`，通知接口已统一改为 `APIResponse(data={...})`。新增接口时务必显式传 `data`，否则前端按 `res.data.xxx` 读取会抛 `Cannot read properties of undefined`。

## 23.6 前端集成

### 23.6.1 NotificationBell 铃铛组件

[NotificationBell.vue](file:///e:/BH/PyStudy/ICube/cube_front/src/components/NotificationBell.vue) 位于 Header 导航栏。

**功能**：

- **未读角标**：使用 `el-badge` 显示未读数，超过 99 显示 "99+"，未读数为 0 时隐藏
- **下拉面板**：点击铃铛展开通知列表面板（宽度 360px，最大高度 480px）
- **通知列表**：头像 + 用户名 + 动作文本 + 时间，未读项有蓝色背景和红点标记
- **单条点击**：点击单条通知自动标记已读并按类型跳转到对应页面（见下方跳转规则）
- **全部已读**：面板头部有"全部已读"按钮（仅未读数 > 0 时显示）
- **懒加载**：展开面板时才加载通知列表，减少不必要的请求

**通知文本映射**（[getNotificationText L91-L113](file:///e:/BH/PyStudy/ICube/cube_front/src/components/NotificationBell.vue#L91-L113)）：

| type | 展示文本 |
| ---- | -------- |
| like_post | 赞了你的帖子 |
| comment_post | 评论了你的帖子 |
| like_comment | 赞了你的评论 |
| collect_post | 收藏了你的帖子 |
| follow | 关注了你 |
| order_paid | 订单 `{order_no}` 已付款 |
| order_shipped | 订单 `{order_no}` 已发货（有运单号时拼接 `运单号 {tracking_no}`） |
| order_completed | 订单 `{order_no}` 已完成 |
| order_refunded | 订单 `{order_no}` 已退款（有金额时拼接 `¥{amount}`） |
| after_sale_approved | 售后单 `{after_sale_no}` 已通过审核 |
| after_sale_rejected | 售后单 `{after_sale_no}` 已被拒绝 |
| after_sale_refunded | 售后单 `{after_sale_no}` 退款成功（有金额时拼接 `¥{amount}`） |
| after_sale_reshipped | 售后单 `{after_sale_no}` 已换货重发，运单号 `{tracking_no}` |
| 未知类型 | 有新通知 |

**点击跳转规则**（[getNotificationRoute L118-L144](file:///e:/BH/PyStudy/ICube/cube_front/src/components/NotificationBell.vue#L118-L144)）：

| type 分组 | 跳转路径 | 缺省回退 |
| --------- | -------- | -------- |
| `like_post` / `comment_post` / `collect_post` | `/forum/post/{target_id}` | `/forum` |
| `like_comment` | `/forum/post/{extra.post_id}` | `/forum` |
| `follow` | `/users/{actor_username}` | `/users` |
| `order_paid` / `order_shipped` / `order_completed` / `order_refunded` | `/shop/order/{extra.order_no}` | `/profiles/orders` |
| `after_sale_approved` / `after_sale_rejected` / `after_sale_refunded` / `after_sale_reshipped` | `/profiles/after-sales/{extra.after_sale_no}` | `/profiles/after-sales` |

**时间格式化**：支持"刚刚"、"X 分钟前"、"X 小时前"、"X 天前"，超过 7 天显示日期。

### 23.6.2 notification store (Pinia)

[useNotificationStore](file:///e:/BH/PyStudy/ICube/cube_front/src/stores/notification.js) 是通知模块的状态管理中心。

**状态**：

| 状态 | 类型 | 说明 |
| ---- | ---- | ---- |
| `unreadCount` | number | 未读通知数 |
| `list` | array | 通知列表 |
| `total` | number | 列表总条数 |
| `loading` | boolean | 是否正在加载 |
| `wsConnected` | boolean | WebSocket 连接状态 |

**方法**：

| 方法 | 说明 |
| ---- | ---- |
| `connect()` | 建立 WebSocket 连接（自动读取最新 token） |
| `refreshConnection()` | token 刷新后断开旧连接并用新 token 重连 |
| `disconnect()` | 断开连接并清理定时器 |
| `fetchUnreadCount()` | 拉取未读通知数 |
| `fetchList(params)` | 加载通知列表 |
| `markRead(id)` | 标记单条通知已读（乐观更新本地状态） |
| `markAllAsRead()` | 标记全部已读（乐观更新本地状态） |

**设计特点**：

- 登录后自动调用 `connect()`，退出登录调用 `disconnect()`
- 收到新通知时自动 `unreadCount + 1` 并 `unshift` 到列表头部
- 标记已读操作乐观更新本地状态，无需重新拉取
- 每次建连递增 `connectionId`，旧连接迟到的 `onopen`/`onmessage`/`onclose` 因代号不匹配被忽略，避免刷新后重连时旧回调误停新连接心跳

### 23.6.3 WebSocket 连接管理

**连接 URL**：

```
ws(s)://host/ws/notifications/?token={jwt_access_token}
```

- 自动根据当前页面协议切换 `ws://` / `wss://`
- Token 通过 query 参数传递（见 [getWsUrl()](file:///e:/BH/PyStudy/ICube/cube_front/src/stores/notification.js#L46-L50)）

**建连前的 Token 校验**：

- 解析 AccessToken 的 `exp`，若已过期则不直接建连
- 改为调用一次 `fetchUnreadCount()` 触发统一的 401 刷新流程，刷新成功后响应拦截器调用 `refreshConnection()` 用新 token 重连
- 避免拿过期 token 反复建连被服务端 4001 拒绝

**收到 4001 关闭码**：

- 先调用 `fetchUnreadCount()` 走一次 HTTP 鉴权
- token 过期 → 自动刷新并重连；token 被拉黑 → 刷新失败，由拦截器清登录态并断开

**自动重连（指数退避）**：

- 初始延迟：1000ms
- 每次失败延迟翻倍：1s → 2s → 4s → 8s → ...
- 最大延迟：30000ms（30 秒）
- 连接成功后重置延迟为初始值
- 实现见 [scheduleReconnect()](file:///e:/BH/PyStudy/ICube/cube_front/src/stores/notification.js#L189-L197)

**心跳保活**：

- 每 30 秒发送一次 `ping`
- 连接断开时停止心跳
- 实现见 [startHeartbeat()](file:///e:/BH/PyStudy/ICube/cube_front/src/stores/notification.js#L166-L173)

## 23.7 部署与配置

### 23.7.1 Nginx WebSocket 代理

Nginx 配置位于 [icube_routes.inc](file:///e:/BH/PyStudy/ICube/nginx/conf.d/icube_routes.inc#L17-L36)。

`/ws/` 路径反向代理到 `api:8000`，关键配置：

```nginx
location /ws/ {
    proxy_pass http://api:8000;

    # WebSocket 升级头
    proxy_http_version 1.1;
    proxy_set_header Upgrade $http_upgrade;
    proxy_set_header Connection "upgrade";

    # 长连接超时
    proxy_connect_timeout 60s;
    proxy_read_timeout 3600s;
    proxy_send_timeout 3600s;
}
```

- **Upgrade / Connection 头**：将 HTTP 连接升级为 WebSocket 协议
- **长连接超时 3600s**：WebSocket 是长连接，`proxy_read_timeout` 需设置足够大，否则 Nginx 会在无数据传输时主动断开。配合前端 30 秒心跳，确保连接不会因空闲被切断

### 23.7.2 Channel Layer Redis 配置

生产环境使用 Redis 作为 Channel Layer 后端，配置见 [dev.py](file:///e:/BH/PyStudy/ICube/cube_api/cube_api/settings/dev.py#L463-L471)：

| 用途 | Redis db |
| ---- | -------- |
| 缓存（cache） | 1 |
| Celery broker | 2 |
| Channel Layer | **3** |

各功能使用独立的 Redis db，互不干扰，便于问题排查和资源隔离。

### 23.7.3 ASGI 部署

Django 项目通过 ASGI 方式部署，同时支持 HTTP 和 WebSocket：

- **入口**：[asgi.py](file:///e:/BH/PyStudy/ICube/cube_api/cube_api/asgi.py) 中的 `application` 对象
- **协议路由**：`ProtocolTypeRouter` 将 HTTP 和 WebSocket 分别路由到对应的处理器
- **容器部署**：api 服务（[docker-compose.yml](file:///e:/BH/PyStudy/ICube/docker-compose.yml#L65-L116)）使用 Gunicorn + Uvicorn worker 运行 ASGI 应用，可同时处理 HTTP 请求和 WebSocket 连接

> 注意：WebSocket 连接的性能与 worker 数量和类型相关。高并发场景下建议使用 Uvicorn 单独部署或增加 worker 数量。

## 23.8 目录结构

`apps/notifications/` 完整目录树：

```
notifications/
├── __init__.py
├── models.py          # Notification 数据模型
├── serializers.py     # NotificationSerializer
├── services.py        # NotificationService（创建/查询/标记已读/未读缓存）
├── views.py           # NotificationViewSet（列表/未读数/标记已读）
├── urls.py            # DRF DefaultRouter 注册
├── consumers.py       # NotificationConsumer（WebSocket）
├── routing.py         # WebSocket 路由
├── tasks.py           # send_notification_task（Celery 异步任务）
├── migrations/
│   ├── __init__.py
│   └── 0001_initial.py
└── tests/
    ├── __init__.py
    ├── test_services.py    # 服务层单元测试
    └── test_consumers.py   # Consumer 测试
```
