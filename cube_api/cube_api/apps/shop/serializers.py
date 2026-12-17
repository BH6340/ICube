"""
商城模块序列化器

定义商品、分类、购物车、订单的数据序列化和验证逻辑，包括：
    - ProductCategorySerializer: 分类树形结构序列化
    - ProductListSerializer: 商品列表轻量序列化
    - ProductDetailSerializer: 商品详情完整序列化
    - CartSerializer: 购物车序列化（含商品信息）
    - CartCreateSerializer: 购物车创建验证
    - ReviewSerializer: 评价序列化（匿名脱敏、图片 URL）
    - ReviewCreateSerializer: 评价创建验证（评分范围、图片数量）
    - AfterSaleSerializer: 售后单序列化（含进度节点）
    - AfterSaleCreateSerializer: 售后申请创建验证
    - AfterSaleReturnSerializer: 退回物流填写验证
    - OrderSerializer: 订单序列化（含明细）
    - OrderCreateSerializer: 订单创建验证

设计特点：
    - **双重序列化器策略**：列表页轻量、详情页完整，减少数据传输
    - **嵌套序列化**：订单包含订单明细，分类包含子分类
    - **自定义验证**：购物车创建时验证商品上架状态和库存
"""

from datetime import timedelta
from decimal import Decimal

from django.conf import settings
from rest_framework import serializers

from cube_api.utils.image_url import build_image_url

from .models import Address, AfterSale, Cart, Order, OrderItem, Product, ProductCategory, Review, Shipment
from .services import get_after_sale_progress


class ProductCategorySerializer(serializers.ModelSerializer):
    """
    商品分类序列化器

    支持树形结构递归序列化，子分类通过 SerializerMethodField 获取。

    设计要点：
        - **递归序列化**：children 字段通过 get_children 方法递归序列化子分类
        - **完整字段**：包含分类的所有属性
    """

    children = serializers.SerializerMethodField()

    class Meta:
        model = ProductCategory
        fields = ["id", "name", "parent", "icon", "sort_order", "description", "children"]

    def get_children(self, obj):
        """递归获取并序列化子分类"""
        children = obj.children.all()
        return ProductCategorySerializer(children, many=True).data


class ProductListSerializer(serializers.ModelSerializer):
    """
    商品列表序列化器（轻量）

    用于商品列表页，只返回关键信息，减少数据传输量。

    设计要点：
        - **轻量字段**：不含完整描述等大字段
        - **分类名称**：通过 source 指定获取分类名称
    """

    category_name = serializers.CharField(source="category.name", read_only=True)
    thumbnail = serializers.SerializerMethodField()
    images = serializers.SerializerMethodField()

    class Meta:
        model = Product
        fields = [
            "id",
            "name",
            "price",
            "original_price",
            "stock",
            "images",
            "thumbnail",
            "is_on_sale",
            "sales_count",
            "rating_avg",
            "rating_count",
            "category",
            "category_name",
            "specs",
            "created_at",
        ]

    def get_thumbnail(self, obj):
        return build_image_url(obj.thumbnail)

    def get_images(self, obj):
        return [build_image_url(img) for img in (obj.images or [])]


class ProductDetailSerializer(serializers.ModelSerializer):
    """
    商品详情序列化器（完整）

    用于商品详情页，返回完整的商品信息。

    设计要点：
        - **完整字段**：包含 description 和 updated_at 等详情字段
        - **分类名称**：通过 source 指定获取分类名称
    """

    category_name = serializers.CharField(source="category.name", read_only=True)
    thumbnail = serializers.SerializerMethodField()
    images = serializers.SerializerMethodField()

    class Meta:
        model = Product
        fields = [
            "id",
            "name",
            "description",
            "price",
            "original_price",
            "stock",
            "images",
            "thumbnail",
            "is_on_sale",
            "sales_count",
            "rating_avg",
            "rating_count",
            "review_count",
            "category",
            "category_name",
            "specs",
            "created_at",
            "updated_at",
        ]

    def get_thumbnail(self, obj):
        return build_image_url(obj.thumbnail)

    def get_images(self, obj):
        return [build_image_url(img) for img in (obj.images or [])]


class CartSerializer(serializers.ModelSerializer):
    """
    购物车序列化器

    包含商品详细信息，便于前端展示购物车列表。

    设计要点：
        - **商品信息**：通过 product_info SerializerMethodField 聚合商品详情
        - **规格展示**：selected_spec 直接返回 JSON 格式的规格信息
    """

    product_info = serializers.SerializerMethodField()

    class Meta:
        model = Cart
        fields = ["id", "product", "product_info", "quantity", "selected_spec", "created_at"]

    def get_product_info(self, obj):
        """聚合商品详情信息"""
        product = obj.product
        return {
            "id": product.id,
            "name": product.name,
            "price": str(product.price),
            "thumbnail": build_image_url(product.thumbnail) if product.thumbnail else None,
            "stock": product.stock,
            "specs": product.specs,
        }


