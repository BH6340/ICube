<template>
  <div class="shop-view">
    <!-- 移动端：顶部搜索筛选栏 -->
    <div class="mobile-search-bar">
      <el-input
        v-model="searchKeyword"
        placeholder="搜索商品"
        prefix-icon="Search"
        clearable
        @keyup.enter="handleSearch"
        @clear="handleSearch"
        @input="handleSearch"
      />
      <el-button type="primary" plain @click="mobileFilterVisible = true" icon="Filter">
        筛选
      </el-button>
    </div>

    <el-row :gutter="20">
      <el-col :xs="24" :sm="8" :md="6" class="sidebar-col">
        <div class="sidebar">
          <el-card shadow="never" class="search-card">
            <template #header>
              <span>搜索商品</span>
            </template>
            <el-input
              v-model="searchKeyword"
              placeholder="输入商品名称"
              prefix-icon="Search"
              clearable
              @keyup.enter="handleSearch"
              @clear="handleSearch"
              @input="handleSearch"
            />
          </el-card>

          <el-card shadow="never" class="category-card">
            <template #header>
              <span>商品分类</span>
            </template>
            <el-tree
              :data="categoryTree"
              :props="{ label: 'name', children: 'children' }"
              :expand-on-click-node="false"
              :highlight-current="true"
              @node-click="handleCategoryClick"
              default-expand-all
            />
          </el-card>

          <el-card shadow="never" class="price-card">
            <template #header>
              <span>价格区间</span>
            </template>
            <el-form :inline="false" class="price-form">
              <div class="price-input-row">
                <el-form-item>
                  <el-input v-model="priceMin" placeholder="最低价" size="small" type="number" />
                </el-form-item>
                <span class="price-separator">-</span>
                <el-form-item>
                  <el-input v-model="priceMax" placeholder="最高价" size="small" type="number" />
                </el-form-item>
                <el-form-item>
                  <el-button type="primary" size="small" @click="handlePriceFilter">筛选</el-button>
                </el-form-item>
                <el-form-item>
                  <el-button size="small" @click="resetPriceFilter">重置</el-button>
                </el-form-item>
              </div>
            </el-form>
            <div class="price-tags">
              <el-tag
                v-for="tag in priceTags"
                :key="tag.key"
                :type="selectedPriceTag === tag.key ? 'primary' : 'info'"
                :effect="selectedPriceTag === tag.key ? 'dark' : 'light'"
                @click="selectPriceTag(tag)"
                >{{ tag.label }}</el-tag
              >
            </div>
          </el-card>
        </div>
      </el-col>

      <el-col :xs="24" :sm="16" :md="18">
        <div class="main-content">
          <div class="toolbar">
            <span class="result-count">共 {{ total }} 件商品</span>
            <el-select v-model="sortBy" @change="handleSortChange" style="width: 120px">
              <el-option label="默认排序" value="default" />
              <el-option label="价格升序" value="price_asc" />
              <el-option label="价格降序" value="price_desc" />
              <el-option label="销量优先" value="sales" />
            </el-select>
          </div>

          <div class="product-grid">
            <el-card
              v-for="product in productList"
              :key="product.id"
              class="product-card"
              @click="handleProductClick(product)"
              hover
            >
              <div class="product-image">
                <img v-if="product.thumbnail" :src="product.thumbnail" :alt="product.name" />
                <div v-else class="placeholder">
                  <el-icon size="48" color="#ccc">
                    <ShoppingBag />
                  </el-icon>
                </div>
              </div>
              <div class="product-info">
                <h3 class="product-name">{{ product.name }}</h3>
                <p class="product-desc">{{ product.description }}</p>
                <div class="product-price">
                  <span class="current-price">¥{{ product.price }}</span>
                  <span v-if="product.original_price" class="original-price"
                    >¥{{ product.original_price }}</span
                  >
                </div>
                <div class="product-meta">
                  <span class="sales">销量: {{ product.sales_count }}</span>
                  <span class="stock">库存: {{ product.stock }}</span>
                </div>
              </div>
              <div class="product-actions">
                <el-button
                  type="primary"
                  size="small"
                  @click.stop="handleAddToCart(product)"
                  title="加入购物车"
                >
                  <el-icon><ShoppingCart /></el-icon>
                  <span style="margin-left: 2px">+</span>
                </el-button>
                <el-button type="warning" size="small" @click.stop="handleBuyNow(product)">
                  立即购买
                </el-button>
              </div>
            </el-card>
          </div>

          <div v-if="total > pageSize" class="pagination-wrapper">
            <el-pagination
              v-model:current-page="currentPage"
              :page-size="pageSize"
              :total="total"
              layout="total, prev, pager, next"
              @current-change="handlePageChange"
            />
          </div>
        </div>
      </el-col>
    </el-row>

    <!-- 移动端筛选抽屉 -->
    <el-drawer
      v-model="mobileFilterVisible"
      title="筛选条件"
      direction="ltr"
      size="85%"
      class="mobile-filter-drawer"
    >
      <div class="mobile-filter-content">
        <el-card shadow="never" class="category-card">
          <template #header>
            <span>商品分类</span>
          </template>
          <el-tree
            :data="categoryTree"
            :props="{ label: 'name', children: 'children' }"
            :expand-on-click-node="false"
            :highlight-current="true"
            @node-click="handleMobileCategoryClick"
            default-expand-all
          />
        </el-card>

        <el-card shadow="never" class="price-card">
          <template #header>
            <span>价格区间</span>
          </template>
          <el-form :inline="false" class="price-form">
            <div class="price-input-row">
              <el-form-item>
                <el-input v-model="priceMin" placeholder="最低价" size="small" type="number" />
              </el-form-item>
              <span class="price-separator">-</span>
              <el-form-item>
                <el-input v-model="priceMax" placeholder="最高价" size="small" type="number" />
              </el-form-item>
              <el-form-item>
                <el-button type="primary" size="small" @click="handleMobilePriceFilter"
                  >筛选</el-button
                >
              </el-form-item>
            </div>
          </el-form>
          <div class="price-tags">
            <el-tag
              v-for="tag in priceTags"
              :key="tag.key"
              :type="selectedPriceTag === tag.key ? 'primary' : 'info'"
              :effect="selectedPriceTag === tag.key ? 'dark' : 'light'"
              @click="selectPriceTag(tag)"
              >{{ tag.label }}</el-tag
            >
          </div>
        </el-card>

        <div class="mobile-filter-actions">
          <el-button @click="resetMobileFilters" plain>重置</el-button>
          <el-button type="primary" @click="mobileFilterVisible = false">确定</el-button>
        </div>
      </div>
    </el-drawer>

    <el-dialog
      v-model="showDetailDialog"
      :title="selectedProduct?.name"
      :width="isMobile ? '95%' : '800px'"
      class="product-detail-dialog"
    >
      <div v-if="selectedProduct" class="product-detail">
        <el-row :gutter="20">
          <el-col :xs="24" :sm="10">
            <div class="detail-images">
              <el-carousel height="300px">
                <el-carousel-item v-for="(img, idx) in productImages" :key="idx">
                  <img :src="img" :alt="selectedProduct.name" class="carousel-img" />
                </el-carousel-item>
              </el-carousel>
            </div>
          </el-col>
          <el-col :xs="24" :sm="14">
            <div class="detail-info">
              <div class="detail-price">
                <span class="current">¥{{ selectedProduct.price }}</span>
                <span v-if="selectedProduct.original_price" class="original"
                  >¥{{ selectedProduct.original_price }}</span
                >
              </div>
              <div class="detail-stats">
                <span>销量: {{ selectedProduct.sales_count }}</span>
                <span>库存: {{ selectedProduct.stock }}</span>
                <span v-if="selectedProduct.rating_count">
                  评分: {{ Number(selectedProduct.rating_avg || 0).toFixed(1) }}
                  ({{ selectedProduct.review_count }} 条评价)
                </span>
              </div>
              <div
                v-if="selectedProduct.specs && Object.keys(selectedProduct.specs).length"
                class="detail-specs"
              >
                <span class="spec-label">规格:</span>
                <div v-for="(values, key) in selectedProduct.specs" :key="key" class="spec-row">
                  <span class="spec-name">{{ key }}:</span>
                  <el-button-group>
                    <el-button
                      v-for="val in values"
                      :key="val"
                      :type="selectedSpec[key] === val ? 'primary' : 'default'"
                      size="small"
                      @click="selectedSpec[key] = val"
                      >{{ val }}</el-button
                    >
                  </el-button-group>
                </div>
              </div>
              <div class="detail-quantity">
                <span>数量:</span>
                <el-input-number
                  v-model="quantity"
                  :min="1"
                  :max="selectedProduct.stock"
                  size="small"
                />
              </div>
              <div class="detail-desc">
                <p>{{ selectedProduct.description }}</p>
              </div>
            </div>
          </el-col>
        </el-row>

        <div class="product-reviews">
          <div class="reviews-header">
            <span class="reviews-title">商品评价（{{ reviewSummary.review_count || 0 }}）</span>
            <div v-if="reviewSummary.rating_count > 0" class="reviews-rating">
              <el-rate :model-value="Number(reviewSummary.rating_avg || 0)" disabled allow-half />
              <span class="rating-value">
                {{ Number(reviewSummary.rating_avg || 0).toFixed(1) }}
              </span>
            </div>
            <span v-else class="no-rating">暂无评分</span>
          </div>

          <div v-if="reviewList.length" class="review-list">
            <div v-for="review in reviewList" :key="review.id" class="review-item">
              <div class="review-user-row">
                <el-avatar :size="28" :src="review.user_avatar || ''">
                  {{ review.user_name?.charAt(0) }}
                </el-avatar>
                <span class="review-user">{{ review.user_name }}</span>
                <el-rate :model-value="review.rating" disabled size="small" />
                <span class="review-time">{{ formatReviewTime(review.created_at) }}</span>
              </div>
              <p v-if="review.content" class="review-content">{{ review.content }}</p>
              <div v-if="review.images && review.images.length" class="review-images">
                <el-image
                  v-for="(img, idx) in review.images"
                  :key="idx"
                  :src="img"
                  :preview-src-list="review.images"
                  :initial-index="idx"
                  fit="cover"
                  class="review-image"
                  preview-teleported
                />
              </div>
              <div v-if="review.reply" class="review-reply">商家回复：{{ review.reply }}</div>
            </div>
            <div v-if="reviewNextUrl" class="reviews-more">
              <el-button size="small" :loading="reviewsLoadingMore" @click="loadMoreReviews">
                加载更多评价
              </el-button>
            </div>
          </div>
          <el-empty v-else description="暂无评价" :image-size="60" />
        </div>
      </div>
      <template #footer>
        <el-button @click="showDetailDialog = false">关闭</el-button>
        <el-button type="primary" @click="handleAddToCart(selectedProduct)">
          <el-icon><ShoppingCart /></el-icon>
          加入购物车
        </el-button>
        <el-button type="warning" @click="handleBuyNow(selectedProduct)"> 立即购买 </el-button>
      </template>
    </el-dialog>
  </div>
