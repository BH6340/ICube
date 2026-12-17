<template>
  <div class="after-sale-detail-view" v-loading="loading">
    <div class="top-bar">
      <el-button link @click="goBack">← 返回我的售后</el-button>
    </div>

    <template v-if="detail">
      <el-card shadow="never" class="section-card">
        <div class="status-row">
          <div>
            <div class="after-sale-no">售后单号：{{ detail.after_sale_no }}</div>
            <div class="status-line">
              <el-tag :type="statusType(detail.status)" size="small">
                {{ detail.status_display || statusLabel(detail.status) }}
              </el-tag>
              <span class="type-text">{{ detail.type_display || typeLabel(detail.type) }}</span>
            </div>
          </div>
          <el-button
            v-if="detail.order_no"
            size="small"
            plain
            @click="router.push(`/shop/order/${detail.order_no}`)"
          >
            查看订单
          </el-button>
        </div>

        <div class="progress-steps">
          <div
            v-for="(step, idx) in detail.progress || []"
            :key="step.status"
            class="progress-step"
            :class="{ done: step.done, current: step.current }"
          >
            <div class="step-dot">{{ idx + 1 }}</div>
            <div class="step-label">{{ step.label }}</div>
          </div>
        </div>
      </el-card>

      <el-card shadow="never" class="section-card">
        <template #header>
          <span>售后商品</span>
        </template>
        <div class="product-summary">
          <div class="product-image">
            <img
              v-if="detail.product_image"
              :src="detail.product_image"
              :alt="detail.product_name"
            />
            <div v-else class="placeholder">
              <el-icon size="24" color="#ccc">
                <ShoppingBag />
              </el-icon>
            </div>
          </div>
          <div class="product-info">
            <h4 class="product-name">{{ detail.product_name }}</h4>
            <div v-if="detail.refund_amount" class="refund-line">
              退款金额：<span class="refund-amount">¥{{ detail.refund_amount }}</span>
            </div>
          </div>
        </div>
      </el-card>

      <el-card shadow="never" class="section-card">
        <template #header>
          <span>申请信息</span>
        </template>
        <div class="info-row">
          <span class="label">售后原因：</span>
          <span class="value">{{ detail.reason }}</span>
        </div>
        <div v-if="detail.description" class="info-row">
          <span class="label">问题描述：</span>
          <span class="value">{{ detail.description }}</span>
        </div>
        <div v-if="detail.images && detail.images.length" class="info-row">
          <span class="label">凭证图片：</span>
          <div class="image-list">
            <el-image
              v-for="(img, idx) in detail.images"
              :key="idx"
              :src="img"
              :preview-src-list="detail.images"
              :initial-index="idx"
              fit="cover"
              class="evidence-image"
              preview-teleported
            />
          </div>
        </div>
        <div class="info-row">
          <span class="label">申请时间：</span>
          <span class="value">{{ formatTime(detail.created_at) }}</span>
        </div>
        <div v-if="detail.closed_at" class="info-row">
          <span class="label">关闭时间：</span>
          <span class="value">{{ formatTime(detail.closed_at) }}</span>
        </div>
        <div v-if="detail.admin_remark" class="info-row">
          <span class="label">处理备注：</span>
          <span class="value">{{ detail.admin_remark }}</span>
        </div>
      </el-card>

      <el-card shadow="never" class="section-card">
        <template #header>
          <span>退回物流</span>
        </template>

        <template v-if="detail.return_company || detail.return_tracking_no">
          <div class="info-row">
            <span class="label">物流公司：</span>
            <span class="value">{{ detail.return_company }}</span>
          </div>
          <div class="info-row">
            <span class="label">运单号：</span>
            <span class="value">{{ detail.return_tracking_no }}</span>
          </div>
        </template>
        <el-form
          v-else-if="detail.status === 'returning'"
          :model="returnForm"
          label-position="top"
          class="return-form"
        >
          <el-form-item label="物流公司" required>
            <el-input v-model="returnForm.return_company" placeholder="如：顺丰速运" />
          </el-form-item>
          <el-form-item label="运单号" required>
            <el-input v-model="returnForm.return_tracking_no" placeholder="请输入退回运单号" />
          </el-form-item>
          <el-button type="primary" :loading="submittingReturn" @click="handleSubmitReturn">
            提交退回物流
          </el-button>
        </el-form>
        <el-empty v-else description="暂无退回物流信息" :image-size="60" />
      </el-card>

      <div class="bottom-actions">
        <el-button v-if="canCancel" @click="handleCancel">撤销售后</el-button>
      </div>
    </template>

    <el-empty v-else-if="!loading" description="售后单不存在" :image-size="80" />
  </div>
