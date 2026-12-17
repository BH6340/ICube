<template>
  <div class="order-detail-view" v-loading="loading">
    <div class="top-bar">
      <el-button link @click="goBack">← 返回我的订单</el-button>
    </div>

    <template v-if="order">
      <el-card shadow="never" class="status-card">
        <div class="status-row">
          <div class="status-main">
            <div class="order-no">订单号：{{ order.order_no }}</div>
            <div class="status-line">
              <el-tag :type="statusType(order.status)" size="small">
                {{ statusLabel(order.status) }}
              </el-tag>
              <span v-if="order.after_sale_status" class="after-sale-tip">
                售后状态：{{ afterSaleLabel(order.after_sale_status) }}
              </span>
            </div>
          </div>
          <div class="countdown-area">
            <template v-if="order.status === 'pending'">
              <span class="countdown-label">支付剩余时间</span>
              <span class="countdown-value">{{ countdownText }}</span>
            </template>
            <template v-else-if="order.status === 'shipped' && confirmRemainText">
              <span class="countdown-tip">预计 {{ confirmRemainText }} 后自动确认收货</span>
            </template>
          </div>
        </div>
      </el-card>

      <el-card v-if="shipment" shadow="never" class="section-card">
        <template #header>
          <span>物流信息</span>
        </template>
        <div class="shipment-info">
          <span class="company">{{ shipment.company }}</span>
          <span class="tracking-no">运单号：{{ shipment.tracking_no }}</span>
          <el-tag size="small" type="info">{{ shipmentTypeLabel(shipment.shipment_type) }}</el-tag>
        </div>
        <el-timeline v-if="logisticsNodes.length">
          <el-timeline-item
            v-for="(node, idx) in logisticsNodes"
            :key="`${node.time}-${idx}`"
            :timestamp="formatTime(node.time)"
            :type="idx === 0 ? 'primary' : ''"
          >
            <div class="node-title">{{ node.title }}</div>
            <div class="node-desc">{{ node.description }}</div>
          </el-timeline-item>
        </el-timeline>
        <el-empty v-else description="暂无物流轨迹" :image-size="60" />
      </el-card>

      <el-card v-if="address" shadow="never" class="section-card">
        <template #header>
          <span>收货地址</span>
        </template>
        <div class="address-content">
          <div class="address-line">
            <span class="address-name">{{ address.name }}</span>
            <span class="address-phone">{{ address.phone }}</span>
          </div>
          <div class="address-detail">{{ fullAddress }}</div>
        </div>
      </el-card>

      <el-card shadow="never" class="section-card">
        <template #header>
          <span>商品清单</span>
        </template>
        <div class="items-list">
          <div v-for="item in order.items" :key="item.id" class="item-row">
            <div class="item-image">
              <img v-if="item.product_image" :src="item.product_image" :alt="item.product_name" />
              <div v-else class="placeholder">
                <el-icon size="24" color="#ccc">
                  <ShoppingBag />
                </el-icon>
              </div>
            </div>
            <div class="item-info">
              <h4 class="item-name">{{ item.product_name }}</h4>
              <span
                v-if="item.selected_spec && Object.keys(item.selected_spec).length"
                class="item-spec"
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
                <el-button v-else size="small" type="primary" plain @click="goReview(item)">
                  评价
                </el-button>
              </template>
              <el-button
                v-if="canApplyAfterSale"
                size="small"
                plain
                @click="goAfterSaleApply(item)"
              >
                申请售后
              </el-button>
            </div>
          </div>
        </div>
        <div class="total-row">
          <span>合计：</span>
          <span class="total-price">¥{{ order.total_amount }}</span>
        </div>
      </el-card>

      <div class="bottom-actions">
        <template v-if="order.status === 'pending'">
          <el-button type="primary" @click="handlePay">去支付</el-button>
          <el-button @click="handleCancel">取消订单</el-button>
        </template>
        <template v-else-if="order.status === 'paid'">
          <el-button @click="handleCancel">取消订单</el-button>
        </template>
        <template v-else-if="order.status === 'shipped'">
          <el-button type="primary" @click="handleComplete">确认收货</el-button>
        </template>
        <template v-else-if="order.status === 'completed' || order.status === 'cancelled'">
          <el-button type="danger" plain @click="handleDelete">删除订单</el-button>
        </template>
        <el-button plain @click="router.push('/profiles/after-sales')">我的售后</el-button>
      </div>
    </template>

    <el-empty v-else-if="!loading" description="订单不存在或已被删除" :image-size="80" />
  </div>
</template>

<script setup>
/**
 * OrderDetailView.vue - 订单详情页
 *
 * 核心职责：
 * 1. 展示订单状态、商品清单、收货地址、金额与操作按钮
 * 2. 展示物流时间轴（由后端按发货时间推导）
 * 3. 待付款订单显示支付倒计时，待收货订单显示自动确认收货倒计时
 * 4. 支持评价、申请售后、支付、取消、确认收货、删除订单入口
 */
