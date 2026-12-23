"""
商城模块数据模型

定义商品、分类、购物车、订单的核心数据结构，包括：
    - ProductCategory: 商品分类（树形结构）
    - Product: 商品信息（含规格、库存、图片）
    - Cart: 购物车记录（用户+商品+规格）
    - Order: 订单信息（状态流转、地址）
    - OrderItem: 订单明细（订单与商品的关联）
    - Address: 收货地址
    - Shipment: 物流发货记录（支持换货重发）
    - OrderStatusLog: 订单状态流转日志
    - Review: 订单项评价（评分 + 文字 + 图片）
    - AfterSale: 售后单（仅退款 / 退货退款 / 换货）
    - PaymentRecord: 支付流水记录（回调 / 主动查询 / 对账）

设计特点：
    - **分类树形结构**：自关联实现多级分类
    - **商品规格 JSONField**：灵活存储不同商品的规格配置
    - **订单状态枚举**：STATUS_CHOICES 定义完整状态流转
    - **订单号生成**：时间戳 + UUID 保证唯一性
"""

import uuid

from django.contrib.auth import get_user_model
from django.db import models
from django.db.models.signals import post_delete, post_save
from django.dispatch import receiver
from django.utils import timezone

User = get_user_model()


class ProductCategory(models.Model):
    """
    商品分类模型

    使用自关联实现多级分类结构，支持无限层级。

    设计要点：
        - **树形结构**：parent 字段指向自身，实现分类层级
        - **排序支持**：sort_order 控制分类显示顺序
        - **图标字段**：icon 用于前端展示分类图标
        - **级联删除**：子分类的 parent 设为 NULL（SET_NULL），而非级联删除
    """

    name = models.CharField("分类名称", max_length=100)
    parent = models.ForeignKey("self", on_delete=models.SET_NULL, null=True, blank=True, related_name="children")
    icon = models.CharField("图标", max_length=100, blank=True)
    sort_order = models.IntegerField("排序", default=0)
    description = models.TextField("描述", blank=True)
    created_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        app_label = "shop"
        db_table = "shop_product_category"
        ordering = ["sort_order", "id"]
        verbose_name = "商品分类"
        verbose_name_plural = "商品分类"

    def __str__(self):
        return self.name


class Product(models.Model):
    """
    商品模型

    定义商品的核心属性，包括价格、库存、规格、图片等。

    设计要点：
        - **价格体系**：price（售价）+ original_price（原价），支持折扣展示
        - **库存管理**：stock 字段配合 F 表达式实现并发安全的库存扣减
        - **规格存储**：specs 使用 JSONField 灵活存储不同商品的规格配置
        - **图片管理**：images（多图）+ thumbnail（缩略图）双字段设计
        - **上下架控制**：is_on_sale 控制商品是否可购买
    """

    category = models.ForeignKey(
        ProductCategory, on_delete=models.CASCADE, related_name="products", null=True, blank=True
    )
    name = models.CharField("商品名称", max_length=200)
    description = models.TextField("描述", blank=True)
    price = models.DecimalField("价格", max_digits=10, decimal_places=2)
    original_price = models.DecimalField("原价", max_digits=10, decimal_places=2, null=True, blank=True)
    stock = models.IntegerField("库存", default=0)
    images = models.JSONField("商品图片", default=list)
    thumbnail = models.ImageField("缩略图", upload_to="products/", null=True, blank=True)
    is_on_sale = models.BooleanField("是否上架", default=True)
    sales_count = models.IntegerField("销量", default=0)
    rating_sum = models.PositiveIntegerField("评分总和", default=0)
    rating_count = models.PositiveIntegerField("评分次数", default=0)
    review_count = models.PositiveIntegerField("评价数量", default=0)
    specs = models.JSONField("规格", default=dict)
    created_at = models.DateTimeField(auto_now_add=True)
    updated_at = models.DateTimeField(auto_now=True)

    class Meta:
        app_label = "shop"
        db_table = "shop_product"
        ordering = ["-created_at"]
        verbose_name = "商品"
        verbose_name_plural = "商品"

    def __str__(self):
        return self.name

    @property
    def rating_avg(self):
        """平均评分（保留一位小数），无评价时返回 0，避免小数点精度漂移不单独存浮点"""
        if not self.rating_count:
            return 0
        return round(self.rating_sum / self.rating_count, 1)