</template>

<script setup>
/**
 * ShopView.vue - 商城首页视图
 *
 * 核心职责：
 * 1. 展示商品分类树和商品列表
 * 2. 支持多维度筛选（分类、价格区间、关键词、排序）
 * 3. 商品详情弹窗（含规格选择和数量调整）
 * 4. 加入购物车功能（联动购物车版本刷新）
 *
 * 功能特性：
 *   - 左侧分类树 + 价格筛选 + 热门标签
 *   - 右侧商品网格（12 列布局），支持分页
 *   - 商品详情弹窗：图片轮播、规格选择、数量调整
 *   - 价格区间快捷标签：0-50/50-100/100-200/200-500/500+
 *
 * 设计要点：
 *   - 使用 useCartRefresh 跨组件同步购物车状态
 *   - selectedSpec 用 reactive 存储规格选择，支持多规格商品
 */
import { ref, computed, onMounted, onUnmounted, reactive } from 'vue'
import { useRouter } from 'vue-router'
import { ElMessage } from 'element-plus'
import { ShoppingBag, ShoppingCart, Filter } from '@element-plus/icons-vue'
import {
  getCategories,
  getProducts,
  getProductDetail,
  getProductReviews,
  addToCart,
  getCart,
} from '@/api/shop'
import { useUserStore } from '@/stores/user'
import { useCartRefresh } from '@/stores/cart'

