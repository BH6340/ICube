<template>
  <div class="order-view">
    <el-card shadow="never" class="order-card">
      <template #header>
        <div class="header-wrapper">
          <span>我的订单</span>
          <el-tabs v-model="activeTab" class="order-tabs">
            <el-tab-pane label="全部" name="all" />
            <el-tab-pane label="待付款" name="pending" />
            <el-tab-pane label="待发货" name="paid" />
            <el-tab-pane label="待收货" name="shipped" />
            <el-tab-pane label="待评价" name="completed" />
            <el-tab-pane label="售后" name="after_sale" />
          </el-tabs>
        </div>
      </template>

      <div v-loading="loading">
        <div v-if="orderList.length > 0" class="order-list">
          <div v-for="order in orderList" :key="order.id" class="order-item">
            <div class="order-header" @click="goDetail(order)">
              <span class="order-no">订单号: {{ order.order_no }}</span>
              <div class="header-tags">
                <el-tag
                  v-if="order.after_sale_status"
                  size="small"
                  type="warning"
                  effect="plain"
                >
                  售后：{{ afterSaleLabel(order.after_sale_status) }}
                </el-tag>
                <el-tag :type="getStatusType(order.status)" size="small">{{
                  getStatusLabel(order.status)
                }}</el-tag>
              </div>
            </div>

            <div class="order-items">
              <div v-for="item in order.items" :key="item.id" class="order-item-row">
                <div class="item-image" @click="goDetail(order)">
                  <img v-if="item.product_image" :src="item.product_image" :alt="item.product_name" />
                  <div v-else class="placeholder">
                    <el-icon size="24" color="#ccc">
                      <ShoppingBag />
                    </el-icon>
                  </div>
                </div>
                <div class="item-info" @click="goDetail(order)">
                  <h4 class="item-name">{{ item.product_name }}</h4>
                  <span
                    class="item-spec"
                    v-if="item.selected_spec && Object.keys(item.selected_spec).length"
                  >
                    {{ formatSpec(item.selected_spec) }}
                  </span>
                  <div class="item-price-row">
                    <span class="item-price">¥{{ item.price }}</span>
                    <span class="item-quantity">x{{ item.quantity }}</span>
                  </div>
                </div>
                <div class="item-actions">
                  <template v-if="order.status === 'completed'">
                    <el-tag v-if="item.is_reviewed" type="info" size="small">已评价</el-tag>
                    <el-button
                      v-else
                      size="small"
                      type="primary"
                      link
                      @click.stop="goReview(order, item)"
                    >
                      评价
                    </el-button>
                  </template>
                  <el-button
                    v-if="canApplyAfterSale(order)"
                    size="small"
                    link
                    @click.stop="goAfterSaleApply(order, item)"
                  >
                    申请售后
                  </el-button>
                </div>
              </div>
            </div>

            <div class="order-footer">
              <span class="total"
                >合计: <span class="total-price">¥{{ order.total_amount }}</span></span
              >
              <div class="order-actions">
                <el-button size="small" @click="goDetail(order)">查看详情</el-button>
                <el-button
                  v-if="order.status === 'pending'"
                  size="small"
                  type="primary"
                  @click="handlePay(order)"
                  >支付</el-button
                >
                <el-button
                  v-if="order.status === 'pending' || order.status === 'paid'"
                  size="small"
                  type="info"
                  @click="handleCancel(order)"
                  >取消</el-button
                >
                <el-button
                  v-if="order.status === 'shipped'"
                  size="small"
                  type="primary"
                  @click="handleComplete(order)"
                  >确认收货</el-button
                >
                <el-button
                  v-if="order.after_sale_status"
                  size="small"
                  type="warning"
                  plain
                  @click="router.push('/profiles/after-sales')"
                  >查看售后</el-button
                >
                <el-button
                  v-if="order.status === 'cancelled' || order.status === 'completed'"
                  size="small"
                  type="danger"
                  link
                  @click="handleDelete(order)"
                  >删除</el-button
                >
              </div>
            </div>
          </div>
        </div>

        <el-empty v-else-if="!loading" description="暂无订单" :image-size="80" />
      </div>
    </el-card>
  </div>
</template>

