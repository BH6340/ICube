## 10. shop 模块

### 10.1 模块职责

魔方商城完整交易闭环：商品分类树、商品与购物车、订单全生命周期、支付宝支付/退款、自动发货与物流轨迹、确认收货、商品评价、售后（仅退款/退货退款/换货）以及缓存与异步补偿。

### 10.2 数据模型（[models.py](/code/cube_api/cube_api/apps/shop/models.py)）

| 模型 | db_table | 核心设计 |
| --- | --- | --- |
| **ProductCategory** | `shop_product_category` | parent FK→self（`SET_NULL`），树形分类；保存/删除自动失效分类树缓存 |
| **Product** | `shop_product` | price/original_price Decimal、stock、images、thumbnail、specs；评分统计字段 `rating_sum/rating_count/review_count` 与 `rating_avg` 属性 |
| **Cart** | `shop_cart` | user + product + selected_spec，数量合并 |
| **Order** | `shop_order` | order_no unique、total_amount、status 状态机、address 快照、paid_at/shipped_at/completed_at、`after_sale_status`、`auto_confirm_at` |
| **OrderItem** | `shop_order_item` | 下单价格快照、quantity、selected_spec；评价通过反向 `review` 关联 |
| **Address** | `shop_address` | 收货地址、默认地址唯一性、`full_address` 属性 |
| **Shipment** | `shop_shipment` | 一条订单可有多条发货记录：`shipment_type`（original/exchange）、company、tracking_no unique、shipped_at、status |
| **OrderStatusLog** | `shop_order_status_log` | 订单状态流转审计：from_status/to_status/operator/remark/created_at |
| **Review** | `shop_review` | 与 OrderItem OneToOne（防重复评价）、rating 1~5、content、images JSON、is_anonymous、商家 reply |
| **AfterSale** | `shop_after_sale` | after_sale_no unique、order/order_item/user、type（refund_only/return_refund/exchange）、reason/description/images、refund_amount、status、return_company/return_tracking_no、admin_remark、alipay_refund_no、closed_at |
| **PaymentRecord** | `shop_payment_record` | 支付流水：order、trade_no、amount、status、source（notify/sync/reconcile）、raw_data |

**订单状态机**：

```
pending（待付款）→ paid（已付款）→ shipped（已发货）→ completed（已完成）
      │                 │
      ├─取消/超时关单→ cancelled
      └─退款完成→ refunded ← paid / shipped / completed 退款完成
```

**售后状态机**（按类型流转）：

| 类型 | 流转 |
| --- | --- |
| 仅退款 | `applying → approved → refunding → refunded`，或 `rejected` |
| 退货退款 | `applying → approved → returning → returned → refunding → refunded`，或 `rejected/closed` |
| 换货 | `applying → approved → returning → returned → reshipping → reshipped → closed`，或 `rejected/closed` |

**关键设计**：

- 订单号 `Order.generate_order_no()`：`ORD` + 时间戳(14) + UUID 前 8 位大写
- 售后单号 `AfterSale.generate_after_sale_no()`：`AS` + 时间戳(14) + UUID 前 8 位大写，同时作为支付宝退款 `out_request_no` 保证幂等
- **库存并发控制**：`F` 表达式原子扣减/回滚，下单与取消使用 `select_for_update` 锁订单
- **价格快照**：OrderItem.price 记录下单时价格；商品评分统计在评价事务内用 `F` 表达式累加
- 物流轨迹不落库：由 Shipment.shipped_at + `SHOP_LOGISTICS_TIMELINE` 推导
- 典型索引：订单 `(user,status,-created_at)`、`(status,auto_confirm_at)`；评价 `(product,-created_at)`；售后 `(user,status,-created_at)`、`(order)`；流水 `(order)`、`(trade_no)`

### 10.3 URL 路由表（[urls.py](/code/cube_api/cube_api/apps/shop/urls.py)）

