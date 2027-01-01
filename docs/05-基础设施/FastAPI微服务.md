# 22 FastAPI 微服务

> 本文档介绍 ICube 的 FastAPI 微服务架构、设计原则和各业务模块实现。

## 22.1 设计定位与架构原则

### 22.1.1 为什么用 FastAPI

ICube 的主服务基于 Django + DRF 构建，擅长处理业务逻辑、数据库操作和认证授权。但对于计算密集型场景（如打乱公式生成、AI Agent、魔方求解器），Django 的同步模式在高并发下存在瓶颈。

FastAPI 微服务的引入解决了以下问题：

- **计算密集型服务**：打乱公式、AI Agent、求解器等纯计算任务，用异步框架处理更高效
- **性能优势**：异步 I/O + 高并发，优于 Django 同步模式，尤其适合 Redis 缓存交互
- **职责单一**：独立部署、独立扩展，不影响主 Django 服务的稳定性
- **技术选型**：Python 原生异步框架，与 Django 共享 JWT/Redis 基础设施，学习成本低

### 22.1.2 与 Django 的关系

FastAPI 并非替代 Django，而是作为补充微服务存在，两者紧密协作：

- **共享基础设施**：同一套 JWT 密钥和算法、同一个 Redis 实例、统一的 `{code, msg, data}` 响应格式
- **职责分工**：Django 负责核心业务（用户/论坛/商城/计时记录等），FastAPI 负责计算型服务
- **前端统一入口**：前端统一通过 `/api/` 前缀访问，Nginx 根据路径路由分发到不同后端
- **黑名单互通**：JWT 黑名单 key 前缀与 Django 对齐（`token_blacklist_`），注销后两边同时失效

### 22.1.3 模块化结构

FastAPI 服务采用按领域拆分的模块化架构：