class Cart(models.Model):
    """
    购物车模型

    记录用户添加到购物车的商品信息，支持规格选择。

    设计要点：
        - **规格记录**：selected_spec 使用 JSONField 记录用户选择的规格
        - **数量控制**：quantity 默认值为 1，支持累加
        - **唯一性约束**：用户+商品+规格组合唯一（业务层保证）
    """

    user = models.ForeignKey(User, on_delete=models.CASCADE, related_name="carts")
    product = models.ForeignKey(Product, on_delete=models.CASCADE, related_name="carts")
    quantity = models.IntegerField("数量", default=1)
    selected_spec = models.JSONField("选中规格", default=dict)
    created_at = models.DateTimeField(auto_now_add=True)
    updated_at = models.DateTimeField(auto_now=True)

    class Meta:
        app_label = "shop"
        db_table = "shop_cart"
        verbose_name = "购物车"
        verbose_name_plural = "购物车"

    def __str__(self):
        return f"{self.user.username} - {self.product.name}"


class Order(models.Model):
    """
    订单模型

    定义订单的核心信息，包括状态流转、金额、地址等。

    订单状态流转：
        pending（待付款）→ paid（已付款）→ shipped（已发货）→ completed（已完成）
                          ↘ cancelled（已取消）
                          ↗ cancelled（已取消）← paid
        pending / paid / shipped / completed --退款完成--> refunded（已退款）

    设计要点：
        - **状态枚举**：STATUS_CHOICES 定义完整的订单状态
        - **时间戳记录**：paid_at、shipped_at、completed_at 记录各阶段时间
        - **地址存储**：address 使用 JSONField 灵活存储收货地址
        - **订单号生成**：generate_order_no 类方法生成唯一订单号
    """

    STATUS_CHOICES = [
        ("pending", "待付款"),
        ("paid", "已付款"),
        ("shipped", "已发货"),
        ("completed", "已完成"),
        ("cancelled", "已取消"),
        ("refunded", "已退款"),
    ]
    user = models.ForeignKey(User, on_delete=models.CASCADE, related_name="orders")
    order_no = models.CharField("订单号", max_length=32, unique=True)
    total_amount = models.DecimalField("总金额", max_digits=12, decimal_places=2)
    status = models.CharField("状态", max_length=20, choices=STATUS_CHOICES, default="pending")
    address = models.JSONField("收货地址")
    created_at = models.DateTimeField(auto_now_add=True)
    paid_at = models.DateTimeField("付款时间", null=True, blank=True)
    shipped_at = models.DateTimeField("发货时间", null=True, blank=True)
    completed_at = models.DateTimeField("完成时间", null=True, blank=True)
    after_sale_status = models.CharField("售后状态", max_length=20, blank=True, default="")
    auto_confirm_at = models.DateTimeField("自动确认收货时间", null=True, blank=True)

    class Meta:
        app_label = "shop"
        db_table = "shop_order"
        ordering = ["-created_at"]
        verbose_name = "订单"
        verbose_name_plural = "订单"
        indexes = [
            models.Index(fields=["user", "status", "-created_at"]),
            models.Index(fields=["status", "auto_confirm_at"]),
        ]

    def __str__(self):
        return self.order_no

    @classmethod
    def generate_order_no(cls):
        """
        生成唯一订单号

        订单号格式：ORD + 时间戳(14位) + UUID前8位(大写)
        示例：ORD20240101120000ABC12345

        设计要点：
            - **时间戳**：精确到秒，便于排序和查询
            - **UUID**：保证唯一性，防止并发冲突
            - **前缀标识**：ORD 便于区分订单类型
        """
        timestamp = timezone.now().strftime("%Y%m%d%H%M%S")
        random_str = str(uuid.uuid4())[:8].upper()
        return f"ORD{timestamp}{random_str}"