| 路由 | 视图/动作 | 方法 | 权限 | 功能 |
| --- | --- | --- | --- | --- |
| `/categories/` | ProductCategoryViewSet | GET | AllowAny | 分类树（缓存 10 分钟） |
| `/products/` | ProductViewSet | GET | AllowAny | 商品列表（category/price/keyword/sort，缓存 5~6 分钟） |
| `/products/{id}/` | ProductViewSet | GET | AllowAny | 商品详情（缓存 10 分钟） |
| `/products/{id}/reviews/` | ProductViewSet\@reviews | GET | AllowAny | 商品评价列表 + 评分汇总（游标分页） |
| `/cart/` | CartViewSet | GET/POST/PUT/PATCH/DELETE | IsAuthenticated | 购物车管理 |
| `/orders/` | OrderViewSet | GET/POST | IsAuthenticated | 订单列表（支持 status/after_sale 筛选）/创建订单 |
| `/orders/{id}/` | OrderViewSet | GET/PATCH | IsAuthenticated | 订单详情（含 items/shipments/status_logs 等） |
| `/orders/{id}/pay/` | OrderViewSet\@pay | PUT | IsAuthenticated | 获取支付宝支付链接 |
| `/orders/{id}/sync/` | OrderViewSet\@sync | POST | IsAuthenticated | 主动查询支付宝同步支付状态 |
| `/orders/{id}/cancel/` | OrderViewSet\@cancel | PUT | IsAuthenticated | 取消待付款订单并回滚库存 |
| `/orders/{id}/complete/` | OrderViewSet\@complete | PUT | IsAuthenticated | 确认收货（仅 shipped） |
| `/orders/{id}/logistics/` | OrderViewSet\@logistics | GET | IsAuthenticated | 物流轨迹（按时间线推导，60 秒缓存） |
| `/orders/{id}/reviews/` | OrderViewSet\@reviews | POST | IsAuthenticated | 提交订单项评价（评分/内容/图片/匿名） |
| `/orders/{id}/after-sales/` | OrderViewSet\@after_sales | POST | IsAuthenticated | 申请售后（订单项、类型、原因、金额） |
| `/orders/notify/` | OrderViewSet\@alipay_notify | POST | AllowAny | 支付宝异步回调 |
| `/reviews/mine/` | ReviewViewSet\@mine | GET | IsAuthenticated | 我的评价（游标分页） |
| `/after-sales/` | AfterSaleViewSet | GET | IsAuthenticated | 我的售后（支持 status 过滤，游标分页） |
| `/after-sales/{after_sale_no}/` | AfterSaleViewSet | GET | IsAuthenticated | 售后详情（含进度节点） |
| `/after-sales/{after_sale_no}/cancel/` | AfterSaleViewSet\@cancel | POST | IsAuthenticated | 撤销售后（仅 applying/approved） |
| `/after-sales/{after_sale_no}/return/` | AfterSaleViewSet\@return | POST | IsAuthenticated | 填写退回物流（仅 returning） |
| `/addresses/` | AddressViewSet | GET/POST/PUT/PATCH/DELETE | IsAuthenticated | 地址 CRUD |
| `/addresses/{id}/set_default/` | AddressViewSet\@set_default | POST | IsAuthenticated | 设置默认地址 |

> 订单详情支持按 id 或 order_no 查询；售后详情以 `after_sale_no` 作为 lookup_field。

### 10.4 视图与服务层

#### 服务层（[services.py](/code/cube_api/cube_api/apps/shop/services.py)）

订单、物流、评价、售后状态流转统一收敛在服务层，视图与 Celery 任务只调用服务方法；所有流转使用 `select_for_update` 行锁、幂等判断、写 `OrderStatusLog` 并发站内通知。

- 订单主链路：`mark_paid` / `ship_order` / `confirm_receipt` / `refund`
- 物流：`get_logistics_trajectory`（按 `shipped_at + SHOP_LOGISTICS_TIMELINE` 推导节点，仅返回已到达节点并同步 Shipment.status）
- 评价：`create_review`（仅 completed 订单、订单项归属、防重复，事务内更新商品评分统计并失效缓存）、`get_review_summary`（缓存评分汇总）
- 售后：`create_after_sale` / `cancel_after_sale` / `submit_return_tracking`；管理端 `approve_after_sale` / `reject_after_sale` / `process_after_sale_refund` / `mark_after_sale_refunded` / `reship_exchange` / `get_after_sale_progress`
- 缓存管理：`get_product_cache_version` / `invalidate_product_cache`、分类树与评价汇总版本号管理

#### 主要视图

- **ProductViewSet**：列表与详情走缓存；列表支持分类（含子分类）、价格区间、关键词与排序；`reviews` 动作返回商品评价列表与评分汇总
- **OrderViewSet**：
  - `get_queryset` 过滤当前用户，支持 `status`、`after_sale=1` 筛选，列表预取 items/product/review/shipments 避免 N+1
  - `create` 事务内 F 表达式扣库存/加销量、删购物车、生成订单与明细；下单后通过 `transaction.on_commit` 投递延迟任务 `cancel_expired_order`（按 `SHOP_AUTO_CLOSE_MINUTES`，默认 30 分钟）
  - `pay`：调用 `generate_alipay_url`，失败返回 `code=503`
  - `sync`：主动查询支付宝交易并补单（mark_paid，source=sync）
  - `logistics`：返回当前订单最新发货单轨迹，60 秒 Redis 缓存
  - `alipay_notify`：AllowAny、先读 `request.body` 再读 `request.data`、双重验签、app_id 与金额校验、mark_paid 幂等；返回纯文本 `success`/`fail`
- **CartViewSet**：相同商品+规格合并数量；数量 ≤0 自动删除；超库存返回 `code=400`
- **AddressViewSet**：同用户默认地址唯一；删除默认地址自动补选

### 10.5 支付宝集成（[alipay_config.py](/code/cube_api/cube_api/apps/shop/alipay_config.py)）

基于 `python-alipay-sdk`。

