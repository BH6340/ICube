<template>
  <div class="after-sale-apply-view" v-loading="loading">
    <div class="top-bar">
      <el-button link @click="goBack">← 返回订单详情</el-button>
    </div>

    <el-card v-if="orderItem" shadow="never" class="apply-card">
      <template #header>
        <span>申请售后</span>
      </template>

      <div class="item-summary">
        <div class="item-image">
          <img
            v-if="orderItem.product_image"
            :src="orderItem.product_image"
            :alt="orderItem.product_name"
          />
          <div v-else class="placeholder">
            <el-icon size="24" color="#ccc">
              <ShoppingBag />
            </el-icon>
          </div>
        </div>
        <div class="item-info">
          <h4 class="item-name">{{ orderItem.product_name }}</h4>
          <span
            v-if="orderItem.selected_spec && Object.keys(orderItem.selected_spec).length"
            class="item-spec"
          >
            {{ formatSpec(orderItem.selected_spec) }}
          </span>
          <div class="item-price-row">
            <span class="item-price">¥{{ orderItem.price }}</span>
            <span class="item-quantity">x{{ orderItem.quantity }}</span>
            <span class="item-total">实付 ¥{{ itemTotal }}</span>
          </div>
        </div>
      </div>

      <el-alert
        v-if="!canApply"
        title="当前订单状态不支持申请售后（仅已付款、已发货或已完成的订单可申请）"
        type="warning"
        :closable="false"
        show-icon
        class="status-alert"
      />

      <el-form :model="form" label-position="top" class="apply-form" :disabled="!canApply">
        <el-form-item label="售后类型" required>
          <el-radio-group v-model="form.type">
            <el-radio-button value="refund_only">仅退款</el-radio-button>
            <el-radio-button value="return_refund">退货退款</el-radio-button>
            <el-radio-button value="exchange">换货</el-radio-button>
          </el-radio-group>
          <div class="type-tip">{{ typeTips[form.type] }}</div>
        </el-form-item>

        <el-form-item label="售后原因" required>
          <el-select
            v-model="form.reason"
            placeholder="请选择或输入售后原因"
            filterable
            allow-create
            default-first-option
            style="width: 100%"
          >
            <el-option v-for="reason in reasonOptions" :key="reason" :label="reason" :value="reason" />
          </el-select>
        </el-form-item>

        <el-form-item label="问题描述">
          <el-input
            v-model="form.description"
            type="textarea"
            :rows="4"
            maxlength="500"
            show-word-limit
            placeholder="请详细描述遇到的问题（选填）"
          />
        </el-form-item>

        <el-form-item v-if="form.type !== 'exchange'" label="退款金额" required>
          <el-input-number
            v-model="form.refund_amount"
            :min="0.01"
            :max="itemTotalNumber"
            :precision="2"
            :step="1"
          />
          <span class="amount-tip">最多可退 ¥{{ itemTotal }}</span>
        </el-form-item>

        <el-form-item :label="`上传凭证（最多 ${maxImages} 张）`">
          <div class="image-list">
            <div v-for="(img, index) in form.images" :key="index" class="image-item">
              <img :src="img" alt="售后凭证" />
              <span class="remove-btn" @click.stop="removeImage(index)">×</span>
            </div>
            <el-upload
              v-if="form.images.length < maxImages"
              class="image-uploader"
              accept="image/*"
              :show-file-list="false"
              :before-upload="beforeUpload"
              :http-request="handleUpload"
              :disabled="uploading"
            >
              <div class="upload-placeholder" v-loading="uploading">
                <span v-if="!uploading">+</span>
              </div>
            </el-upload>
          </div>
        </el-form-item>

        <div class="form-actions">
          <el-button @click="goBack">取消</el-button>
          <el-button type="primary" :loading="submitting" @click="handleSubmit">
            提交申请
          </el-button>
        </div>
      </el-form>
    </el-card>

    <el-empty v-else-if="!loading" description="订单项不存在或订单已不存在" :image-size="80" />
  </div>
</template>

<script setup>
/**
 * AfterSaleApplyView.vue - 售后申请页
 *
 * 核心职责：
 * 1. 根据路由参数 orderItemId 与 query.orderId 加载订单项信息
 * 2. 支持仅退款、退货退款、换货三种类型申请
 * 3. 填写原因、描述、退款金额与凭证图片并提交
 */
import { ref, reactive, computed, onMounted } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { ElMessage } from 'element-plus'
import { ShoppingBag } from '@element-plus/icons-vue'
import { getOrderDetail, createAfterSale, uploadShopImage } from '@/api/shop'

const route = useRoute()
const router = useRouter()

const loading = ref(false)
const submitting = ref(false)
const uploading = ref(false)
const maxImages = 5

const reasonOptions = ['质量问题', '收到商品破损', '发错货', '尺码/规格不合适', '不想要了', '其他']
const typeTips = {
  refund_only: '仅退款：无需寄回商品，商家同意后直接退款',
  return_refund: '退货退款：需要寄回商品，商家确认收到后退款',
  exchange: '换货：需要寄回商品，商家确认后重新发货',
}

const order = ref(null)
const orderItem = ref(null)

const form = reactive({
  type: 'refund_only',
  reason: '',
  description: '',
  refund_amount: 0,
  images: [],
})

const itemTotalNumber = computed(() => {
  if (!orderItem.value) return 0
  return Number((Number(orderItem.value.price) * orderItem.value.quantity).toFixed(2))
})