class CartCreateSerializer(serializers.ModelSerializer):
    """
    购物车创建序列化器

    包含商品上架状态和库存的验证逻辑。

    设计要点：
        - **验证逻辑**：validate 方法验证商品是否上架、库存是否充足
        - **简化字段**：只包含 product、quantity、selected_spec 三个字段
    """

    class Meta:
        model = Cart
        fields = ["product", "quantity", "selected_spec"]

    def validate(self, attrs):
        """验证商品上架状态和库存"""
        product = attrs.get("product")
        quantity = attrs.get("quantity", 1)
        if not product.is_on_sale:
            raise serializers.ValidationError("商品已下架")
        if quantity > product.stock:
            raise serializers.ValidationError("库存不足")
        return attrs


class OrderItemSerializer(serializers.ModelSerializer):
    """
    订单明细序列化器

    序列化订单中的每个商品项，包含商品名称和图片。

    设计要点：
        - **商品信息**：通过 source 获取商品名称，通过 SerializerMethodField 获取图片
        - **快照数据**：price 和 selected_spec 是下单时的快照，不受后续变动影响
    """

    product_name = serializers.CharField(source="product.name", read_only=True)
    product_image = serializers.SerializerMethodField()
    is_reviewed = serializers.SerializerMethodField()

    class Meta:
        model = OrderItem
        fields = [
            "id",
            "product",
            "product_name",
            "product_image",
            "price",
            "quantity",
            "selected_spec",
            "is_reviewed",
        ]

    def get_product_image(self, obj):
        """获取商品缩略图 URL"""
        return build_image_url(obj.product.thumbnail) if obj.product.thumbnail else None

    def get_is_reviewed(self, obj):
        """是否已评价（依赖 queryset 的 prefetch_related('items__review') 避免额外查询）"""
        try:
            return obj.review is not None
        except Review.DoesNotExist:
            return False


class ShipmentSerializer(serializers.ModelSerializer):
    """
    发货单序列化器

    物流轨迹由 /orders/{id}/logistics/ 单独返回，这里只提供发货单基础信息。
    """

    class Meta:
        model = Shipment
        fields = ["id", "shipment_type", "company", "tracking_no", "shipped_at", "status"]


class ReviewSerializer(serializers.ModelSerializer):
    """
    评价序列化器

    匿名评价隐藏用户信息；图片直接返回上传接口生成的 URL。
    """

    user_name = serializers.SerializerMethodField()
    user_avatar = serializers.SerializerMethodField()
    product_name = serializers.CharField(source="product.name", read_only=True)

    class Meta:
        model = Review
        fields = [
            "id",
            "order_item",
            "product",
            "product_name",
            "rating",
            "content",
            "images",
            "is_anonymous",
            "reply",
            "user_name",
            "user_avatar",
            "created_at",
        ]

    def get_user_name(self, obj):
        """匿名评价不暴露用户名"""
        return "匿名用户" if obj.is_anonymous else obj.user.username

    def get_user_avatar(self, obj):
        """匿名评价不暴露头像"""
        if obj.is_anonymous or not obj.user.image:
            return None
        return build_image_url(obj.user.image)


class ReviewCreateSerializer(serializers.Serializer):
    """
    评价创建序列化器

    校验评分范围与图片数量；订单状态与归属由服务层校验。
    """

    order_item = serializers.IntegerField()
    rating = serializers.IntegerField(min_value=1, max_value=5)
    content = serializers.CharField(required=False, allow_blank=True, max_length=1000)
    images = serializers.ListField(child=serializers.CharField(), required=False)
    is_anonymous = serializers.BooleanField(required=False, default=False)

    def validate_images(self, images):
        """评价图片数量不超过 SHOP_MAX_REVIEW_IMAGES"""
        if len(images) > settings.SHOP_MAX_REVIEW_IMAGES:
            raise serializers.ValidationError(f"最多上传 {settings.SHOP_MAX_REVIEW_IMAGES} 张图片")
        return images


