<template>
  <div class="after-sale-view">
    <el-card shadow="never" class="after-sale-card">
      <template #header>
        <div class="header-wrapper">
          <span>我的售后</span>
          <div class="header-filters">
            <el-select
              v-model="statusFilter"
              placeholder="全部状态"
              clearable
              style="width: 150px"
              @change="handleFilterChange"
            >
              <el-option label="全部状态" value="" />
              <el-option
                v-for="(label, value) in statusLabels"
                :key="value"
                :label="label"
                :value="value"
              />
            </el-select>
            <el-button @click="router.push('/profiles/orders')">我的订单</el-button>
          </div>
        </div>
      </template>

      <div v-loading="loading" class="list-wrapper">
        <template v-if="list.length > 0">
          <div
            v-for="item in list"
            :key="item.after_sale_no"
            class="after-sale-item"
            @click="goDetail(item)"
          >
            <div class="item-header">
              <span class="after-sale-no">售后单号：{{ item.after_sale_no }}</span>
              <el-tag :type="statusType(item.status)" size="small">
                {{ item.status_display || statusLabel(item.status) }}
              </el-tag>
            </div>

            <div class="item-body">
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
                <span class="item-type">{{ item.type_display || typeLabel(item.type) }}</span>
                <p class="item-reason">原因：{{ item.reason }}</p>
                <p class="item-remark" v-if="item.admin_remark">
                  处理备注：{{ item.admin_remark }}
                </p>
              </div>
              <div class="item-right">
                <div v-if="item.refund_amount" class="refund-amount">
                  ¥{{ item.refund_amount }}
                </div>
                <div class="created-at">{{ formatTime(item.created_at) }}</div>
                <div class="item-actions">
                  <el-button
                    v-if="canCancel(item)"
                    size="small"
                    plain
                    @click.stop="handleCancel(item)"
                  >
                    撤销
                  </el-button>
                  <el-button
                    v-if="item.status === 'returning'"
                    size="small"
                    type="primary"
                    plain
                    @click.stop="goDetail(item)"
                  >
                    填写退回物流
                  </el-button>
                </div>
              </div>
            </div>
          </div>

          <div v-if="nextUrl" class="load-more">
            <el-button :loading="loadingMore" @click="loadMore">加载更多</el-button>
          </div>
        </template>

        <el-empty v-else-if="!loading" description="暂无售后记录" :image-size="80" />
      </div>
    </el-card>
  </div>
</template>

<script setup>
/**
 * AfterSaleView.vue - 我的售后列表页
 *
 * 核心职责：
 * 1. 游标分页展示当前用户的售后单，支持按状态筛选
 * 2. 支持下单撤销与跳转售后详情（填写退回物流、查看进度）
 */
import { ref, onMounted } from 'vue'
import { useRouter } from 'vue-router'
import { ElMessage, ElMessageBox } from 'element-plus'
import { ShoppingBag } from '@element-plus/icons-vue'
import { getAfterSales, cancelAfterSale } from '@/api/shop'

const router = useRouter()

const loading = ref(false)
const loadingMore = ref(false)
const statusFilter = ref('')
const list = ref([])
const nextUrl = ref(null)
const cursor = ref(null)