class OrderItem(models.Model):
    """
    订单明细模型

    分解订单与商品的多对多关系，记录每个商品的购买信息。

    设计要点：
        - **快照存储**：price 字段记录下单时的价格，不受后续价格变动影响
        - **规格记录**：selected_spec 记录购买时选择的规格
        - **关联查询**：通过 items 反向关联查询订单的所有商品
    """

    order = models.ForeignKey(Order, on_delete=models.CASCADE, related_name="items")
    product = models.ForeignKey(Product, on_delete=models.CASCADE)
    price = models.DecimalField("单价", max_digits=10, decimal_places=2)
    quantity = models.IntegerField("数量")
    selected_spec = models.JSONField("选中规格", default=dict)

    class Meta:
        app_label = "shop"
        db_table = "shop_order_item"
        verbose_name = "订单明细"
        verbose_name_plural = "订单明细"

    def __str__(self):
        return f"{self.order.order_no} - {self.product.name}"


class Address(models.Model):
    """
    收货地址模型

    存储用户的收货地址信息，支持设置默认地址和排序管理。

    设计要点：
        - **关联用户**：通过外键关联 User 模型，一个用户可以有多个地址
        - **默认地址**：is_default 字段标识默认地址，同一用户只能有一个默认地址
        - **地址结构**：省市区三级地址 + 详细地址，便于前端地址选择器对接
        - **排序控制**：sort_order 控制地址展示顺序，数值越小越靠前
    """

    user = models.ForeignKey(User, on_delete=models.CASCADE, related_name="addresses", verbose_name="用户")
    name = models.CharField("收货人", max_length=50)
    phone = models.CharField("联系电话", max_length=20)
    province = models.CharField("省份", max_length=50)
    city = models.CharField("城市", max_length=50)
    district = models.CharField("区县", max_length=50)
    detail = models.CharField("详细地址", max_length=500)
    is_default = models.BooleanField("是否默认", default=False)
    sort_order = models.IntegerField("排序", default=0)
    created_at = models.DateTimeField("创建时间", auto_now_add=True)
    updated_at = models.DateTimeField("更新时间", auto_now=True)

    class Meta:
        app_label = "shop"
        db_table = "shop_address"
        ordering = ["sort_order", "-created_at"]
        verbose_name = "收货地址"
        verbose_name_plural = "收货地址"

    def __str__(self):
        return f"{self.name} - {self.phone} - {self.province}{self.city}{self.district}{self.detail}"

    @property
    def full_address(self):
        """
        返回完整地址字符串

        Returns:
            完整地址（省市区 + 详细地址）
        """
        return f"{self.province}{self.city}{self.district}{self.detail}"


@receiver([post_save, post_delete], sender=Product)
def invalidate_product_cache_on_change(sender, instance, **kwargs):
    """商品保存或删除后使商品缓存失效（视图与 Admin 变更统一生效）"""
    from .services import invalidate_product_cache

    invalidate_product_cache()


@receiver([post_save, post_delete], sender=ProductCategory)
def invalidate_category_cache_on_change(sender, instance, **kwargs):
    """商品分类保存或删除后使分类树缓存失效"""
    from .services import invalidate_category_cache

    invalidate_category_cache()


class Shipment(models.Model):
    """
    物流发货记录模型

    一个订单可有多条发货记录：首次发货（original）与换货重发（exchange）。

    设计要点：
        - **物流轨迹不落库**：轨迹由 shipped_at + 配置的时间线推导，避免冗余存储
        - **换货支持**：shipment_type 区分首次发货与换货重发
        - **运单号唯一**：tracking_no 唯一约束，防止重复发货产生同一运单
    """

    TYPE_CHOICES = [
        ("original", "首次发货"),
        ("exchange", "换货重发"),
    ]
    STATUS_CHOICES = [
        ("in_transit", "运输中"),
        ("delivering", "派送中"),
        ("delivered", "已签收"),
    ]

    order = models.ForeignKey(Order, on_delete=models.CASCADE, related_name="shipments")
    shipment_type = models.CharField("发货类型", max_length=20, choices=TYPE_CHOICES, default="original")
    company = models.CharField("物流公司", max_length=50, default="顺丰速运")
    tracking_no = models.CharField("运单号", max_length=40, unique=True)
    shipped_at = models.DateTimeField("发货时间")
    status = models.CharField("物流状态", max_length=20, choices=STATUS_CHOICES, default="in_transit")
    created_at = models.DateTimeField("创建时间", auto_now_add=True)

    class Meta:
        app_label = "shop"
        db_table = "shop_shipment"
        ordering = ["created_at"]
        verbose_name = "物流发货记录"
        verbose_name_plural = "物流发货记录"
        indexes = [models.Index(fields=["order"])]

    def __str__(self):
        return f"{self.order.order_no} - {self.tracking_no}"