class AfterSaleSerializer(serializers.ModelSerializer):
    """
    售后单序列化器

    返回售后单基础信息、类型/状态中文展示以及按类型生成的进度节点。
    """

    order_no = serializers.CharField(source="order.order_no", read_only=True)
    product_name = serializers.CharField(source="order_item.product.name", read_only=True)
    product_image = serializers.SerializerMethodField()
    type_display = serializers.CharField(source="get_type_display", read_only=True)
    status_display = serializers.CharField(source="get_status_display", read_only=True)
    progress = serializers.SerializerMethodField()

    class Meta:
        model = AfterSale
        fields = [
            "id",
            "after_sale_no",
            "order",
            "order_no",
            "order_item",
            "product_name",
            "product_image",
            "type",
            "type_display",
            "reason",
            "description",
            "images",
            "refund_amount",
            "status",
            "status_display",
            "return_company",
            "return_tracking_no",
            "admin_remark",
            "alipay_refund_no",
            "progress",
            "created_at",
            "updated_at",
            "closed_at",
        ]

    def get_product_image(self, obj):
        """订单项商品缩略图 URL"""
        thumbnail = obj.order_item.product.thumbnail
        return build_image_url(thumbnail) if thumbnail else None

    def get_progress(self, obj):
        """售后进度节点"""
        return get_after_sale_progress(obj)


class AfterSaleCreateSerializer(serializers.Serializer):
    """
    售后申请创建序列化器

    校验售后类型、原因与可选退款金额；订单状态与归属由服务层校验。
    """

    order_item = serializers.IntegerField()
    type = serializers.ChoiceField(choices=["refund_only", "return_refund", "exchange"])
    reason = serializers.CharField(max_length=100)
    description = serializers.CharField(required=False, allow_blank=True)
    images = serializers.ListField(child=serializers.CharField(), required=False)
    refund_amount = serializers.DecimalField(
        max_digits=10, decimal_places=2, required=False, allow_null=True, min_value=Decimal("0.01")
    )


class AfterSaleReturnSerializer(serializers.Serializer):
    """
    退回物流填写序列化器
    """

    return_company = serializers.CharField(max_length=50)
    return_tracking_no = serializers.CharField(max_length=40)


class OrderSerializer(serializers.ModelSerializer):
    """
    订单序列化器

    包含订单明细与发货单，返回完整的订单信息。

    设计要点：
        - **嵌套序列化**：items 字段使用 OrderItemSerializer 序列化订单明细
        - **发货记录**：shipments 支持一个订单多次发货（换货重发）
        - **完整字段**：包含所有状态时间戳和地址信息
    """

    items = OrderItemSerializer(many=True, read_only=True)
    shipments = ShipmentSerializer(many=True, read_only=True)
    items_count = serializers.SerializerMethodField()
    auto_close_at = serializers.SerializerMethodField()

    class Meta:
        model = Order
        fields = [
            "id",
            "order_no",
            "total_amount",
            "status",
            "address",
            "items",
            "items_count",
            "shipments",
            "after_sale_status",
            "created_at",
            "paid_at",
            "shipped_at",
            "completed_at",
            "auto_confirm_at",
            "auto_close_at",
        ]

    def get_items_count(self, obj):
        """订单商品件数（依赖 queryset 的 prefetch_related 避免额外查询）"""
        return obj.items.count()

    def get_auto_close_at(self, obj):
        """待付款订单的自动关闭时间（供前端展示支付倒计时）"""
        if obj.status != "pending":
            return None
        return (obj.created_at + timedelta(minutes=settings.SHOP_AUTO_CLOSE_MINUTES)).isoformat()


class OrderCreateSerializer(serializers.Serializer):
    """
    订单创建序列化器

    验证购物车 ID 和收货地址，不基于模型定义。

    设计要点：
        - **自定义字段**：cart_ids（购物车 ID 列表）和 address（收货地址字典）
        - **权限验证**：validate_cart_ids 验证购物车商品属于当前用户
    """

    cart_ids = serializers.ListField(child=serializers.IntegerField())
    address = serializers.DictField()

    def validate_cart_ids(self, cart_ids):
        """验证购物车商品存在且属于当前用户"""
        user = self.context["request"].user
        carts = Cart.objects.filter(id__in=cart_ids, user=user)
        if not carts.exists():
            raise serializers.ValidationError("购物车商品不存在")
        return cart_ids


class AddressSerializer(serializers.ModelSerializer):
    """
    收货地址序列化器

    序列化收货地址信息，包含完整地址和默认状态。

    设计要点：
        - **完整字段**：包含省市区和详细地址的所有字段
        - **默认标识**：is_default 字段标识默认地址
        - **只读字段**：full_address 通过 property 方法生成完整地址字符串
    """

    full_address = serializers.CharField(read_only=True)

    class Meta:
        model = Address
        fields = [
            "id",
            "name",
            "phone",
            "province",
            "city",
            "district",
            "detail",
            "is_default",
            "sort_order",
            "full_address",
            "created_at",
            "updated_at",
        ]
        read_only_fields = ["id", "created_at", "updated_at"]