const userStore = useUserStore()
const router = useRouter()
const { bumpCartVersion } = useCartRefresh()

const categoryTree = ref([])
const productList = ref([])
const total = ref(0)
const currentPage = ref(1)
const pageSize = ref(12)
const selectedCategory = ref(null)
const searchKeyword = ref('')
const sortBy = ref('default')
const priceMin = ref('')
const priceMax = ref('')
const selectedPriceTag = ref(null)
const priceTags = ref([
  { key: '0-50', label: '0-50元', min: 0, max: 50 },
  { key: '50-100', label: '50-100元', min: 50, max: 100 },
  { key: '100-200', label: '100-200元', min: 100, max: 200 },
  { key: '200-500', label: '200-500元', min: 200, max: 500 },
  { key: '500+', label: '500元以上', min: 500, max: null },
])
const showDetailDialog = ref(false)
const selectedProduct = ref(null)
const quantity = ref(1)
const selectedSpec = reactive({})
const reviewList = ref([])
const reviewSummary = ref({
  rating_avg: 0,
  rating_count: 0,
  review_count: 0,
  distribution: {},
})
const reviewNextUrl = ref(null)
const reviewsLoadingMore = ref(false)

// 移动端相关
const mobileFilterVisible = ref(false)
const isMobile = ref(false)