</template>

<script setup>
/**
 * AfterSaleDetailView.vue - 售后详情页
 *
 * 核心职责：
 * 1. 展示售后进度节点、商品与退款信息、退回物流与处理备注
 * 2. 待寄回阶段允许填写退回物流
 * 3. 待审核 / 已同意阶段允许撤销售后
 */
import { ref, reactive, computed, onMounted } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { ElMessage, ElMessageBox } from 'element-plus'
import { ShoppingBag } from '@element-plus/icons-vue'
import { getAfterSaleDetail, cancelAfterSale, submitAfterSaleReturn } from '@/api/shop'

const route = useRoute()
const router = useRouter()

const loading = ref(false)
const submittingReturn = ref(false)
const detail = ref(null)

const returnForm = reactive({
  return_company: '',
  return_tracking_no: '',
})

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

const canCancel = computed(() => {
  return ['applying', 'approved'].includes(detail.value?.status)
})

const formatTime = (value) => {
  if (!value) return ''
  const date = new Date(value)
  if (Number.isNaN(date.getTime())) return value
  return date.toLocaleString('zh-CN', { hour12: false })
}

const loadDetail = async () => {
  loading.value = true
  try {
    const res = await getAfterSaleDetail(route.params.afterSaleNo)
    if (res.code === 100) {
      detail.value = res.data
      returnForm.return_company = res.data.return_company || ''
      returnForm.return_tracking_no = res.data.return_tracking_no || ''
    }
  } catch (error) {
    ElMessage.error('加载售后详情失败')
  } finally {
    loading.value = false
  }
}

const handleCancel = async () => {
  try {
    await ElMessageBox.confirm('确定要撤销该售后申请吗？撤销后售后单将关闭。', '提示', {
      confirmButtonText: '确定',
      cancelButtonText: '取消',
      type: 'warning',
    })
  } catch (error) {
    return
  }
  try {
    const res = await cancelAfterSale(detail.value.after_sale_no)
    if (res.code === 100) {
      ElMessage.success('已撤销')
      loadDetail()
    } else {
      ElMessage.error(res.msg || '撤销失败')
    }
  } catch (error) {
    ElMessage.error(error?.response?.data?.msg || '撤销失败')
  }
}

const handleSubmitReturn = async () => {
  if (!returnForm.return_company.trim() || !returnForm.return_tracking_no.trim()) {
    ElMessage.warning('请填写完整的物流信息')
    return
  }
  submittingReturn.value = true
  try {
    const res = await submitAfterSaleReturn(detail.value.after_sale_no, {
      return_company: returnForm.return_company.trim(),
      return_tracking_no: returnForm.return_tracking_no.trim(),
    })
    if (res.code === 100) {
      ElMessage.success('退回物流已提交')
      loadDetail()
    } else {
      ElMessage.error(res.msg || '提交失败')
    }
  } catch (error) {
    ElMessage.error(error?.response?.data?.msg || '提交失败')
  } finally {
    submittingReturn.value = false
  }
}

const goBack = () => {
  router.push('/profiles/after-sales')
}