- `app/common/` — 跨模块共享基础设施（响应封装、异常处理、Redis 客户端、JWT 认证、中间件）
- 业务按领域拆分独立 app 目录（当前已实现 `scramble`，预留 `agent`、`solver` 等扩展位）
- 新增/删除功能仅需操作对应目录并在 [main.py](file:///e:/BH/PyStudy/ICube/cube_fastapi/main.py#L99-L101) 注册路由

```
cube_fastapi/
├── main.py              # 应用入口，注册路由、中间件、异常处理器
├── app/
│   ├── config.py        # 配置管理（环境变量读取）
│   ├── common/          # 共享基础设施
│   │   ├── response.py  # 统一响应封装
│   │   ├── exceptions.py# 全局异常处理
│   │   ├── redis_client.py  # Redis 单例客户端
│   │   ├── auth.py      # JWT 认证依赖
│   │   └── middleware.py    # 请求 ID / 访问日志中间件
│   └── scramble/        # 打乱公式业务模块
│       ├── routes.py    # API 路由
│       ├── generator.py # WCA 标准打乱生成器
│       ├── cache.py     # Redis 缓存池
│       └── schemas.py   # Pydantic 响应模型
├── tests/               # pytest 测试
├── requirements.txt
└── Dockerfile
```

## 22.2 共享基础设施（app/common）

### 22.2.1 统一响应格式

与 Django 端的 `APIResponse` 格式完全对齐，前端拦截器无需任何修改。

定义在 [response.py](file:///e:/BH/PyStudy/ICube/cube_fastapi/app/common/response.py)：

```python
{ code, msg, data }
```

- `code=100` 表示成功
- `code=400` 参数错误
- `code=401` 未授权
- `code=403` 权限不足
- `code=404` 资源不存在
- `code=998` 业务错误
- `code=999` 系统错误

提供快捷函数：`success()`、`bad_request()`、`unauthorized()`、`forbidden()`、`not_found()`、`server_error()`、`business_error()`。

### 22.2.2 异常处理

全局异常处理器定义在 [exceptions.py](file:///e:/BH/PyStudy/ICube/cube_fastapi/app/common/exceptions.py)，在 [main.py](file:///e:/BH/PyStudy/ICube/cube_fastapi/main.py#L68-L71) 中注册：

| 异常类型 | 处理函数 | code | HTTP 状态码 | 说明 |
| --- | --- | --- | --- | --- |
| `BusinessError` | `business_error_handler` | 998 | 400 | 业务逻辑异常（客户端问题） |
| `RequestValidationError` | `validation_error_handler` | 998 | 400 | 请求参数校验错误，格式化字段错误信息 |
| `Exception`（兜底） | `general_exception_handler` | 999 | 500 | 未捕获异常，不暴露内部细节 |

`BusinessError` 为自定义异常类，支持自定义 `code` 和 `message`，业务代码中直接 `raise BusinessError("错误信息")` 即可。

### 22.2.3 Redis 客户端

Redis 连接采用单例模式，定义在 [redis_client.py](file:///e:/BH/PyStudy/ICube/cube_fastapi/app/common/redis_client.py)：

- 使用 `redis.asyncio` 异步客户端
- 所有模块共享同一个连接池，避免重复创建
- 配置从环境变量读取（`FASTAPI_REDIS_HOST` / `PORT` / `DB`）
- 连接超时和读写超时均为 3 秒，超时不重试，快速失败
- 应用关闭时通过 `lifespan` 自动关闭连接

获取方式：`RedisClient.get()` 返回全局单例。

### 22.2.4 JWT 认证

JWT 认证模块定义在 [auth.py](file:///e:/BH/PyStudy/ICube/cube_fastapi/app/common/auth.py)，与 Django 共享同一套密钥和算法。

**核心特性**：

- Token 前缀：`Token`（非 Bearer），与 Django 保持一致
- 支持黑名单检查（与 Django 共用 key 格式 `token_blacklist_{jti}`）
- Redis 挂了不影响认证，降级放行

**提供两个 FastAPI 依赖**：

- `get_current_user` — 返回用户 dict 或 `None`，匿名请求不报错，用于公开接口
- `require_auth` — 必须登录，否则返回 401，用于需要认证的接口

用户信息格式：`{"user_id": int, "email": str}`。

### 22.2.5 中间件

中间件定义在 [middleware.py](file:///e:/BH/PyStudy/ICube/cube_fastapi/app/common/middleware.py)，在 [main.py](file:///e:/BH/PyStudy/ICube/cube_fastapi/main.py#L54-L66) 中按顺序注册：

1. **Request ID 中间件**（最外层）：每个请求生成 16 位 hex 唯一 ID，贯穿日志，也可从 `X-Request-ID` 请求头传入
2. **访问日志中间件**：记录请求方法、路径、状态码、耗时（毫秒），使用 loguru 的 `bind` 携带 request_id
3. **CORS 中间件**：允许所有来源（开发环境），生产环境通过 Nginx 控制

注册顺序注意：先注册的在外层，后注册的在内层。Request ID 放在最外层保证所有日志都能获取到 request_id。

## 22.3 打乱公式服务（scramble）

### 22.3.1 API 端点

路由定义在 [routes.py](file:///e:/BH/PyStudy/ICube/cube_fastapi/app/scramble/routes.py)，路由前缀 `/api/scramble`。

| 端点 | 方法 | 参数 | 功能 |
| --- | --- | --- | --- |
| `/generate` | GET | `cube_type`（必填） | 生成单个打乱公式 |
| `/batch` | GET | `cube_type`（必填）、`count`（默认10，最大100） | 批量生成打乱公式 |
| `/health` | GET | - | 健康检查（返回池大小、缓存状态） |

**支持的魔方类型**：`2x2`、`3x3`、`4x4`、`5x5`

**单个生成响应示例**：

```json
{
  "code": 100,
  "msg": "请求成功",
  "data": {
    "cube_type": "3x3",
    "scramble": "R U R' U' ...",
    "scramble_id": "a1b2c3d4e5f67890",
    "from_cache": true
  }
}
```

`scramble_id` 为 16 位 hex，用于唯一标识一条打乱公式（便于记录关联）。

> 注意：打乱公式接口为公开接口，无需登录，游客也能获取。

### 22.3.2 生成器实现

WCA 标准打乱公式生成器定义在 [generator.py](file:///e:/BH/PyStudy/ICube/cube_fastapi/app/scramble/generator.py)。

**算法规则**：

- 不能连续两步是同一个基础面（如 `R R'` 无效）
- 不能出现 A-对-A 模式（如 `R L R` 等价于转两次 R，无效）
- 二阶只用 U/R/F 三个面（WCA 标准）
- 三/四/五阶用 U/D/R/L/F/B 六个面
- 四阶及以上增加宽转（Uw/Dw/Rw/Lw/Fw/Bw）

**各阶步数（WCA 比赛标准）**：

| 类型 | 步数 |
| --- | --- |
| 2x2 | 11 步 |
| 3x3 | 20 步 |
| 4x4 | 40 步 |
| 5x5 | 60 步 |

**转动后缀**：` `（顺时针）、`'`（逆时针）、`2`（180 度）

核心函数：

- `generate_scramble(cube_type, length=None)` — 生成单个打乱公式
- `generate_scramble_batch(cube_type, count)` — 批量生成
- `validate_scramble(scramble, cube_type)` — 验证打乱公式面是否合法

### 22.3.3 缓存策略

打乱公式缓存定义在 [cache.py](file:///e:/BH/PyStudy/ICube/cube_fastapi/app/scramble/cache.py)，使用 Redis List 结构实现预生成池。

**Key 格式**：`scramble:pool:{cube_type}`

**核心方法**：

| 方法 | 说明 |
| --- | --- |
| `get_one(cube_type)` | 从池左侧弹出一个，O(1) |
| `get_batch(cube_type, count)` | 批量弹出 |
| `refill(cube_type, scrambles)` | 从右侧补充，设置 TTL |
| `pool_size(cube_type)` | 获取当前池大小 |

**三级缓存策略**：

1. **启动预热**：应用启动时在 `lifespan` 中预生成各阶 `cache_batch_size`（默认 50）条打乱公式入池
2. **异步补充**：请求时若缓存不足，实时生成返回，同时后台 `asyncio.create_task` 异步补充到 `batch_size` 水平
3. **降级兜底**：Redis 不可用时自动关闭缓存（`settings.cache_enabled = False`），所有请求实时生成，不影响功能

**Redis 不可用自动降级**：启动时如果 Redis 连接失败，会自动将 `cache_enabled` 设为 `False` 并输出警告日志，避免每个请求都尝试连接导致超时。

## 22.4 部署与集成

### 22.4.1 Docker 部署

FastAPI 服务在 [docker-compose.yml](file:///e:/BH/PyStudy/ICube/docker-compose.yml#L180-L204) 中定义：

- 服务名：`fastapi`
- 容器名：`icube_fastapi`
- 端口：内部 8001（不映射到宿主机，通过 Nginx 转发）
- 构建上下文：`./cube_fastapi`
- 依赖：`redis`（`service_started` 条件）
- 网络：`icube_network`

**环境变量**：

| 变量 | 值 | 说明 |
| --- | --- | --- |
| `FASTAPI_ENV` | `prod` | 运行环境 |
| `FASTAPI_REDIS_HOST` | `redis` | Redis 主机 |
| `FASTAPI_REDIS_PORT` | `6379` | Redis 端口 |
| `FASTAPI_REDIS_DB` | `1` | Redis 数据库编号 |
| `FASTAPI_CACHE_ENABLED` | `true` | 是否启用缓存 |
| `FASTAPI_CACHE_BATCH_SIZE` | `50` | 缓存池大小 |
| `FASTAPI_CACHE_TTL` | `3600` | 缓存过期时间（秒） |
| `FASTAPI_JWT_SECRET_KEY` | `${JWT_SECRET_KEY}` | JWT 密钥（与 Django 共用） |
| `FASTAPI_JWT_ALGORITHM` | `HS256` | JWT 算法 |
| `FASTAPI_JWT_AUTH_HEADER_TYPE` | `Token` | Token 前缀 |

**Dockerfile**（[cube_fastapi/Dockerfile](file:///e:/BH/PyStudy/ICube/cube_fastapi/Dockerfile)）使用 `python:3.13-slim` 基础镜像，启动命令为 `uvicorn main:app --host 0.0.0.0 --port 8001`。

> Nginx 服务 `depends_on` 包含 `fastapi`，确保 FastAPI 服务启动后 Nginx 才启动。

### 22.4.2 Nginx 路由

Nginx 配置在 [icube_routes.inc](file:///e:/BH/PyStudy/ICube/nginx/conf.d/icube_routes.inc#L1-L14)：

```nginx
location /api/scramble/ {
    proxy_pass http://fastapi:8001;
    # ... 代理头设置
    proxy_connect_timeout 10s;
    proxy_read_timeout 10s;
}
```

- 路径 `/api/scramble/` 转发到 `fastapi:8001`
- 该 location 块必须置于通用 `/api/` 路由之前以优先匹配
- 连接超时和读取超时均为 10 秒
- 保留 `Host`、`X-Real-IP`、`X-Forwarded-*` 等代理头

### 22.4.3 前端集成与降级

前端 API 封装在 [scramble.js](file:///e:/BH/PyStudy/ICube/cube_front/src/api/scramble.js)：

- `generateScramble(cubeType)` — 生成单个打乱公式
- `generateScrambleBatch(cubeType, count)` — 批量生成

**开发环境代理**：[vite.config.js](file:///e:/BH/PyStudy/ICube/cube_front/vite.config.js#L35-L38) 中同时配置了 `dev` 和 `preview` 的代理：

```js
'/api/scramble': {
  target: 'http://127.0.0.1:8001',
  changeOrigin: true,
},
```

`/api/scramble` 的代理规则必须放在 `/api` 之前以确保优先匹配。

**降级策略**：前端计时器调用 FastAPI 服务失败时，自动降级为本地打乱生成逻辑，服务不可用不影响计时器核心功能。

## 22.5 测试

测试框架：`pytest` + `pytest-asyncio`，测试文件位于 `cube_fastapi/tests/`。

**当前测试覆盖**（[test_scramble.py](file:///e:/BH/PyStudy/ICube/cube_fastapi/tests/test_scramble.py)）：

| 测试用例 | 验证内容 |
| --- | --- |
| `test_3x3_default_length` | 三阶默认生成 20 步 |
| `test_2x2_length` | 二阶生成 11 步 |
| `test_4x4_length` | 四阶生成 40 步 |
| `test_5x5_length` | 五阶生成 60 步 |
| `test_no_consecutive_same_face` | 同一基础面不能连续出现两次 |
| `test_no_opposite_followed_by_same` | A面→对面→A面模式应避免 |
| `test_2x2_only_three_faces` | 二阶只使用 U R F 三个基础面 |
| `test_invalid_cube_type_raises` | 非法魔方类型抛出 ValueError |
| `test_batch_generate` | 批量生成指定数量 |
| `test_validate_scramble_valid` | 合法打乱验证通过 |
| `test_validate_scramble_invalid` | 非法面验证失败 |

运行测试：

```bash
cd cube_fastapi && python -m pytest
```

## 22.6 配置项

所有配置通过环境变量读取，前缀 `FASTAPI_`，定义在 [config.py](file:///e:/BH/PyStudy/ICube/cube_fastapi/app/config.py)。

### Redis 配置

| 环境变量 | 默认值 | 说明 |
| --- | --- | --- |
| `FASTAPI_REDIS_HOST` | `redis` | Redis 主机地址 |
| `FASTAPI_REDIS_PORT` | `6379` | Redis 端口 |
| `FASTAPI_REDIS_DB` | `1` | Redis 数据库编号 |

### 缓存配置

| 环境变量 | 默认值 | 说明 |
| --- | --- | --- |
| `FASTAPI_CACHE_ENABLED` | `true` | 是否启用 Redis 缓存 |
| `FASTAPI_CACHE_BATCH_SIZE` | `50` | 缓存池预热/补充目标数量 |
| `FASTAPI_CACHE_TTL` | `3600` | 缓存过期时间（秒） |

### JWT 配置

| 环境变量 | 默认值 | 说明 |
| --- | --- | --- |
| `FASTAPI_JWT_SECRET_KEY` | `change-me-in-production` | JWT 签名密钥（需与 Django 一致） |
| `FASTAPI_JWT_ALGORITHM` | `HS256` | JWT 签名算法 |
| `FASTAPI_JWT_AUTH_HEADER_TYPE` | `Token` | Authorization 头中的前缀 |
| `FASTAPI_JWT_BLACKLIST_PREFIX` | `token_blacklist_` | 黑名单 key 前缀（需与 Django 一致） |

### 环境配置

| 环境变量 | 默认值 | 说明 |
| --- | --- | --- |
| `FASTAPI_ENV` | `dev` | 运行环境（`dev` / `prod`） |

> 配置管理未使用 `pydantic-settings`，直接从 `os.environ` 读取，目的是减少依赖，保持轻量。

## 22.7 目录结构

```
cube_fastapi/
├── main.py                  # FastAPI 应用入口
├── requirements.txt         # Python 依赖
├── Dockerfile               # Docker 镜像构建
├── app/
│   ├── __init__.py
│   ├── config.py            # 配置管理（环境变量）
│   ├── common/              # 共享基础设施
│   │   ├── __init__.py
│   │   ├── response.py      # 统一响应封装
│   │   ├── exceptions.py    # 全局异常处理器
│   │   ├── redis_client.py  # Redis 单例客户端
│   │   ├── auth.py          # JWT 认证依赖
│   │   └── middleware.py    # 请求 ID / 访问日志中间件
│   └── scramble/            # 打乱公式业务模块
│       ├── __init__.py
│       ├── routes.py        # API 路由
│       ├── generator.py     # WCA 标准打乱生成器
│       ├── cache.py         # Redis 缓存池
│       └── schemas.py       # Pydantic 响应模型
└── tests/                   # 测试目录
    ├── __init__.py
    ├── conftest.py          # pytest 配置
    └── test_scramble.py     # 打乱公式测试
```