const statusLabels = {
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

const statusTypes = {
  applying: 'warning',
  approved: 'primary',
  rejected: 'danger',
  returning: 'info',
  returned: 'info',
  refunding: 'warning',
  refunded: 'success',
  reshipping: 'primary',
  reshipped: 'success',
  closed: 'info',
}

const typeLabels = {
  refund_only: '仅退款',
  return_refund: '退货退款',
  exchange: '换货',
}

const statusLabel = (status) => statusLabels[status] || status
const statusType = (status) => statusTypes[status] || 'info'
const typeLabel = (type) => typeLabels[type] || type

const canCancel = (item) => ['applying', 'approved'].includes(item.status)

const formatTime = (value) => {
  if (!value) return ''
  const date = new Date(value)
  if (Number.isNaN(date.getTime())) return value
  return date.toLocaleString('zh-CN', { hour12: false })
}

const extractCursor = (url) => {
  if (!url) return null
  const query = url.split('?')[1]
  if (!query) return null
  return new URLSearchParams(query).get('cursor')
}

const loadList = async (reset = true) => {
  if (reset) {
    loading.value = true
    cursor.value = null
  } else {
    loadingMore.value = true
  }
  try {
    const params = {}
    if (statusFilter.value) params.status = statusFilter.value
    if (!reset && cursor.value) params.cursor = cursor.value
    const res = await getAfterSales(params)
    if (res.code === 100) {
      const data = res.data || {}
      const results = data.results || []
      list.value = reset ? results : [...list.value, ...results]
      nextUrl.value = data.next || null
      cursor.value = extractCursor(data.next)
    }
  } catch (error) {
    ElMessage.error('加载售后列表失败')
  } finally {
    loading.value = false
    loadingMore.value = false
  }
}

const loadMore = () => {
  if (!nextUrl.value) return
  loadList(false)
}

const handleFilterChange = () => {
  loadList(true)
}

const handleCancel = async (item) => {
  try {
    await ElMessageBox.confirm('确定要撤销该售后申请吗？', '提示', {
      confirmButtonText: '确定',
      cancelButtonText: '取消',
      type: 'warning',
    })
  } catch (error) {
    return
  }
  try {
    const res = await cancelAfterSale(item.after_sale_no)
    if (res.code === 100) {
      ElMessage.success('已撤销')
      loadList(true)
    } else {
      ElMessage.error(res.msg || '撤销失败')
    }
  } catch (error) {
    ElMessage.error(error?.response?.data?.msg || '撤销失败')
  }
}

const goDetail = (item) => {
  router.push(`/profiles/after-sales/${item.after_sale_no}`)
}

onMounted(() => {
  loadList(true)
})
</script>

<style scoped>
.after-sale-view {
  padding: 20px;
}

.after-sale-card {
  border-radius: 8px;
}

.header-wrapper {
  display: flex;
  justify-content: space-between;
  align-items: center;
  gap: 12px;
  flex-wrap: wrap;
}

.header-filters {
  display: flex;
  align-items: center;
  gap: 10px;
}

.list-wrapper {
  min-height: 120px;
}

.after-sale-item {
  border: 1px solid #e4e7ed;
  border-radius: 8px;
  overflow: hidden;
  margin-bottom: 14px;
  cursor: pointer;
  transition: box-shadow 0.2s;
}

.after-sale-item:hover {
  box-shadow: 0 2px 10px rgba(0, 0, 0, 0.06);
}

.item-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  padding: 10px 14px;
  background: #f5f7fa;
}

.after-sale-no {
  font-size: 13px;
  color: #606266;
}

.item-body {
  display: flex;
  gap: 12px;
  padding: 12px 14px;
}

.item-image {
  width: 72px;
  height: 72px;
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
  min-width: 0;
}

.item-name {
  margin: 0 0 4px;
  font-size: 14px;
  font-weight: 600;
  color: #303133;
}

.item-type {
  display: inline-block;
  font-size: 12px;
  color: #409eff;
  background: #ecf5ff;
  padding: 1px 8px;
  border-radius: 10px;
  margin-bottom: 6px;
}

.item-reason,
.item-remark {
  margin: 2px 0;
  font-size: 13px;
  color: #606266;
}

.item-remark {
  color: #909399;
}

.item-right {
  display: flex;
  flex-direction: column;
  align-items: flex-end;
  gap: 6px;
  flex-shrink: 0;
}

.refund-amount {
  font-size: 15px;
  font-weight: 600;
  color: #f56c6c;
}

.created-at {
  font-size: 12px;
  color: #909399;
}

.item-actions {
  display: flex;
  gap: 6px;
}

.load-more {
  display: flex;
  justify-content: center;
  padding: 8px 0;
}

@media (max-width: 768px) {
  .after-sale-view {
    padding: 12px 8px;
  }

  .item-body {
    flex-wrap: wrap;
  }

  .item-right {
    width: 100%;
    flex-direction: row;
    justify-content: space-between;
    align-items: center;
  }
}
</style>