class OrderStatusLog(models.Model):
    """
    订单状态流转日志模型

    记录订单每次状态变更的来源与操作者，便于售后追溯与问题排查。

    设计要点：
        - **全量留痕**：from_status / to_status 记录变更前后状态
        - **操作者标识**：operator 区分 user / system / admin
        - **轻量字段**：remark 记录补充说明（如运单号、退款原因）
    """

    order = models.ForeignKey(Order, on_delete=models.CASCADE, related_name="status_logs")
    from_status = models.CharField("原状态", max_length=20, blank=True)
    to_status = models.CharField("新状态", max_length=20)
    operator = models.CharField("操作者", max_length=50, blank=True)
    remark = models.CharField("备注", max_length=200, blank=True)
    created_at = models.DateTimeField("创建时间", auto_now_add=True)

    class Meta:
        app_label = "shop"
        db_table = "shop_order_status_log"
        ordering = ["-created_at"]
        verbose_name = "订单状态日志"
        verbose_name_plural = "订单状态日志"
        indexes = [models.Index(fields=["order", "-created_at"])]

    def __str__(self):
        return f"{self.order.order_no}: {self.from_status} -> {self.to_status}"


class Review(models.Model):
    """
    订单项评价模型

    每个订单项只能评价一次（OneToOne），评价在订单完成后才允许提交。

    设计要点：
        - **唯一约束**：order_item 使用 OneToOne，从数据库层防止重复评价
        - **图片列表**：images 存储图片 URL 列表，数量上限由 SHOP_MAX_REVIEW_IMAGES 控制
        - **匿名评价**：is_anonymous 控制前台是否展示用户信息
        - **商家回复**：reply 由后台运营填写
    """

    order_item = models.OneToOneField(OrderItem, on_delete=models.CASCADE, related_name="review")
    user = models.ForeignKey(User, on_delete=models.CASCADE, related_name="reviews")
    product = models.ForeignKey(Product, on_delete=models.CASCADE, related_name="reviews")
    rating = models.PositiveSmallIntegerField("评分")
    content = models.TextField("评价内容", max_length=1000, blank=True)
    images = models.JSONField("评价图片", default=list)
    is_anonymous = models.BooleanField("是否匿名", default=False)
    reply = models.TextField("商家回复", blank=True)
    created_at = models.DateTimeField("创建时间", auto_now_add=True)

    class Meta:
        app_label = "shop"
        db_table = "shop_review"
        ordering = ["-created_at"]
        verbose_name = "商品评价"
        verbose_name_plural = "商品评价"
        indexes = [models.Index(fields=["product", "-created_at"])]

    def __str__(self):
        return f"{self.product.name} - {self.rating}星"