onMounted(() => {
  loadDetail()
})
</script>

<style scoped>
.after-sale-detail-view {
  padding: 20px;
  max-width: 900px;
  margin: 0 auto;
}

.top-bar {
  margin-bottom: 12px;
}

.section-card {
  border-radius: 8px;
  margin-bottom: 16px;
}

.status-row {
  display: flex;
  justify-content: space-between;
  align-items: flex-start;
  gap: 12px;
  margin-bottom: 20px;
}

.after-sale-no {
  font-size: 15px;
  font-weight: 600;
  color: #303133;
  margin-bottom: 8px;
}

.status-line {
  display: flex;
  align-items: center;
  gap: 10px;
}

.type-text {
  font-size: 13px;
  color: #606266;
}

.progress-steps {
  display: flex;
  align-items: flex-start;
  justify-content: space-between;
  gap: 6px;
  padding: 4px 0;
}

.progress-step {
  flex: 1;
  display: flex;
  flex-direction: column;
  align-items: center;
  position: relative;
  color: #c0c4cc;
}

.progress-step::before {
  content: '';
  position: absolute;
  top: 12px;
  left: -50%;
  width: 100%;
  height: 2px;
  background: #e4e7ed;
  z-index: 0;
}

.progress-step:first-child::before {
  display: none;
}

.progress-step.done::before {
  background: #67c23a;
}

.step-dot {
  width: 26px;
  height: 26px;
  border-radius: 50%;
  background: #fff;
  border: 2px solid #dcdfe6;
  display: flex;
  align-items: center;
  justify-content: center;
  font-size: 12px;
  font-weight: 600;
  position: relative;
  z-index: 1;
}

.progress-step.done .step-dot {
  border-color: #67c23a;
  color: #67c23a;
}

.progress-step.current .step-dot {
  background: #409eff;
  border-color: #409eff;
  color: #fff;
}

.step-label {
  margin-top: 8px;
  font-size: 12px;
  text-align: center;
  line-height: 1.4;
}

.progress-step.done .step-label {
  color: #606266;
}

.progress-step.current .step-label {
  color: #409eff;
  font-weight: 600;
}

.product-summary {
  display: flex;
  gap: 12px;
}

.product-image {
  width: 72px;
  height: 72px;
  background: #f5f7fa;
  border-radius: 4px;
  overflow: hidden;
  flex-shrink: 0;
}

.product-image img {
  width: 100%;
  height: 100%;
  object-fit: cover;
}

.product-image .placeholder {
  display: flex;
  align-items: center;
  justify-content: center;
  height: 100%;
}

.product-info {
  flex: 1;
  min-width: 0;
}

.product-name {
  margin: 0 0 8px;
  font-size: 14px;
  font-weight: 600;
  color: #303133;
}

.refund-line {
  font-size: 13px;
  color: #606266;
}

.refund-amount {
  font-size: 16px;
  font-weight: 700;
  color: #f56c6c;
}

.info-row {
  display: flex;
  align-items: flex-start;
  gap: 6px;
  padding: 6px 0;
  font-size: 13px;
  line-height: 1.6;
}

.info-row .label {
  color: #909399;
  flex-shrink: 0;
  min-width: 72px;
}

.info-row .value {
  color: #303133;
  word-break: break-word;
}

.image-list {
  display: flex;
  flex-wrap: wrap;
  gap: 8px;
}

.evidence-image {
  width: 76px;
  height: 76px;
  border-radius: 4px;
  cursor: pointer;
}

.return-form {
  max-width: 420px;
}

.bottom-actions {
  display: flex;
  justify-content: flex-end;
  gap: 10px;
  padding-bottom: 24px;
}

@media (max-width: 768px) {
  .after-sale-detail-view {
    padding: 12px 8px;
  }

  .step-label {
    font-size: 11px;
  }

  .bottom-actions .el-button {
    flex: 1;
  }
}
</style>