const checkMobile = () => {
  isMobile.value = window.innerWidth < 768
}

const handleResize = () => {
  checkMobile()
}

const handleMobileCategoryClick = (data) => {
  selectedCategory.value = data.id
  currentPage.value = 1
  loadProducts()
}

const handleMobilePriceFilter = () => {
  currentPage.value = 1
  selectedPriceTag.value = null
  loadProducts()
}

const resetMobileFilters = () => {
  selectedCategory.value = null
  priceMin.value = ''
  priceMax.value = ''
  selectedPriceTag.value = null
  currentPage.value = 1
  loadProducts()
}

const productImages = computed(() => {
  if (!selectedProduct.value) return []
  const images = selectedProduct.value.images || []
  const thumbnail = selectedProduct.value.thumbnail
  if (thumbnail && !images.includes(thumbnail)) {
    return [thumbnail, ...images]
  }
  return images.length ? images : thumbnail ? [thumbnail] : []
})

const handleCategoryClick = (data) => {
  selectedCategory.value = data.id
  currentPage.value = 1
  loadProducts()
}

const handlePriceFilter = () => {
  currentPage.value = 1
  selectedPriceTag.value = null
  loadProducts()
}

const resetPriceFilter = () => {
  priceMin.value = ''
  priceMax.value = ''
  selectedPriceTag.value = null
  currentPage.value = 1
  loadProducts()
}

const selectPriceTag = (tag) => {
  if (selectedPriceTag.value === tag.key) {
    resetPriceFilter()
    return
  }
  priceMin.value = tag.min
  priceMax.value = tag.max || ''
  selectedPriceTag.value = tag.key
  currentPage.value = 1
  loadProducts()
}

const handleSearch = () => {
  currentPage.value = 1
  loadProducts()
}

const handleSortChange = () => {
  currentPage.value = 1
  loadProducts()
}

const handlePageChange = (page) => {
  currentPage.value = page
  loadProducts()
}

const handleProductClick = async (product) => {
  try {
    const res = await getProductDetail(product.id)
    if (res.code === 100) {
      selectedProduct.value = res.data
      quantity.value = 1
      Object.keys(selectedSpec).forEach((key) => delete selectedSpec[key])
      if (selectedProduct.value.specs) {
        Object.keys(selectedProduct.value.specs).forEach((key) => {
          const values = selectedProduct.value.specs[key]
          if (values && values.length) {
            selectedSpec[key] = values[0]
          }
        })
      }
      showDetailDialog.value = true
      resetReviews()
      await loadProductReviews(res.data.id, true)
    }
  } catch (error) {
    ElMessage.error('加载商品详情失败')
  }
}

const resetReviews = () => {
  reviewList.value = []
  reviewSummary.value = { rating_avg: 0, rating_count: 0, review_count: 0, distribution: {} }
  reviewNextUrl.value = null
}

const extractReviewCursor = (url) => {
  if (!url) return null
  const query = url.split('?')[1]
  if (!query) return null
  return new URLSearchParams(query).get('cursor')
}