class AfterSale(models.Model):
    """
    售后单模型

    支持三种售后类型：仅退款、退货退款、换货，覆盖申请到关闭的完整状态流转。

    设计要点：
        - **售后单号**：after_sale_no 唯一，同时作为支付宝退款 out_request_no 保证幂等
        - **关联订单项**：按订单项发起，同一订单项同一时间只允许一条未关闭售后单（业务层保证）
        - **退货物流**：return_company / return_tracking_no 记录用户寄回信息
        - **退款流水**：alipay_refund_no 记录支付宝退款单号，便于对账
    """

    TYPE_CHOICES = [
        ("refund_only", "仅退款"),
        ("return_refund", "退货退款"),
        ("exchange", "换货"),
    ]
    STATUS_CHOICES = [
        ("applying", "待审核"),
        ("approved", "已同意"),
        ("rejected", "已拒绝"),
        ("returning", "待寄回"),
        ("returned", "已寄回"),
        ("refunding", "退款中"),
        ("refunded", "已退款"),
        ("reshipping", "换货待重发"),
        ("reshipped", "换货已重发"),
        ("closed", "已关闭"),
    ]

    after_sale_no = models.CharField("售后单号", max_length=32, unique=True)
    order = models.ForeignKey(Order, on_delete=models.CASCADE, related_name="after_sales")
    order_item = models.ForeignKey(OrderItem, on_delete=models.CASCADE, related_name="after_sales")
    user = models.ForeignKey(User, on_delete=models.CASCADE, related_name="after_sales")
    type = models.CharField("售后类型", max_length=20, choices=TYPE_CHOICES)
    reason = models.CharField("售后原因", max_length=100)
    description = models.TextField("问题描述", blank=True)
    images = models.JSONField("凭证图片", default=list)
    refund_amount = models.DecimalField("退款金额", max_digits=10, decimal_places=2, null=True, blank=True)
    status = models.CharField("售后状态", max_length=20, choices=STATUS_CHOICES, default="applying")
    return_company = models.CharField("退回物流公司", max_length=50, blank=True)
    return_tracking_no = models.CharField("退回运单号", max_length=40, blank=True)
    admin_remark = models.CharField("处理备注", max_length=200, blank=True)
    alipay_refund_no = models.CharField("支付宝退款单号", max_length=64, blank=True)
    created_at = models.DateTimeField("创建时间", auto_now_add=True)
    updated_at = models.DateTimeField("更新时间", auto_now=True)
    closed_at = models.DateTimeField("关闭时间", null=True, blank=True)

    class Meta:
        app_label = "shop"
        db_table = "shop_after_sale"
        ordering = ["-created_at"]
        verbose_name = "售后单"
        verbose_name_plural = "售后单"
        indexes = [
            models.Index(fields=["user", "status", "-created_at"]),
            models.Index(fields=["order"]),
        ]

    def __str__(self):
        return self.after_sale_no

    @classmethod
    def generate_after_sale_no(cls):
        """
        生成唯一售后单号

        售后单号格式：AS + 时间戳(14位) + UUID前8位(大写)
        示例：AS20240101120000ABC12345
        """
        timestamp = timezone.now().strftime("%Y%m%d%H%M%S")
        random_str = str(uuid.uuid4())[:8].upper()
        return f"AS{timestamp}{random_str}"


class PaymentRecord(models.Model):
    """
    支付流水记录模型

    记录每次支付结果落库的来源与原始数据，便于对账与问题追溯。

    设计要点：
        - **来源区分**：source 标识异步回调 / 主动查询 / 定时对账
        - **原始报文**：raw_data 保留支付宝回调内容，排查时无需重新请求
        - **运单号索引**：trade_no 建索引，支持按支付宝交易号反查订单
    """

    SOURCE_CHOICES = [
        ("notify", "异步回调"),
        ("sync", "主动查询"),
        ("reconcile", "定时对账"),
    ]

    order = models.ForeignKey(Order, on_delete=models.CASCADE, related_name="payments")
    trade_no = models.CharField("支付宝交易号", max_length=64, blank=True)
    amount = models.DecimalField("支付金额", max_digits=12, decimal_places=2)
    status = models.CharField("支付状态", max_length=20)
    source = models.CharField("记录来源", max_length=20, choices=SOURCE_CHOICES)
    raw_data = models.JSONField("原始数据", default=dict)
    created_at = models.DateTimeField("创建时间", auto_now_add=True)

    class Meta:
        app_label = "shop"
        db_table = "shop_payment_record"
        ordering = ["-created_at"]
        verbose_name = "支付流水"
        verbose_name_plural = "支付流水"
        indexes = [
            models.Index(fields=["order"]),
            models.Index(fields=["trade_no"]),
        ]

    def __str__(self):
        return f"{self.order.order_no} - {self.amount}"


@receiver([post_save, post_delete], sender=Review)
def invalidate_review_summary_cache_on_change(sender, instance, **kwargs):
    """评价保存或删除后使评分汇总缓存失效（覆盖 Admin 编辑/删除兜底）"""
    from .services import invalidate_review_summary_cache

    invalidate_review_summary_cache()