| 函数/配置 | 关键点 |
| --- | --- |
| `ALIPAY_CONFIG` | app_id 读取 `ALIPAY_APP_ID` 环境变量；私钥/公钥位于 `apps/shop/keys/`；notify_url/return_url 协议由 `ALIPAY_DEBUG`/`ALIPAY_SCHEME` 环境变量决定，域名读取 `SERVER_HOST`（回调地址会做归一化处理） |
| `get_alipay_client()` | 检查密钥文件存在性、RSA2 签名、启动打印公钥 modulus 指纹 |
| `generate_alipay_url(order_no, total_amount, subject)` | 金额强制两位小数字符串；按 `ALIPAY_DEBUG` 切换沙箱/生产网关 |
| `verify_alipay_notify(data, raw_body)` | SDK verify + 手动 RSA2 双重验签；raw body `unquote` 后拼接；移除 `sign` 字段 |
| `query_alipay_trade(order_no)` | 调用 `alipay.trade.query` 查询交易状态，供订单 sync 与对账任务使用 |
| `refund_alipay_trade(order_no, refund_amount, out_request_no)` | 调用 `alipay.trade.refund`，`out_request_no` 使用售后单号保证幂等 |

**密钥路径**：`apps/shop/keys/app_private_key.pem` + `alipay_public_key.pem`，已 `.gitignore`，**禁止提交版本控制**。

### 10.6 管理后台（[admin.py](/code/cube_api/cube_api/apps/shop/admin.py)）

- **ProductAdmin**：缩略图预览、库存 Badge、批量上架/下架（批量更新后显式失效商品缓存）
- **OrderAdmin**：订单状态展示、批量发货/完成均走服务层（生成物流单、写状态日志、发通知）
- **ReviewAdmin**：评价列表与商家回复编辑
- **AfterSaleAdmin**：同意、拒绝、执行支付宝退款、人工标记退款、换货重发等操作

### 10.7 management/commands

- `init_shop_data`：初始化 6 个顶级分类与 12 个示例商品，`get_or_create` 幂等
- `clear_shop_cache`：清理商品、分类、评价汇总版本号及首页导航/轮播缓存，适用于绕过 ORM 直接改库或批量导入后的刷新：

```bash
python manage.py clear_shop_cache
# Docker 环境
sudo docker compose exec api python manage.py clear_shop_cache
```

### 10.8 Celery 异步任务（[tasks.py](/code/cube_api/cube_api/apps/shop/tasks.py)）

| 任务 | 类型/周期 | 说明 |
| --- | --- | --- |
| `cancel_expired_order` | 延迟任务（下单后 30 分钟，可配置） | 检查仍为 pending 的订单并自动取消、回滚库存/销量；已支付订单跳过 |
| `auto_ship_orders` | Beat 每 1 分钟 | 扫描支付超过 `SHOP_AUTO_SHIP_MINUTES` 的 paid 订单调用 `ship_order` 自动发货 |
| `auto_confirm_receipt` | Beat 每 1 小时 | 扫描超过 `auto_confirm_at` 的 shipped 订单调用 `confirm_receipt` 自动确认收货 |
| `reconcile_payments` | Beat 每 10 分钟 | 扫描创建超过 `SHOP_RECONCILE_MIN_AGE_MINUTES` 的 pending 订单，查询支付宝状态补单（source=reconcile）；单笔异常隔离，金额不匹配跳过 |

**事务与幂等**：取消/发货/确认收货/补单都由服务层在 `transaction.atomic` + `select_for_update` 中执行，重复执行不会产生重复日志、通知或支付流水。

### 10.9 缓存设计

| 缓存对象 | key | TTL | 失效方式 |
| --- | --- | --- | --- |
| 商品详情 | `shop:product:detail:{version}:{id}` | 10 分钟 | 商品保存/删除信号、评价提交、退款回滚库存、Admin 批量上下架 |
| 商品列表 | `shop:product:list:{version}:{md5(params)}` | 5 分钟 + 0~60 秒抖动 | 同上（版本号 `shop:product:version`） |
| 商品分类树 | `shop:category:tree:{version}` | 10 分钟 | 分类保存/删除信号（`shop:category:version`） |
| 评价评分汇总 | `shop:review:summary:{version}:{product_id}` | 10 分钟 | 评价新增/保存/删除（`shop:review:summary:version`） |
| 物流轨迹 | 按发货单缓存 | 60 秒 | TTL 自然过期 |

### 10.10 性能约定

- 订单列表/详情使用 `prefetch_related` / `select_related`，查询数恒定（无 N+1）
- 评价列表与售后列表使用游标分页（`-created_at, id`），避免大表 `count(*)` 与深分页
- 商品缓存版本号机制避免逐 key 删除，旧 key 随 TTL 自然清理
- 测试覆盖见 `apps/shop/tests/`：`test_services.py`、`test_fulfillment.py`、`test_review.py`、`test_after_sale.py`、`test_performance.py`

***