const loadProductReviews = async (productId, reset = true) => {
  if (!productId) return
  if (!reset) reviewsLoadingMore.value = true
  try {
    const params = {}
    if (!reset) {
      const cursor = extractReviewCursor(reviewNextUrl.value)
      if (cursor) params.cursor = cursor
    }
    const res = await getProductReviews(productId, params)
    if (res.code === 100) {
      const data = res.data || {}
      const results = data.results || []
      reviewList.value = reset ? results : [...reviewList.value, ...results]
      reviewSummary.value = data.summary || reviewSummary.value
      reviewNextUrl.value = data.next || null
    }
  } catch (error) {
    console.error('加载商品评价失败', error)
  } finally {
    reviewsLoadingMore.value = false
  }
}

const loadMoreReviews = () => {
  if (!selectedProduct.value || !reviewNextUrl.value) return
  loadProductReviews(selectedProduct.value.id, false)
}

const formatReviewTime = (value) => {
  if (!value) return ''
  const date = new Date(value)
  if (Number.isNaN(date.getTime())) return value
  return date.toLocaleDateString('zh-CN')
}

const handleAddToCart = async (product) => {
  if (!product) return
  if (!userStore.token) {
    ElMessage.warning('请先登录')
    return
  }
  try {
    const data = {
      product: product.id,
      quantity: quantity.value,
      selected_spec: { ...selectedSpec },
    }
    const res = await addToCart(data)
    if (res.code === 100) {
      ElMessage.success('添加购物车成功')
      bumpCartVersion()
      showDetailDialog.value = false
      loadProducts()
    }
  } catch (error) {
    ElMessage.error('添加购物车失败')
  }
}

const handleBuyNow = async (product) => {
  if (!product) return
  if (!userStore.token) {
    ElMessage.warning('请先登录')
    return
  }
  try {
    const data = {
      product: product.id,
      quantity: quantity.value,
      selected_spec: { ...selectedSpec },
    }
    const res = await addToCart(data)
    if (res.code === 100) {
      bumpCartVersion()
      showDetailDialog.value = false
      const cartRes = await getCart()
      if (cartRes.code === 100) {
        const items = cartRes.data.results || cartRes.data
        const cartItem = items.find((item) => item.product_info?.id === product.id)
        if (cartItem) {
          router.push({
            path: '/shop/checkout',
            query: { cart_ids: cartItem.id },
          })
        }
      }
    }
  } catch (error) {
    ElMessage.error('操作失败')
  }
}

const loadCategories = async () => {
  try {
    const res = await getCategories()
    if (res.code === 100) {
      categoryTree.value = res.data
    }
  } catch (error) {
    ElMessage.error('加载分类失败')
  }
}

const loadProducts = async () => {
  const params = {
    page: currentPage.value,
    page_size: pageSize.value,
  }
  if (selectedCategory.value) {
    params.category = selectedCategory.value
  }
  if (searchKeyword.value.trim()) {
    params.keyword = searchKeyword.value.trim()
  }
  if (priceMin.value) {
    params.price_min = priceMin.value
  }
  if (priceMax.value) {
    params.price_max = priceMax.value
  }
  if (sortBy.value !== 'default') {
    if (sortBy.value === 'price_asc') {
      params.sort = 'price'
    } else if (sortBy.value === 'price_desc') {
      params.sort = '-price'
    } else if (sortBy.value === 'sales') {
      params.sort = '-sales_count'
    }
  }
  try {
    const res = await getProducts(params)
    if (res.code === 100) {
      productList.value = res.data.results
      total.value = res.data.count
    }
  } catch (error) {
    ElMessage.error('加载商品失败')
  }
}

onMounted(() => {
  loadCategories()
  loadProducts()
  checkMobile()
  window.addEventListener('resize', handleResize)
})

onUnmounted(() => {
  window.removeEventListener('resize', handleResize)
})
</script>

<style scoped>
.shop-view {
  padding: 20px;
}

/* 移动端顶部搜索筛选栏 */
.mobile-search-bar {
  display: none;
  align-items: center;
  gap: 10px;
  margin-bottom: 12px;
}

.mobile-search-bar .el-input {
  flex: 1;
}

/* 移动端筛选抽屉 */
.mobile-filter-content {
  display: flex;
  flex-direction: column;
  gap: 12px;
  padding: 0 4px 16px;
}

.mobile-filter-actions {
  display: flex;
  gap: 10px;
  justify-content: flex-end;
  padding: 12px 0 0;
  border-top: 1px solid #ebeef5;
  margin-top: 8px;
}

.mobile-filter-actions .el-button {
  flex: 1;
}

