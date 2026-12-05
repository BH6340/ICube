## 12. timer 模块

### 12.1 模块职责

用户魔方还原计时记录的 CRUD 与统计/趋势分析，以及智能魔方设备管理，**单用户隔离查询**。

### 12.2 数据模型（[models.py](/code/cube_api/cube_api/apps/timer/models.py)）

#### SmartCubeDevice（[L21-L68](/code/cube_api/cube_api/apps/timer/models.py#L21-L68)）

存储用户连接过的智能魔方设备信息，便于下次自动连接。

| 字段 | 类型 | 约束 |
| --- | --- | --- |
| user | FK→User | CASCADE, related_name='smart_cube_devices' |
| mac_address | CharField(20) | MAC 地址 |
| name | CharField(50) | 设备名称，blank |
| last_connected_at | DateTimeField | 最后连接时间，nullable |
| is_active | BooleanField | 是否启用，默认 True |
| created_at | DateTimeField | auto_now_add |

唯一约束：`user + mac_address`（`unique_user_mac`），同一用户同一设备只存一条记录。

#### TimerRecord（[L70-L170](/code/cube_api/cube_api/apps/timer/models.py#L70-L170)）

| 字段 | 类型 | 约束 |
| --- | --- | --- |
| user | FK→User | CASCADE, related_name='timer_records' |
| cube_type | CharField(10) | choices: 2x2/3x3/4x4/5x5/other，默认 3x3 |
| method | CharField(20) | choices: layer/cfop/roux/zbll/other，默认 layer |
| timing_mode | CharField(10) | choices: manual/smart，默认 manual |
| time_ms | IntegerField | **毫秒级精度，避免浮点** |
| scramble | TextField | 打乱公式，blank |
| solve_sequence | TextField | 复原步骤序列，nullable |
| observation_time_ms | IntegerField | 观察时间（毫秒），nullable |
| move_count | IntegerField | 复原步数，nullable |
| is_dnf | BooleanField | 是否 DNF，默认 False |
| device | FK→SmartCubeDevice | SET_NULL, nullable，关联设备 |
| created_at | DateTimeField | auto_now_add |

设计要点：
- **向后兼容**：所有智能魔方相关字段均为 nullable，旧数据自动归入 manual 模式
- **设备关联**：`on_delete=SET_NULL`，设备删除后计时记录保留

### 12.3 序列化器（[serializers.py](/code/cube_api/cube_api/apps/timer/serializers.py)）

#### SmartCubeDeviceSerializer（[L13-L35](/code/cube_api/cube_api/apps/timer/serializers.py#L13-L35)）

- fields: id/mac_address/name/last_connected_at/is_active/created_at
- `create` 方法使用 `update_or_create`，同一用户同一 MAC 自动更新而非重复创建

#### TimerRecordSerializer（[L38-L71](/code/cube_api/cube_api/apps/timer/serializers.py#L38-L71)）

- `device_id`：write_only 字段，前端传设备 ID，后端反查 `SmartCubeDevice` 并绑定
- `device`：read_only，嵌套返回设备信息
- `create` 方法自动关联当前用户，校验 `device_id` 属于当前用户

### 12.4 URL 路由表（[urls.py](/code/cube_api/cube_api/apps/timer/urls.py)）

| 路由 | 视图 | 方法 | 权限 | 功能 |
| --- | --- | --- | --- | --- |
| `/records/` | TimerRecordViewSet | GET/POST | IsAuthenticated | 记录列表（分页+过滤）/创建 |
| `/records/{id}/` | TimerRecordViewSet | DELETE | IsAuthenticated | 删除（校验 user 一致） |
| `/records/stats/` | TimerRecordViewSet@stats | GET | IsAuthenticated | 分组统计（best/avg/count/dnf） |
| `/records/trend/` | TimerRecordViewSet@trend | GET | IsAuthenticated | 按日期趋势（默认30天） |
| `/devices/` | SmartCubeDeviceViewSet | GET/POST | IsAuthenticated | 设备列表/注册 |
| `/devices/{id}/` | SmartCubeDeviceViewSet | DELETE | IsAuthenticated | 删除设备（校验 user 一致） |