import { ref, computed, onMounted, onBeforeUnmount } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { ElMessage, ElMessageBox } from 'element-plus'
import { ShoppingBag } from '@element-plus/icons-vue'
import {
  getOrderDetail,
  getOrderLogistics,
  cancelOrder,
  completeOrder,
  deleteOrder,
} from '@/api/shop'

const route = useRoute()
const router = useRouter()

const loading = ref(false)
const order = ref(null)
const shipment = ref(null)
const logisticsNodes = ref([])
const now = ref(Date.now())
let timer = null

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

const statusLabel = (status) => statusLabels[status] || status
const statusType = (status) => statusTypes[status] || 'default'
const afterSaleLabel = (status) => afterSaleLabels[status] || status

const address = computed(() => order.value?.address || null)
const fullAddress = computed(() => {
  const addr = address.value
  if (!addr) return ''
  return `${addr.province || ''}${addr.city || ''}${addr.district || ''}${addr.detail || ''}`
})

const canApplyAfterSale = computed(() => {
  const status = order.value?.status
  return ['paid', 'shipped', 'completed'].includes(status)
})

const pad = (num) => String(num).padStart(2, '0')

// 待付款支付倒计时
const countdownText = computed(() => {
  const target = order.value?.auto_close_at
  if (!target) return ''
  const diff = new Date(target).getTime() - now.value
  if (diff <= 0) return '已超时'
  const totalSeconds = Math.floor(diff / 1000)
  const hours = Math.floor(totalSeconds / 3600)
  const minutes = Math.floor((totalSeconds % 3600) / 60)
  const seconds = totalSeconds % 60
  return `${pad(hours)}:${pad(minutes)}:${pad(seconds)}`
})

// 待收货自动确认剩余时间
const confirmRemainText = computed(() => {
  const target = order.value?.auto_confirm_at
  if (!target) return ''
  const diff = new Date(target).getTime() - now.value
  if (diff <= 0) return '即将'
  const totalMinutes = Math.floor(diff / 60000)
  const hours = Math.floor(totalMinutes / 60)
  const minutes = totalMinutes % 60
  if (hours > 0) return `${hours} 小时 ${minutes} 分钟`
  return `${minutes} 分钟`
})

const shipmentTypeLabel = (type) => (type === 'exchange' ? '换货重发' : '首次发货')

const formatSpec = (spec) => {
  return Object.entries(spec)
    .map(([k, v]) => `${k}: ${v}`)
    .join(' / ')
}

const formatTime = (value) => {
  if (!value) return ''
  const date = new Date(value)
  if (Number.isNaN(date.getTime())) return value
  return date.toLocaleString('zh-CN', { hour12: false })
}

const loadOrder = async () => {
  loading.value = true
  try {
    const res = await getOrderDetail(route.params.orderNo)
    if (res.code === 100) {
      order.value = res.data
      const shipments = res.data.shipments || []
      if (shipments.length > 0) {
        const sorted = [...shipments].sort(
          (a, b) => new Date(b.shipped_at).getTime() - new Date(a.shipped_at).getTime()
        )
        shipment.value = sorted[0]
        await loadLogistics(res.data.id)
      }
    }
  } catch (error) {
    ElMessage.error('加载订单详情失败')
  } finally {
    loading.value = false
  }
}

const loadLogistics = async (orderId) => {
  try {
    const res = await getOrderLogistics(orderId)
    if (res.code === 100) {
      shipment.value = res.data.shipment || shipment.value
      logisticsNodes.value = res.data.nodes || []
    }
  } catch (error) {
    console.error('加载物流轨迹失败', error)
  }
}

const handlePay = () => {
  router.push(`/shop/pay/${order.value.order_no}`)
}

const handleCancel = async () => {
  try {
    await ElMessageBox.confirm('确定要取消该订单吗？取消后库存将回滚。', '提示', {
      confirmButtonText: '确定',
      cancelButtonText: '再想想',
      type: 'warning',
    })
  } catch (error) {
    return
  }
  try {
    const res = await cancelOrder(order.value.id)
    if (res.code === 100) {
      ElMessage.success('取消成功')
      loadOrder()
    }
  } catch (error) {
    ElMessage.error('取消失败')
  }
}

const handleComplete = async () => {
  try {
    await ElMessageBox.confirm('确认已收到商品？确认后订单将完成。', '确认收货', {
      confirmButtonText: '确认收货',
      cancelButtonText: '取消',
      type: 'info',
    })
  } catch (error) {
    return
  }
  try {
    const res = await completeOrder(order.value.id)
    if (res.code === 100) {
      ElMessage.success('确认收货成功')
      loadOrder()
    }
  } catch (error) {
    ElMessage.error('操作失败')
  }
}