<script setup>
/**
 * OrderView.vue - 我的订单页面
 *
 * 核心职责：
 * 1. 展示当前用户的订单列表，支持按状态筛选（全部/待付款/待发货/待收货/待评价/售后）
 * 2. 提供支付、取消、确认收货、删除等快捷操作
 * 3. 订单项支持评价与申请售后入口，已评价显示标识
 * 4. 点击订单进入详情页查看物流时间轴与完整信息
 */
import { ref, onMounted, watch } from 'vue'
import { ElMessage, ElMessageBox } from 'element-plus'
import { ShoppingBag } from '@element-plus/icons-vue'
import { useRouter } from 'vue-router'
import { getOrders, cancelOrder, completeOrder, deleteOrder } from '@/api/shop'

const router = useRouter()
const activeTab = ref('all')
const orderList = ref([])
const loading = ref(false)

const statusLabels = {
  pending: '待付款',
  paid: '待发货',
  shipped: '待收货',
  completed: '已完成',
  cancelled: '已取消',
  refunded: '已退款',
}

const statusTypes = {
  pending: 'warning',
  paid: 'primary',
  shipped: 'info',
  completed: 'success',
  cancelled: 'danger',
  refunded: 'warning',
}

const afterSaleLabels = {
  applying: '待审核',
  approved: '已同意',
  rejected: '已拒绝',
  returning: '待寄回',
  returned: '已寄回',
  refunding: '退款中',
  refunded: '已退款',
  reshipping: '换货待重发',
  reshipped: '换货已重发',
  closed: '已关闭',
}

const getStatusLabel = (status) => statusLabels[status] || status
const getStatusType = (status) => statusTypes[status] || 'default'
const afterSaleLabel = (status) => afterSaleLabels[status] || status

const canApplyAfterSale = (order) => {
  return ['paid', 'shipped', 'completed'].includes(order.status)
}

const formatSpec = (spec) => {
  return Object.entries(spec)
    .map(([k, v]) => `${k}: ${v}`)
    .join(' / ')
}

const goDetail = (order) => {
  router.push(`/shop/order/${order.order_no}`)
}

const goReview = (order, item) => {
  router.push({
    path: `/shop/review/${item.id}`,
    query: { orderId: order.id },
  })
}

const goAfterSaleApply = (order, item) => {
  router.push({
    path: `/shop/after-sale/apply/${item.id}`,
    query: { orderId: order.id },
  })
}

const handlePay = (order) => {
  router.push(`/shop/pay/${order.order_no}`)
}

const handleCancel = async (order) => {
  try {
    await ElMessageBox.confirm('确定要取消该订单吗？取消后库存将回滚。', '提示', {
      confirmButtonText: '确定',
      cancelButtonText: '取消',
      type: 'warning',
    })
  } catch (error) {
    return
  }
  try {
    const res = await cancelOrder(order.id)
    if (res.code === 100) {
      ElMessage.success('取消成功')
      loadOrders()
    }
  } catch (error) {
    ElMessage.error('取消失败')
  }
}

const handleComplete = async (order) => {
  try {
    await ElMessageBox.confirm('确认已收到商品？', '确认收货', {
      confirmButtonText: '确认收货',
      cancelButtonText: '取消',
      type: 'info',
    })
  } catch (error) {
    return
  }
  try {
    const res = await completeOrder(order.id)
    if (res.code === 100) {
      ElMessage.success('确认收货成功')
      loadOrders()
    }
  } catch (error) {
    ElMessage.error('操作失败')
  }
}

const handleDelete = async (order) => {
  try {
    await ElMessageBox.confirm('确定要删除该订单吗？删除后不可恢复。', '提示', {
      confirmButtonText: '确定',
      cancelButtonText: '取消',
      type: 'warning',
    })
  } catch (error) {
    return
  }
  try {
    const res = await deleteOrder(order.id)
    if (res.code === 100) {
      ElMessage.success('删除成功')
      loadOrders()
    }
  } catch (error) {
    ElMessage.error('删除失败')
  }
}

const loadOrders = async () => {
  const params = {}
  if (activeTab.value === 'after_sale') {
    params.after_sale = 1
  } else if (activeTab.value !== 'all') {
    params.status = activeTab.value
  }
  loading.value = true
  try {
    const res = await getOrders(params)
    if (res.code === 100) {
      orderList.value = res.data.results || res.data || []
    }
  } catch (error) {
    ElMessage.error('加载订单失败')
  } finally {
    loading.value = false
  }
}