### 12.5 视图说明（[views.py](/code/cube_api/cube_api/apps/timer/views.py)）

#### SmartCubeDeviceViewSet（[L20-L58](/code/cube_api/cube_api/apps/timer/views.py#L20-L58)）

- 继承 `ModelViewSet`，permission=`[IsAuthenticated]`
- `get_queryset` 过滤当前用户设备，按 `last_connected_at` 倒序
- `list`/`create`/`destroy` 重写返回 `APIResponse`
- `destroy` 校验设备属于当前用户

#### TimerRecordViewSet（[L61-L270](/code/cube_api/cube_api/apps/timer/views.py#L61-L270)）

- 继承 `ModelViewSet`，permission=`[IsAuthenticated]`
- **无 filter_backends**，过滤逻辑全在 `get_queryset` 手动解析
- **get_queryset 单用户隔离**（[L82-L105](/code/cube_api/cube_api/apps/timer/views.py#L82-L105)）：`filter(user=request.user)` + cube_type/method/timing_mode/start_date/end_date
- **list/create/destroy 重写**：返回 `APIResponse`，create 自动关联用户
- **stats action**（[L143-L215](/code/cube_api/cube_api/apps/timer/views.py#L143-L215)）：
  - 按 `cube_type + method + timing_mode` 三维分组
  - 排除 DNF 记录计算 best_time/avg_time
  - 返回 `group_stats`（分组统计）+ `overall_stats`（含 dnf_count/valid_count）
- **trend action**（[L217-L270](/code/cube_api/cube_api/apps/timer/views.py#L217-L270)）：
  - 参数 days（默认30）、cube_type、method、timing_mode
  - 排除 DNF，按 `created_at__date` 分组

### 12.6 Admin 后台（[admin.py](/code/cube_api/cube_api/apps/timer/admin.py)）

基于 django-unfold 定制管理界面。

#### TimerRecordAdmin（[L24-L183](/code/cube_api/cube_api/apps/timer/admin.py#L24-L183)）

- `cube_type_badge`：魔方类型彩色 Badge（2x2青/3x3蓝/4x4绿/5x5橙/other灰）
- `method_badge`：还原方法彩色 Badge（layer绿/cfop紫/roux黄/zbll红/other灰）
- `formatted_time`：毫秒 → `MM:SS.mmm` 可读格式
- `date_hierarchy`、`search_fields`、`list_filter`、`list_select_related`

#### SmartCubeDeviceAdmin（[L186-L215](/code/cube_api/cube_api/apps/timer/admin.py#L186-L215)）

- `is_active_badge`：启用/禁用状态 Badge
- 搜索 user__username / mac_address / name

### 12.7 FastAPI 打乱公式服务（`cube_fastapi/`）

打乱公式生成从 Django 迁移到独立的 FastAPI 微服务，核心原因：

- **性能更高**：纯计算 + 异步，无数据库、无 ORM 开销，高并发场景下响应更快
- **独立扩展**：后续可承载 AI Agent、求解器等计算密集型服务，不影响 Django 主服务
- **缓存池化**：Redis List 预生成打乱公式池，启动预热 + 后台异步补充，请求几乎零延迟

#### 12.7.1 API 端点

| 端点 | 方法 | 权限 | 功能 |
| --- | --- | --- | --- |
| `/api/scramble/generate` | GET | 不限 | 生成单个打乱公式 |
| `/api/scramble/batch` | GET | 不限 | 批量生成（最多 100 个） |

查询参数：
- `cube_type`：魔方类型，支持 `2x2` / `3x3` / `4x4` / `5x5`，默认 `3x3`
- `count`：批量数量（仅 batch 接口），1–100，默认 10

响应格式与 Django 完全一致：`{code, msg, data}`，`code=100` 表示成功。

#### 12.7.2 缓存策略

采用 **Redis List 池 + 预热 + 异步补充 + 降级** 四层策略：

| 层级 | 说明 |
| --- | --- |
| **启动预热** | lifespan 启动时按每种魔方类型预生成 50 条塞入 Redis 池（可通过 `FASTAPI_CACHE_BATCH_SIZE` 调整） |
| **正常读取** | 请求从 Redis List 左侧弹出一条，O(1) 操作 |
| **异步补充** | 池余量不足 batch_size 时，后台异步生成补充到目标水平 |
| **降级兜底** | Redis 不可用时，实时生成并返回，不影响使用 |

Redis Key 格式：`scramble:pool:{cube_type}`，使用 List 结构，`LPOP` 取、`RPUSH` 补。

#### 12.7.3 认证与共享基础设施

- **JWT 认证**：与 Django 共享同一套 `SECRET_KEY` 和 Redis 黑名单，认证逻辑完全对齐
- **Redis**：复用同一 Redis 实例（不同 db 或前缀隔离）
- **响应格式**：`{code, msg, data}` 与 Django 统一，前端拦截器无需修改

#### 12.7.4 前端集成与降级

计时器页面（`TimerView.vue`）调用 FastAPI `/api/scramble/generate` 获取打乱公式：

- 成功：使用服务端返回的公式
- 失败（网络错误、服务不可用等）：**自动降级**为本地 JavaScript 生成，不影响计时器核心功能

降级逻辑保证了 FastAPI 服务故障时计时器仍可正常使用。

#### 12.7.5 目录结构

```
cube_fastapi/
├── main.py                  # 应用入口，lifespan 启动预热缓存
├── requirements.txt
├── Dockerfile
├── tests/                   # 测试
└── app/
    ├── config.py            # 配置（环境变量，前缀 FASTAPI_）
    ├── common/
    │   ├── response.py      # 统一响应格式 {code, msg, data}
    │   ├── auth.py          # JWT 认证（共享 Django 密钥 + 黑名单）
    │   └── redis_client.py  # Redis 客户端
    └── scramble/
        ├── routes.py        # 路由：/generate、/batch
        ├── generator.py     # 打乱公式生成器（纯计算）
        └── cache.py         # Redis 缓存池（预热 + 异步补充 + 降级）
```

### 12.8 前端实现（Web 端）

#### 打乱公式生成

Web 端计时器采用 **FastAPI 服务端优先 + 本地降级** 的双层打乱生成策略：

- **服务端生成（FastAPI）**：优先调用 `/api/scramble/generate` 和 `/api/scramble/batch` 接口，由 FastAPI 打乱服务生成 WCA 风格打乱公式，支持 Redis 缓存，高并发场景下性能优于本地生成
- **本地降级**：当 FastAPI 服务不可用（网络错误、服务未启动等）时，自动降级为浏览器端本地随机生成，确保计时器核心功能不受影响
- **批量预加载**：页面加载时调用批量接口（默认 10 条）预加载打乱公式，用户切换下一个时无需等待网络请求，翻到末尾时自动再加载一批
- **打乱历史导航**：支持上一个/下一个打乱切换，所有生成过的打乱公式存入 `scrambleHistory`，切换魔方类型时清空历史并重新加载

#### 计时器功能优化

- **时间差值显示**：每次完成计时后，显示与上一条有效成绩的差值（快/慢多少秒），手动模式和智能模式均支持
- **智能模式 TPS 与步数**：复原完成后展示总步数和 TPS（每秒步数），并提供步骤详情悬浮查看
- **预设打乱同步**：手动模式下通过 API 获取的打乱公式会同步到智能模式的计时器状态机（`presetScramble` / `setScramble`），确保两种模式使用同一套打乱序列

#### 相关文件

| 文件 | 用途 |
| --- | --- |
| `src/api/scramble.js` | FastAPI 打乱公式 API 封装（单条/批量） |
| `src/views/TimerView.vue` | 计时器页面，包含打乱加载、降级策略、历史导航 |
| `src/utils/cube-timer.js` | 智能魔方计时器状态机，支持外部预设打乱序列 |

***