.sidebar {
  display: flex;
  flex-direction: column;
  gap: 16px;
}

.category-card,
.price-card,
.search-card {
  border-radius: 8px;
}

.price-form {
  display: flex;
  flex-direction: column;
  gap: 8px;
}

.price-input-row {
  display: flex;
  align-items: center;
  gap: 8px;
  flex-wrap: wrap;
}

.price-separator {
  color: #909399;
  font-size: 14px;
}

.price-tags {
  display: flex;
  flex-wrap: wrap;
  gap: 8px;
  margin-top: 12px;
  padding-top: 12px;
  border-top: 1px solid #e4e7ed;
}

.price-tags .el-tag {
  cursor: pointer;
  transition: all 0.2s;
}

.price-tags .el-tag:hover {
  transform: translateY(-1px);
}

.toolbar {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 16px;
}

.result-count {
  font-size: 14px;
  color: #606266;
}

.product-grid {
  display: grid;
  grid-template-columns: repeat(3, 1fr);
  gap: 16px;
}

.product-card {
  cursor: pointer;
  transition: all 0.3s;
  border-radius: 8px;
  overflow: hidden;
}

.product-card:hover {
  transform: translateY(-4px);
  box-shadow: 0 8px 24px rgba(0, 0, 0, 0.12);
}

.product-image {
  width: 100%;
  aspect-ratio: 1 / 1;
  background: #f5f7fa;
  overflow: hidden;
}

.product-image img {
  width: 100%;
  height: 100%;
  object-fit: contain;
}

.product-image .placeholder {
  display: flex;
  align-items: center;
  justify-content: center;
  height: 100%;
}

.product-info {
  padding: 12px;
}

.product-name {
  font-size: 15px;
  font-weight: 600;
  color: #303133;
  margin: 0 0 8px 0;
  overflow: hidden;
  text-overflow: ellipsis;
  white-space: nowrap;
}

.product-desc {
  font-size: 13px;
  color: #909399;
  margin: 0 0 10px 0;
  overflow: hidden;
  text-overflow: ellipsis;
  white-space: nowrap;
}

.product-price {
  display: flex;
  align-items: baseline;
  gap: 8px;
  margin-bottom: 8px;
}

.current-price {
  font-size: 18px;
  font-weight: 700;
  color: #f56c6c;
}

.original-price {
  font-size: 13px;
  color: #909399;
  text-decoration: line-through;
}

.product-meta {
  display: flex;
  gap: 16px;
  font-size: 12px;
  color: #909399;
}

.product-actions {
  padding: 0 12px 12px;
  display: flex;
  justify-content: flex-end;
}

.pagination-wrapper {
  display: flex;
  justify-content: center;
  margin-top: 30px;
}

.product-detail {
  padding: 10px;
}

.detail-images {
  border-radius: 8px;
  overflow: hidden;
}

.carousel-img {
  width: 100%;
  height: 100%;
  object-fit: contain;
}

.detail-info {
  display: flex;
  flex-direction: column;
  gap: 16px;
}

.detail-price {
  display: flex;
  align-items: baseline;
  gap: 12px;
}

.detail-price .current {
  font-size: 28px;
  font-weight: 700;
  color: #f56c6c;
}

.detail-price .original {
  font-size: 14px;
  color: #909399;
  text-decoration: line-through;
}

.detail-stats {
  display: flex;
  gap: 20px;
  font-size: 14px;
  color: #606266;
}

.detail-specs {
  padding-top: 10px;
  border-top: 1px solid #e4e7ed;
}

.spec-label {
  font-size: 14px;
  color: #606266;
  margin-bottom: 8px;
}

.spec-row {
  display: flex;
  align-items: center;
  gap: 10px;
  margin-bottom: 10px;
}

.spec-name {
  font-size: 13px;
  color: #909399;
  min-width: 60px;
}

.detail-quantity {
  display: flex;
  align-items: center;
  gap: 10px;
  font-size: 14px;
  color: #606266;
}

.detail-desc {
  font-size: 14px;
  color: #606266;
  line-height: 1.6;
}

.detail-desc p {
  margin: 0;
}