watch(activeTab, () => {
  loadOrders()
})

onMounted(() => {
  loadOrders()
})
</script>

<style scoped>
.order-view {
  padding: 20px;
}

.order-card {
  border-radius: 8px;
}

.header-wrapper {
  display: flex;
  justify-content: space-between;
  align-items: center;
}

.order-tabs {
  margin-bottom: 0;
}

.order-list {
  display: flex;
  flex-direction: column;
  gap: 16px;
}

.order-item {
  border: 1px solid #e4e7ed;
  border-radius: 8px;
  overflow: hidden;
}

.order-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  padding: 12px 16px;
  background: #f5f7fa;
  cursor: pointer;
}

.order-no {
  font-size: 14px;
  color: #606266;
}

.header-tags {
  display: flex;
  align-items: center;
  gap: 6px;
  flex-wrap: wrap;
  justify-content: flex-end;
}

.order-items {
  padding: 12px 16px;
}

.order-item-row {
  display: flex;
  gap: 12px;
  padding: 10px 0;
  border-bottom: 1px dashed #e4e7ed;
}

.order-item-row:last-child {
  border-bottom: none;
}

.item-image {
  width: 80px;
  height: 80px;
  background: #f5f7fa;
  border-radius: 4px;
  overflow: hidden;
  flex-shrink: 0;
  cursor: pointer;
}

.item-image img {
  width: 100%;
  height: 100%;
  object-fit: cover;
}

.item-image .placeholder {
  display: flex;
  align-items: center;
  justify-content: center;
  height: 100%;
}

.item-info {
  flex: 1;
  display: flex;
  flex-direction: column;
  min-width: 0;
  cursor: pointer;
}

.item-name {
  font-size: 14px;
  font-weight: 500;
  color: #303133;
  margin: 0 0 4px 0;
}

.item-spec {
  font-size: 12px;
  color: #909399;
  margin-bottom: 8px;
}

.item-price-row {
  display: flex;
  gap: 14px;
  justify-content: flex-start;
  align-items: center;
  margin-top: auto;
}

.item-price {
  font-size: 14px;
  font-weight: 600;
  color: #f56c6c;
}

.item-quantity {
  font-size: 13px;
  color: #909399;
}

.item-actions {
  display: flex;
  flex-direction: column;
  justify-content: center;
  align-items: flex-end;
  gap: 6px;
  flex-shrink: 0;
}

.order-footer {
  display: flex;
  justify-content: space-between;
  align-items: center;
  padding: 12px 16px;
  background: #fafafa;
}

.total {
  font-size: 14px;
  color: #606266;
}

.total-price {
  font-size: 16px;
  font-weight: 700;
  color: #f56c6c;
}

.order-actions {
  display: flex;
  gap: 8px;
  flex-wrap: wrap;
  justify-content: flex-end;
}

/* 移动端适配 */
@media (max-width: 768px) {
  .order-view {
    padding: 12px 8px;
  }

  .header-wrapper {
    flex-direction: column;
    align-items: flex-start;
    gap: 10px;
  }

  .order-tabs :deep(.el-tabs__nav-wrap) {
    overflow-x: auto;
  }

  .order-tabs :deep(.el-tabs__nav) {
    min-width: max-content;
  }

  .order-header {
    flex-direction: column;
    align-items: flex-start;
    gap: 6px;
    padding: 10px 12px;
  }

  .header-tags {
    justify-content: flex-start;
  }

  .order-items {
    padding: 10px 12px;
  }

  .order-item-row {
    gap: 10px;
    padding: 8px 0;
  }

  .item-image {
    width: 64px;
    height: 64px;
  }

  .item-name {
    font-size: 13px;
  }

  .item-spec {
    font-size: 11px;
  }

  .order-footer {
    flex-direction: column;
    align-items: flex-start;
    gap: 10px;
    padding: 10px 12px;
  }

  .order-actions {
    width: 100%;
    justify-content: flex-end;
  }
}

@media (max-width: 480px) {
  .order-view {
    padding: 8px 4px;
  }

  .order-actions .el-button {
    padding: 8px 10px;
    font-size: 12px;
  }

  .item-price {
    font-size: 13px;
  }

  .total-price {
    font-size: 15px;
  }
}
</style>