const handleDelete = async () => {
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
    const res = await deleteOrder(order.value.id)
    if (res.code === 100) {
      ElMessage.success('删除成功')
      router.replace('/profiles/orders')
    }
  } catch (error) {
    ElMessage.error('删除失败')
  }
}

const goReview = (item) => {
  router.push({
    path: `/shop/review/${item.id}`,
    query: { orderId: order.value.id },
  })
}

const goAfterSaleApply = (item) => {
  router.push({
    path: `/shop/after-sale/apply/${item.id}`,
    query: { orderId: order.value.id },
  })
}

const goBack = () => {
  router.push('/profiles/orders')
}

onMounted(() => {
  loadOrder()
  timer = setInterval(() => {
    now.value = Date.now()
  }, 1000)
})

onBeforeUnmount(() => {
  if (timer) {
    clearInterval(timer)
    timer = null
  }
})
</script>

<style scoped>
.order-detail-view {
  padding: 20px;
  max-width: 1000px;
  margin: 0 auto;
}

.top-bar {
  margin-bottom: 12px;
}

.section-card,
.status-card {
  border-radius: 8px;
  margin-bottom: 16px;
}

.status-row {
  display: flex;
  justify-content: space-between;
  align-items: center;
  gap: 16px;
}

.order-no {
  font-size: 15px;
  font-weight: 600;
  color: #303133;
  margin-bottom: 8px;
}

.status-line {
  display: flex;
  align-items: center;
  gap: 10px;
  flex-wrap: wrap;
}

.after-sale-tip {
  font-size: 13px;
  color: #e6a23c;
}

.countdown-area {
  text-align: right;
}

.countdown-label {
  font-size: 13px;
  color: #909399;
  margin-right: 8px;
}

.countdown-value {
  font-size: 20px;
  font-weight: 700;
  color: #e6a23c;
  font-variant-numeric: tabular-nums;
}

.countdown-tip {
  font-size: 13px;
  color: #606266;
}

.shipment-info {
  display: flex;
  align-items: center;
  gap: 14px;
  flex-wrap: wrap;
  margin-bottom: 16px;
}

.company {
  font-weight: 600;
  color: #303133;
}

.tracking-no {
  font-size: 13px;
  color: #606266;
}

.node-title {
  font-size: 14px;
  font-weight: 600;
  color: #303133;
  margin-bottom: 4px;
}

.node-desc {
  font-size: 13px;
  color: #909399;
}

.address-line {
  display: flex;
  align-items: center;
  gap: 12px;
  margin-bottom: 6px;
}

.address-name {
  font-size: 15px;
  font-weight: 600;
  color: #303133;
}

.address-phone {
  font-size: 13px;
  color: #606266;
}

.address-detail {
  font-size: 13px;
  color: #606266;
  line-height: 1.6;
}

.items-list {
  display: flex;
  flex-direction: column;
}

.item-row {
  display: flex;
  gap: 12px;
  padding: 12px 0;
  border-bottom: 1px dashed #e4e7ed;
}

.item-row:last-child {
  border-bottom: none;
}

.item-image {
  width: 76px;
  height: 76px;
  background: #f5f7fa;
  border-radius: 4px;
  overflow: hidden;
  flex-shrink: 0;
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
}

.item-name {
  margin: 0 0 4px;
  font-size: 14px;
  font-weight: 500;
  color: #303133;
}

.item-spec {
  font-size: 12px;
  color: #909399;
  margin-bottom: 8px;
}

.item-price-row {
  display: flex;
  gap: 16px;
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
  align-items: flex-end;
  gap: 8px;
  justify-content: center;
}

.total-row {
  display: flex;
  justify-content: flex-end;
  align-items: center;
  gap: 6px;
  padding-top: 14px;
  margin-top: 6px;
  border-top: 1px solid #ebeef5;
  font-size: 14px;
  color: #606266;
}

.total-price {
  font-size: 20px;
  font-weight: 700;
  color: #f56c6c;
}

.bottom-actions {
  display: flex;
  justify-content: flex-end;
  gap: 10px;
  flex-wrap: wrap;
  padding: 8px 0 24px;
}

@media (max-width: 768px) {
  .order-detail-view {
    padding: 12px 8px;
  }

  .status-row {
    flex-direction: column;
    align-items: flex-start;
  }

  .countdown-area {
    text-align: left;
  }

  .item-row {
    flex-wrap: wrap;
  }

  .item-actions {
    flex-direction: row;
    width: 100%;
    justify-content: flex-end;
  }

  .bottom-actions {
    justify-content: stretch;
  }

  .bottom-actions .el-button {
    flex: 1;
  }
}
</style>