const itemTotal = computed(() => itemTotalNumber.value.toFixed(2))

const canApply = computed(() => {
  const status = order.value?.status
  return ['paid', 'shipped', 'completed'].includes(status)
})

const formatSpec = (spec) => {
  return Object.entries(spec)
    .map(([k, v]) => `${k}: ${v}`)
    .join(' / ')
}

const loadOrderItem = async () => {
  const orderId = route.query.orderId
  if (!orderId) {
    ElMessage.error('缺少订单信息')
    return
  }
  loading.value = true
  try {
    const res = await getOrderDetail(orderId)
    if (res.code === 100) {
      order.value = res.data
      const itemId = Number(route.params.orderItemId)
      orderItem.value = (res.data.items || []).find((item) => item.id === itemId) || null
      if (orderItem.value) {
        form.refund_amount = itemTotalNumber.value
      }
    }
  } catch (error) {
    ElMessage.error('加载订单信息失败')
  } finally {
    loading.value = false
  }
}

const beforeUpload = (file) => {
  const isImage = file.type && file.type.startsWith('image/')
  if (!isImage) {
    ElMessage.error('只能上传图片文件')
    return false
  }
  if (file.size > 5 * 1024 * 1024) {
    ElMessage.error('图片大小不能超过 5MB')
    return false
  }
  return true
}

const handleUpload = async ({ file }) => {
  uploading.value = true
  try {
    const res = await uploadShopImage(file)
    if (res.code === 100 && res.image?.image_url) {
      form.images.push(res.image.image_url)
    } else {
      ElMessage.error('图片上传失败')
    }
  } catch (error) {
    ElMessage.error('图片上传失败')
  } finally {
    uploading.value = false
  }
}

const removeImage = (index) => {
  form.images.splice(index, 1)
}

const handleSubmit = async () => {
  if (!canApply.value || !order.value || !orderItem.value) return
  if (!form.reason.trim()) {
    ElMessage.warning('请填写售后原因')
    return
  }
  if (form.type !== 'exchange') {
    if (!form.refund_amount || form.refund_amount <= 0) {
      ElMessage.warning('请填写有效的退款金额')
      return
    }
  }

  submitting.value = true
  try {
    const payload = {
      order_item: orderItem.value.id,
      type: form.type,
      reason: form.reason.trim(),
      description: form.description,
      images: form.images,
    }
    if (form.type !== 'exchange') {
      payload.refund_amount = form.refund_amount
    }
    const res = await createAfterSale(order.value.id, payload)
    if (res.code === 100) {
      ElMessage.success('售后申请已提交')
      router.replace(`/profiles/after-sales/${res.data.after_sale_no}`)
    } else {
      ElMessage.error(res.msg || '提交失败')
    }
  } catch (error) {
    ElMessage.error(error?.response?.data?.msg || '提交失败')
  } finally {
    submitting.value = false
  }
}

const goBack = () => {
  if (order.value?.order_no) {
    router.push(`/shop/order/${order.value.order_no}`)
  } else {
    router.push('/profiles/orders')
  }
}

onMounted(() => {
  loadOrderItem()
})
</script>

<style scoped>
.after-sale-apply-view {
  padding: 20px;
  max-width: 800px;
  margin: 0 auto;
}

.top-bar {
  margin-bottom: 12px;
}

.apply-card {
  border-radius: 8px;
}

.item-summary {
  display: flex;
  gap: 12px;
  padding: 12px;
  background: #f5f7fa;
  border-radius: 6px;
  margin-bottom: 16px;
}

.item-image {
  width: 72px;
  height: 72px;
  background: #fff;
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

.item-spec {
  display: block;
  font-size: 12px;
  color: #909399;
  margin-bottom: 6px;
}

.item-price-row {
  display: flex;
  gap: 14px;
  align-items: center;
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

.item-total {
  font-size: 13px;
  color: #606266;
}

.status-alert {
  margin-bottom: 16px;
}

.type-tip {
  width: 100%;
  font-size: 12px;
  color: #909399;
  margin-top: 8px;
  line-height: 1.5;
}

.amount-tip {
  margin-left: 12px;
  font-size: 13px;
  color: #909399;
}

.image-list {
  display: flex;
  flex-wrap: wrap;
  gap: 10px;
}

.image-item {
  position: relative;
  width: 88px;
  height: 88px;
  border-radius: 6px;
  overflow: hidden;
  border: 1px solid #ebeef5;
}

.image-item img {
  width: 100%;
  height: 100%;
  object-fit: cover;
}

.remove-btn {
  position: absolute;
  top: 2px;
  right: 4px;
  width: 18px;
  height: 18px;
  line-height: 16px;
  text-align: center;
  background: rgba(0, 0, 0, 0.55);
  color: #fff;
  border-radius: 50%;
  cursor: pointer;
  font-size: 14px;
}

.upload-placeholder {
  width: 88px;
  height: 88px;
  border: 1px dashed #dcdfe6;
  border-radius: 6px;
  display: flex;
  align-items: center;
  justify-content: center;
  font-size: 26px;
  color: #909399;
  cursor: pointer;
  transition: border-color 0.2s;
}

.upload-placeholder:hover {
  border-color: #409eff;
}

.form-actions {
  display: flex;
  justify-content: flex-end;
  gap: 10px;
}

@media (max-width: 768px) {
  .after-sale-apply-view {
    padding: 12px 8px;
  }

  .form-actions {
    justify-content: stretch;
  }

  .form-actions .el-button {
    flex: 1;
  }
}
</style>