/* 移动端适配 */
@media (max-width: 768px) {
  .shop-view {
    padding: 12px;
  }

  /* 显示移动端顶部搜索栏 */
  .mobile-search-bar {
    display: flex;
  }

  /* 隐藏桌面端侧边栏 */
  .sidebar-col {
    display: none;
  }

  .product-grid {
    grid-template-columns: repeat(auto-fill, minmax(150px, 1fr));
    gap: 10px;
  }

  .product-image {
    aspect-ratio: 1 / 1;
  }

  .product-info {
    padding: 8px;
  }

  .product-name {
    font-size: 13px;
  }

  .product-desc {
    font-size: 12px;
  }

  .current-price {
    font-size: 16px;
  }

  .original-price {
    font-size: 12px;
  }

  .product-meta {
    font-size: 11px;
    gap: 10px;
  }

  .product-actions {
    padding: 0 8px 8px;
    display: flex;
    gap: 6px;
  }

  .product-actions .el-button {
    flex: 1;
    justify-content: center;
    font-size: 12px;
    padding: 6px 4px;
  }

  .toolbar {
    flex-direction: column;
    align-items: flex-start;
    gap: 8px;
    margin-bottom: 12px;
  }

  .pagination-wrapper {
    margin-top: 20px;
  }

  .detail-price .current {
    font-size: 22px;
  }

  /* 详情弹窗移动端适配 */
  .product-detail :deep(.el-col) {
    margin-bottom: 16px;
  }

  .product-detail :deep(.el-col:last-child) {
    margin-bottom: 0;
  }

  .detail-images :deep(.el-carousel) {
    height: 250px !important;
  }
}

@media (max-width: 480px) {
  .product-grid {
    grid-template-columns: repeat(2, 1fr);
  }

  .product-image {
    aspect-ratio: 1 / 1;
  }

  .product-name {
    font-size: 12px;
    -webkit-line-clamp: 2;
    display: -webkit-box;
    -webkit-box-orient: vertical;
    white-space: normal;
    line-height: 1.3;
    height: 32px;
  }

  .product-desc {
    display: none;
  }

  .current-price {
    font-size: 15px;
  }

  .product-meta {
    flex-direction: column;
    gap: 2px;
  }
}

.product-reviews {
  margin-top: 20px;
  padding-top: 16px;
  border-top: 1px solid #ebeef5;
}

.reviews-header {
  display: flex;
  align-items: center;
  gap: 14px;
  margin-bottom: 14px;
  flex-wrap: wrap;
}

.reviews-title {
  font-size: 15px;
  font-weight: 600;
  color: #303133;
}

.reviews-rating {
  display: flex;
  align-items: center;
  gap: 6px;
}

.rating-value {
  font-size: 15px;
  font-weight: 700;
  color: #f56c6c;
}

.no-rating {
  font-size: 13px;
  color: #909399;
}

.review-list {
  display: flex;
  flex-direction: column;
  gap: 12px;
}

.review-item {
  padding: 12px;
  background: #fafafa;
  border-radius: 6px;
}

.review-user-row {
  display: flex;
  align-items: center;
  gap: 8px;
  flex-wrap: wrap;
  margin-bottom: 6px;
}

.review-user {
  font-size: 13px;
  font-weight: 500;
  color: #303133;
}

.review-time {
  margin-left: auto;
  font-size: 12px;
  color: #909399;
}

.review-content {
  margin: 4px 0 8px;
  font-size: 13px;
  color: #606266;
  line-height: 1.6;
  word-break: break-word;
}

.review-images {
  display: flex;
  flex-wrap: wrap;
  gap: 8px;
  margin-bottom: 6px;
}

.review-image {
  width: 72px;
  height: 72px;
  border-radius: 4px;
  cursor: pointer;
}

.review-reply {
  padding: 8px 10px;
  background: #fff;
  border-radius: 4px;
  font-size: 12px;
  color: #606266;
  line-height: 1.5;
}

.reviews-more {
  display: flex;
  justify-content: center;
  padding: 4px 0;
}

/* 商品详情弹窗响应式（全局样式，因 dialog teleport 到 body） */
@media (max-width: 768px) {
  :global(.product-detail-dialog .el-dialog) {
    width: 92% !important;
    margin: 5vh auto !important;
  }

  :global(.product-detail-dialog .el-dialog__body) {
    padding: 12px;
  }
}

@media (max-width: 480px) {
  :global(.product-detail-dialog .el-dialog) {
    width: 95% !important;
    margin: 3vh auto !important;
  }
}
</style>
