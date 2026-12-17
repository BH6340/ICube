<template>
  <div class="review-view" v-loading="loading">
    <div class="top-bar">
      <el-button link @click="goBack">← 返回订单详情</el-button>
    </div>

    <el-card v-if="orderItem" shadow="never" class="review-card">
      <template #header>
        <span>评价商品</span>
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
          </div>
        </div>
      </div>

      <el-form :model="form" label-position="top" class="review-form">
        <el-form-item label="评分" required>
          <el-rate v-model="form.rating" :texts="ratingTexts" show-text size="large" />
        </el-form-item>

        <el-form-item label="评价内容">
          <el-input
            v-model="form.content"
            type="textarea"
            :rows="4"
            maxlength="1000"
            show-word-limit
            placeholder="说说这件商品的使用感受吧（选填）"
          />
        </el-form-item>

        <el-form-item :label="`上传图片（最多 ${maxImages} 张）`">
          <div class="image-list">
            <div v-for="(img, index) in form.images" :key="index" class="image-item">
              <img :src="img" alt="评价图片" />
              <span class="remove-btn" @click="removeImage(index)">×</span>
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

        <el-form-item label="匿名评价">
          <el-switch v-model="form.is_anonymous" active-text="匿名" inactive-text="公开" />
        </el-form-item>

        <div class="form-actions">
          <el-button @click="goBack">取消</el-button>
          <el-button type="primary" :loading="submitting" @click="handleSubmit">
            提交评价
          </el-button>
        </div>
      </el-form>
    </el-card>

    <el-empty v-else-if="!loading" description="订单项不存在或订单已不存在" :image-size="80" />
  </div>
</template>

<script setup>
/**
 * ReviewView.vue - 订单评价页
 *
 * 核心职责：
 * 1. 根据路由参数 orderItemId 与 query.orderId 加载订单项信息
 * 2. 提交星级评分、文字评价、最多 9 张图片与匿名开关
 * 3. 图片复用论坛上传接口获取 URL 后随评价一并提交
 */
import { ref, reactive, onMounted } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { ElMessage } from 'element-plus'
import { ShoppingBag } from '@element-plus/icons-vue'
import { getOrderDetail, createOrderReview, uploadShopImage } from '@/api/shop'

const route = useRoute()
const router = useRouter()

const loading = ref(false)
const submitting = ref(false)
const uploading = ref(false)
const maxImages = 9
const ratingTexts = ['非常差', '差', '一般', '好', '非常好']

const order = ref(null)
const orderItem = ref(null)

const form = reactive({
  rating: 0,
  content: '',
  images: [],
  is_anonymous: false,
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
  if (!form.rating) {
    ElMessage.warning('请先选择评分')
    return
  }
  if (!order.value || !orderItem.value) return

  submitting.value = true
  try {
    const res = await createOrderReview(order.value.id, {
      order_item: orderItem.value.id,
      rating: form.rating,
      content: form.content,
      images: form.images,
      is_anonymous: form.is_anonymous,
    })
    if (res.code === 100) {
      ElMessage.success('评价成功')
      router.replace(`/shop/order/${order.value.order_no}`)
    } else {
      ElMessage.error(res.msg || '评价失败')
    }
  } catch (error) {
    ElMessage.error(error?.response?.data?.msg || '评价失败')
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
.review-view {
  padding: 20px;
  max-width: 800px;
  margin: 0 auto;
}

.top-bar {
  margin-bottom: 12px;
}

.review-card {
  border-radius: 8px;
}

.item-summary {
  display: flex;
  gap: 12px;
  padding: 12px;
  background: #f5f7fa;
  border-radius: 6px;
  margin-bottom: 20px;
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
  .review-view {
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
