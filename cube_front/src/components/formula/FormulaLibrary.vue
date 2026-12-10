<template>
  <div class="formula-library">
    <!-- 移动端：顶部搜索筛选栏 -->
    <div class="mobile-search-bar">
      <el-input
        v-model="searchKeyword"
        placeholder="搜索公式"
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
              <span>搜索公式</span>
            </template>
            <el-input
              v-model="searchKeyword"
              placeholder="输入公式名称或记号"
              prefix-icon="Search"
              clearable
              @keyup.enter="handleSearch"
              @clear="handleSearch"
              @input="handleSearch"
            />
          </el-card>

          <el-card shadow="never" class="filter-card">
            <template #header>
              <span>作者筛选</span>
            </template>
            <el-select
              v-model="selectedAuthor"
              @change="handleFilterChange"
              placeholder="选择作者"
              clearable
            >
              <el-option
                v-for="author in authorList"
                :key="author.id"
                :value="author.id"
                :label="author.username"
              />
            </el-select>
          </el-card>

          <el-card shadow="never" class="category-card">
            <template #header>
              <span>公式分类</span>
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

          <el-card shadow="never" class="filter-card">
            <template #header>
              <span>难度筛选</span>
            </template>
            <el-checkbox-group v-model="selectedDifficulties" @change="handleFilterChange">
              <el-checkbox value="基础" label="基础" border>基础</el-checkbox>
              <el-checkbox value="进阶" label="进阶" border>进阶</el-checkbox>
              <el-checkbox value="困难" label="困难" border>困难</el-checkbox>
            </el-checkbox-group>
          </el-card>
        </div>
      </el-col>

      <el-col :xs="24" :sm="16" :md="18">
        <div class="main-content">
          <div class="toolbar">
            <span class="result-count">共 {{ total }} 个公式</span>
            <div class="toolbar-right">
              <el-radio-group
                v-model="viewMode"
                size="small"
                class="view-mode-switch"
                @change="handleViewModeChange"
              >
                <el-radio-button value="card">
                  <el-icon><Grid /></el-icon>
                  <span class="mode-text">卡片</span>
                </el-radio-button>
                <el-radio-button value="compact">
                  <el-icon><Menu /></el-icon>
                  <span class="mode-text">紧凑</span>
                </el-radio-button>
              </el-radio-group>
              <el-button type="primary" size="small" @click="showEditor = true">
                上传公式
              </el-button>
              <el-select
                v-model="sortBy"
                @change="handleSortChange"
                style="width: 120px; margin-left: 10px"
              >
                <el-option label="默认排序" value="default" />
                <el-option label="难度升序" value="difficulty_asc" />
                <el-option label="难度降序" value="difficulty_desc" />
                <el-option label="浏览量降序" value="views_desc" />
                <el-option label="浏览量升序" value="views_asc" />
              </el-select>
            </div>
          </div>

          <div v-if="viewMode === 'card'" class="formula-grid">
            <el-card
              v-for="formula in formulaList"
              :key="formula.id"
              class="formula-card"
              @click="handleFormulaClick(formula)"
              hover
            >
              <div class="formula-header">
                <span class="formula-name">{{ formula.name }}</span>
                <el-tag :type="difficultyTagType(formula.difficulty)" size="small" effect="plain">
                  {{ difficultyLabel(formula.difficulty) }}
                </el-tag>
              </div>
              <div class="formula-notation">{{ formula.notation }}</div>
              <div v-if="formula.thumbnail" class="formula-thumbnail">
                <img :src="formula.thumbnail" :alt="formula.name" />
              </div>
              <div v-else class="formula-thumbnail placeholder">
                <el-icon size="48" color="#ccc">
                  <Picture />
                </el-icon>
              </div>
              <div class="formula-footer">
                <div class="footer-left">
                  <span class="view-count">浏览：{{ formula.view_count || 0 }}次</span>
                  <span class="category-tag">公式分类：{{ formula.category?.name }}</span>
                  <span v-if="formula.author" class="author-name"
                    >作者：{{ formula.author.username }}</span
                  >
                </div>
                <div class="footer-right">
                  <el-button
                    v-if="isFormulaAuthor(formula)"
                    type="primary"
                    link
                    size="small"
                    @click.stop="handleEditFormula(formula)"
                    icon="Edit"
                  >
                    编辑
                  </el-button>
                  <el-button
                    v-if="isFormulaAuthor(formula)"
                    type="danger"
                    link
                    size="small"
                    @click.stop="handleDeleteFormula(formula)"
                    icon="Delete"
                  >
                    删除
                  </el-button>
                  <el-button
                    type="primary"
                    link
                    size="small"
                    @click.stop="toggleCollection(formula)"
                    :icon="isCollected(formula.id) ? 'Star' : 'Star'"
                    :class="{ collected: isCollected(formula.id) }"
                  >
                    {{ isCollected(formula.id) ? '已收藏' : '收藏' }}
                  </el-button>
                </div>
              </div>
            </el-card>
          </div>

          <div v-else class="formula-grid compact">
            <!-- 紧凑模式：仅缩略图 + 公式记号，名称作为悬停提示 -->
            <el-card
              v-for="formula in formulaList"
              :key="formula.id"
              class="compact-card"
              shadow="hover"
              :title="formula.name"
              @click="handleFormulaClick(formula)"
            >
              <div class="compact-thumbnail">
                <img
                  v-if="formula.thumbnail"
                  :src="formula.thumbnail"
                  :alt="formula.name"
                  loading="lazy"
                />
                <el-icon v-else size="28" color="#ccc">
                  <Picture />
                </el-icon>
                <span
                  class="difficulty-dot"
                  :class="`difficulty-${formula.difficulty}`"
                ></span>
                <el-button
                  class="compact-collect"
                  circle
                  size="small"
                  :class="{ collected: isCollected(formula.id) }"
                  @click.stop="toggleCollection(formula)"
                >
                  <el-icon><Star /></el-icon>
                </el-button>
              </div>
              <div class="compact-notation" :title="formula.notation">
                <span>{{ formula.notation }}</span>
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
        <el-card shadow="never" class="filter-card">
          <template #header>
            <span>作者筛选</span>
          </template>
          <el-select
            v-model="selectedAuthor"
            @change="handleFilterChange"
            placeholder="选择作者"
            clearable
            style="width: 100%"
          >
            <el-option
              v-for="author in authorList"
              :key="author.id"
              :value="author.id"
              :label="author.username"
            />
          </el-select>
        </el-card>

        <el-card shadow="never" class="category-card">
          <template #header>
            <span>公式分类</span>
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

        <el-card shadow="never" class="filter-card">
          <template #header>
            <span>难度筛选</span>
          </template>
          <el-checkbox-group v-model="selectedDifficulties" @change="handleFilterChange">
            <el-checkbox value="基础" label="基础" border>基础</el-checkbox>
            <el-checkbox value="进阶" label="进阶" border>进阶</el-checkbox>
            <el-checkbox value="困难" label="困难" border>困难</el-checkbox>
          </el-checkbox-group>
        </el-card>

        <div class="mobile-filter-actions">
          <el-button @click="resetMobileFilters" plain>重置</el-button>
          <el-button type="primary" @click="mobileFilterVisible = false">确定</el-button>
        </div>
      </div>
    </el-drawer>

    <el-dialog
      v-model="showDetailDialog"
      :title="selectedFormula?.name"
      :width="isMobile ? '95%' : '900px'"
      append-to-body
      class="formula-detail-dialog"
    >
      <div v-if="selectedFormula" class="formula-detail">
        <el-row :gutter="20">
          <el-col :xs="24" :sm="8">
            <div class="detail-info compact">
              <div class="detail-item">
                <span class="label">公式记号：</span>
                <code class="notation">{{ selectedFormula.notation }}</code>
              </div>
              <div class="detail-item">
                <span class="label">逆公式：</span>
                <code class="notation">{{ selectedFormula.inverse_notation }}</code>
              </div>
              <div class="detail-item detail-meta-item">
                <span class="label">分类：</span>
                <el-tag size="small">{{ selectedFormula.category?.name }}</el-tag>
              </div>
              <div class="detail-item detail-meta-item">
                <span class="label">难度：</span>
                <el-tag :type="difficultyTagType(selectedFormula.difficulty)" size="small">
                  {{ difficultyLabel(selectedFormula.difficulty) }}
                </el-tag>
              </div>
              <div v-if="selectedFormula.author" class="detail-item detail-meta-item">
                <span class="label">作者：</span>
                <span>{{ selectedFormula.author.username }}</span>
              </div>
              <div v-if="selectedFormula.description" class="detail-item">
                <span class="label">描述：</span>
                <span>{{ selectedFormula.description }}</span>
              </div>
              <div v-if="selectedFormula.thumbnail" class="detail-thumbnail">
                <img :src="selectedFormula.thumbnail" :alt="selectedFormula.name" />
              </div>
            </div>
          </el-col>
          <el-col :xs="24" :sm="16">
            <div class="detail-demo">
              <h4>3D演示</h4>
              <CubeDemo :formula="selectedFormula" />
            </div>
          </el-col>
        </el-row>
      </div>
      <template #footer>
        <div v-if="selectedFormula" style="text-align: left; flex: 1">
          <el-button
            type="primary"
            link
            size="small"
            :class="{ collected: isCollected(selectedFormula.id) }"
            @click="toggleCollection(selectedFormula)"
          >
            {{ isCollected(selectedFormula.id) ? '已收藏' : '收藏' }}
          </el-button>
          <template v-if="isFormulaAuthor(selectedFormula)">
            <el-button
              type="primary"
              size="small"
              @click="handleEditFormula(selectedFormula)"
              icon="Edit"
              >编辑</el-button
            >
            <el-button
              type="danger"
              size="small"
              @click="handleDeleteFormula(selectedFormula)"
              icon="Delete"
              >删除</el-button
            >
          </template>
        </div>
        <el-button @click="showDetailDialog = false">关闭</el-button>
      </template>
    </el-dialog>

    <FormulaEditor
      :visible="showEditor"
      :edit-formula="editFormula"
      @close="handleEditorClose"
      @success="handleFormulaSuccess"
    />
  </div>
</template>

<script setup>
/**
 * FormulaLibrary.vue - 公式库组件
 *
 * 核心职责：
 * 1. 展示公式分类树形结构（按方法/阶段分组）
 * 2. 支持多维度筛选（分类、难度、搜索关键词）
 * 3. 支持排序（默认、难度升序、难度降序）
 * 4. 分页展示公式列表
 * 5. 公式详情弹窗（包含 3D 动画演示）
 * 6. 公式收藏/取消收藏功能
 *
 * 设计要点：
 * - 分类数据通过 buildCategoryTree 转换为树形结构，便于展示
 * - 收藏状态通过 collectedFormulaIds 数组管理，避免频繁 API 查询
 * - 支持 URL query 参数预加载指定公式详情
 */

import { ref, computed, onMounted, onUnmounted } from 'vue'
import { useRoute } from 'vue-router'
import { ElMessage, ElMessageBox } from 'element-plus'
import { Picture, Star, Filter, Grid, Menu } from '@element-plus/icons-vue'
import {
  getFormulaCategories,
  getFormulaList,
  getFormulaDetail,
  getMyCollections,
  addCollection,
  removeCollection,
  getFormulaAuthors,
  deleteFormula,
} from '../../api/formula'
import CubeDemo from './CubeDemo.vue'
import FormulaEditor from './FormulaEditor.vue'

const route = useRoute()

// 响应式状态
const categoryList = ref([]) // 分类列表（原始数据）
const categoryTree = ref([]) // 分类树（树形结构）
const formulaList = ref([]) // 公式列表
const total = ref(0) // 公式总数
const currentPage = ref(1) // 当前页码
// 视图模式：card 卡片（完整信息）/ compact 紧凑（缩略图 + 公式记号）
const viewMode = ref(localStorage.getItem('formula_view_mode') || 'card')
// 每页数量随视图模式变化，紧凑模式同屏显示更多公式
const pageSize = computed(() => (viewMode.value === 'compact' ? 36 : 12))
const selectedCategory = ref(null) // 选中的分类 ID
const selectedDifficulties = ref([]) // 选中的难度级别
const searchKeyword = ref('') // 搜索关键词
const sortBy = ref('default') // 排序方式
const showDetailDialog = ref(false) // 是否显示详情弹窗
const showEditor = ref(false) // 是否显示公式编辑器
const selectedFormula = ref(null) // 选中的公式对象
const selectedAuthor = ref(null) // 选中的作者 ID
const authorList = ref([]) // 作者列表
const collectedFormulaIds = ref([]) // 已收藏的公式 ID 列表
const editFormula = ref(null) // 正在编辑的公式对象
const collectionMap = ref({}) // 收藏映射表（备用）

// 移动端相关
const mobileFilterVisible = ref(false) // 移动端筛选抽屉可见性
const isMobile = ref(false) // 是否为移动端

const checkMobile = () => {
  isMobile.value = window.innerWidth < 768
}

const handleResize = () => {
  checkMobile()
}

const handleMobileCategoryClick = (data) => {
  if (data.raw) {
    selectedCategory.value = data.raw.id
  } else {
    selectedCategory.value = null
  }
  currentPage.value = 1
  loadFormulas()
}

const resetMobileFilters = () => {
  selectedCategory.value = null
  selectedDifficulties.value = []
  selectedAuthor.value = null
  currentPage.value = 1
  loadFormulas()
}
const difficultyLabel = (level) => {
  if (level === 1) return '基础'
  if (level === 2) return '进阶'
  return '困难'
}
const difficultyTagType = (level) => {
  if (level === 1) return 'success'
  if (level === 2) return 'warning'
  return 'danger'
}
const buildCategoryTree = (categories) => {
  const methods = {}
  categories.forEach((cat) => {
    if (!methods[cat.method]) {
      methods[cat.method] = {
        id: `method_${cat.method}`,
        name: `${cat.order}阶 - ${cat.method}`,
        children: [],
      }
    }
    methods[cat.method].children.push({
      id: cat.id,
      name: cat.name,
      raw: cat,
    })
  })
  return Object.values(methods)
}
const handleCategoryClick = (data) => {
  if (data.raw) {
    selectedCategory.value = data.raw.id
  } else {
    selectedCategory.value = null
  }
  currentPage.value = 1
  loadFormulas()
}
const handleFilterChange = () => {
  currentPage.value = 1
  loadFormulas()
}
const handleSearch = () => {
  currentPage.value = 1
  loadFormulas()
}
const handleSortChange = () => {
  currentPage.value = 1
  loadFormulas()
}
// 切换视图模式：记住偏好，回到第一页并按新的每页数量重新加载
const handleViewModeChange = () => {
  localStorage.setItem('formula_view_mode', viewMode.value)
  currentPage.value = 1
  loadFormulas()
}
const handlePageChange = (page) => {
  currentPage.value = page
  loadFormulas()
}
const handleFormulaClick = async (formula) => {
  try {
    const res = await getFormulaDetail(formula.id)
    if (res.code === 100) {
      selectedFormula.value = res.data
      showDetailDialog.value = true
    }
  } catch (error) {
    console.error('加载公式详情失败', error)
    selectedFormula.value = formula
    showDetailDialog.value = true
  }
}
const isCollected = (formulaId) => {
  return collectedFormulaIds.value.includes(formulaId)
}
const isLoggedIn = () => Boolean(localStorage.getItem('token'))
const isFormulaAuthor = (formula) => {
  const user = JSON.parse(localStorage.getItem('user') || 'null')
  return user && formula.author && formula.author.id === user.id
}
const handleEditFormula = (formula) => {
  editFormula.value = formula
  showEditor.value = true
}
const handleDeleteFormula = async (formula) => {
  try {
    await ElMessageBox.confirm(
      `确定要删除公式「${formula.name}」吗？此操作不可恢复。`,
      '删除确认',
      { type: 'warning', confirmButtonText: '删除', cancelButtonText: '取消' }
    )
  } catch {
    return
  }
  try {
    const res = await deleteFormula(formula.id)
    if (res.code === 100) {
      ElMessage.success('删除成功')
      showDetailDialog.value = false
      loadFormulas()
    } else {
      ElMessage.error(res.msg || '删除失败')
    }
  } catch (error) {
    ElMessage.error('删除失败')
  }
}
const loadCollections = async () => {
  if (!isLoggedIn()) {
    collectedFormulaIds.value = []
    return
  }

  try {
    const res = await getMyCollections()
    if (res.code === 100) {
      const formulas = res.data.results || res.data
      collectedFormulaIds.value = formulas.map((f) => f.id)
    }
  } catch (error) {
    console.error('加载收藏列表失败', error)
  }
}
const toggleCollection = async (formula) => {
  if (!isLoggedIn()) {
    ElMessage.warning('请先登录')
    return
  }

  if (isCollected(formula.id)) {
    try {
      await removeCollection(formula.id)
      collectedFormulaIds.value = collectedFormulaIds.value.filter((id) => id !== formula.id)
      ElMessage.success('取消收藏成功')
    } catch (error) {
      ElMessage.error('取消收藏失败')
    }
  } else {
    try {
      await addCollection(formula.id)
      collectedFormulaIds.value.push(formula.id)
      ElMessage.success('收藏成功')
    } catch (error) {
      ElMessage.error('收藏失败')
    }
  }
}
const loadCategories = async () => {
  try {
    const res = await getFormulaCategories()
    if (res.code === 100) {
      categoryList.value = res.data
      categoryTree.value = buildCategoryTree(res.data)
    }
  } catch (error) {
    ElMessage.error('加载分类失败')
  }
}
const loadAuthors = async () => {
  try {
    const res = await getFormulaAuthors()
    if (res.code === 100) {
      const seen = new Set()
      authorList.value = (res.data.authors || []).filter((a) => {
        if (seen.has(a.id)) return false
        seen.add(a.id)
        return true
      })
    }
  } catch (error) {
    console.error('加载作者列表失败', error)
  }
}
const loadFormulas = async () => {
  const params = {
    page: currentPage.value,
    page_size: pageSize.value,
  }
  if (selectedCategory.value) {
    params.category = selectedCategory.value
  }
  if (selectedDifficulties.value.length > 0) {
    const difficultyMap = { 基础: [1], 进阶: [2], 困难: [3] }
    const difficultyValues = selectedDifficulties.value.flatMap((d) => difficultyMap[d] || [])
    params.difficulty = difficultyValues.join(',')
  }
  if (selectedAuthor.value) {
    params.created_by = selectedAuthor.value
  }
  if (searchKeyword.value.trim()) {
    params.search = searchKeyword.value.trim()
  }
  if (sortBy.value !== 'default') {
    const orderMap = {
      difficulty_asc: 'difficulty',
      difficulty_desc: '-difficulty',
      views_desc: '-view_count',
      views_asc: 'view_count',
    }
    params.ordering = orderMap[sortBy.value]
  }
  try {
    const res = await getFormulaList(params)
    if (res.code === 100) {
      formulaList.value = res.data.results
      total.value = res.data.count
    }
  } catch (error) {
    ElMessage.error('加载公式失败')
  }
}
const handleFormulaSuccess = () => {
  ElMessage.success('公式提交成功')
  currentPage.value = 1
  loadFormulas()
}
const handleEditorClose = () => {
  showEditor.value = false
  editFormula.value = null
}
const openFormulaById = async (formulaId) => {
  try {
    const res = await getFormulaDetail(formulaId)
    if (res.code === 100) {
      selectedFormula.value = res.data
      showDetailDialog.value = true
    }
  } catch (error) {
    console.error('加载公式详情失败', error)
  }
}

onMounted(() => {
  loadCategories()
  loadFormulas()
  loadCollections()
  loadAuthors()

  const formulaId = route.query.formula_id
  if (formulaId) {
    openFormulaById(formulaId)
  }

  checkMobile()
  window.addEventListener('resize', handleResize)
})

onUnmounted(() => {
  window.removeEventListener('resize', handleResize)
})
</script>

<style scoped>
.formula-library {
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
.filter-card,
.search-card {
  border-radius: 8px;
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

.toolbar-right {
  display: flex;
  align-items: center;
}

.formula-grid {
  display: grid;
  grid-template-columns: repeat(auto-fill, minmax(280px, 1fr));
  gap: 16px;
}

.formula-card {
  cursor: pointer;
  transition: all 0.3s;
  border-radius: 8px;
}

.formula-card:hover {
  transform: translateY(-4px);
  box-shadow: 0 8px 24px rgba(0, 0, 0, 0.12);
}

/* 视图切换：卡片 / 紧凑 */
.view-mode-switch {
  margin-right: 10px;
}

.view-mode-switch .el-icon {
  vertical-align: -2px;
}

.view-mode-switch .mode-text {
  margin-left: 3px;
}

/* 紧凑模式：仅缩略图 + 公式记号，同屏展示更多公式 */
.formula-grid.compact {
  grid-template-columns: repeat(auto-fill, minmax(120px, 1fr));
  gap: 12px;
}

.compact-card {
  cursor: pointer;
  border-radius: 8px;
  transition: all 0.3s;
}

.compact-card:hover {
  transform: translateY(-3px);
  box-shadow: 0 6px 18px rgba(0, 0, 0, 0.12);
}

.compact-card :deep(.el-card__body) {
  padding: 8px;
}

.compact-thumbnail {
  position: relative;
  width: 100%;
  aspect-ratio: 1 / 1;
  border-radius: 4px;
  overflow: hidden;
  background: #f5f7fa;
  display: flex;
  align-items: center;
  justify-content: center;
}

.compact-thumbnail img {
  width: 100%;
  height: 100%;
  object-fit: contain;
}

.difficulty-dot {
  position: absolute;
  top: 6px;
  right: 6px;
  width: 8px;
  height: 8px;
  border-radius: 50%;
  box-shadow: 0 0 0 2px rgba(255, 255, 255, 0.85);
}

.difficulty-1 {
  background: #67c23a;
}

.difficulty-2 {
  background: #e6a23c;
}

.difficulty-3 {
  background: #f56c6c;
}

/* 紧凑卡片收藏按钮：悬浮在缩略图右下角，不占额外高度 */
.compact-collect {
  position: absolute;
  right: 4px;
  bottom: 4px;
  width: 26px;
  height: 26px;
  padding: 0;
  border: none;
  background: rgba(255, 255, 255, 0.92);
  box-shadow: 0 1px 4px rgba(0, 0, 0, 0.18);
  color: #909399;
}

.compact-collect.collected {
  color: #e6a23c;
}

.compact-notation {
  margin-top: 6px;
  /* 固定两行高度：单行时垂直居中，两行放不下时截断 */
  height: 2.6em;
  display: flex;
  align-items: center;
  justify-content: center;
  font-family: 'Courier New', monospace;
  font-size: 13px;
  line-height: 1.3;
  color: #e6a23c;
  text-align: center;
  overflow: hidden;
}

.compact-notation span {
  display: -webkit-box;
  -webkit-line-clamp: 2;
  -webkit-box-orient: vertical;
  overflow: hidden;
  overflow-wrap: anywhere;
}

.formula-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 8px;
}

.formula-name {
  font-size: 16px;
  font-weight: 600;
  color: #303133;
}

.category-tag {
  font-size: 12px;
  color: #909399;
}

.view-count {
  font-size: 12px;
  color: #909399;
}

.author-name {
  font-size: 12px;
  color: #606266;
}

.formula-notation {
  font-family: 'Courier New', monospace;
  font-size: 13px;
  color: #e6a23c;
  background: #f5f7fa;
  padding: 6px 10px;
  border-radius: 4px;
  margin-bottom: 12px;
  overflow: hidden;
  text-overflow: ellipsis;
  white-space: nowrap;
}

.formula-thumbnail {
  width: 100%;
  height: 150px;
  border-radius: 4px;
  overflow: hidden;
  margin-bottom: 12px;
}

.formula-thumbnail img {
  width: 100%;
  height: 100%;
  object-fit: contain;
  background: #f5f7fa;
}

.formula-thumbnail.placeholder {
  display: flex;
  align-items: center;
  justify-content: center;
  background: #f5f7fa;
}

.formula-footer {
  display: flex;
  justify-content: space-between;
  align-items: center;
}

.category-tag {
  font-size: 12px;
  color: #909399;
}

.author-tag {
  font-size: 12px;
  color: #1890ff;
  margin-left: 8px;
}

.footer-left {
  display: flex;
  align-items: center;
  gap: 24px;
}

.collected {
  color: #e6a23c;
}

.pagination-wrapper {
  display: flex;
  justify-content: center;
  margin-top: 30px;
}

.formula-detail {
  padding: 10px;
  max-height: 65vh;
  overflow-y: auto;
}

.detail-thumbnail {
  width: 100%;
  height: 200px;
  border-radius: 8px;
  overflow: hidden;
  margin-bottom: 20px;
  background: #f5f7fa;
}

.detail-thumbnail img {
  width: 100%;
  height: 100%;
  object-fit: contain;
}

.no-thumbnail {
  display: flex;
  align-items: center;
  justify-content: center;
  height: 100%;
}

.detail-info {
  display: flex;
  flex-direction: column;
  gap: 10px;
}

.detail-info.compact {
  gap: 8px;
}

.detail-info.compact .detail-item {
  flex-direction: column;
  align-items: flex-start;
  gap: 4px;
}

.detail-info.compact .detail-item.detail-meta-item {
  flex-direction: row;
  align-items: center;
}

.detail-info.compact .detail-item .label {
  font-size: 12px;
  min-width: auto;
}

.detail-info.compact .detail-item code.notation {
  font-size: 13px;
  padding: 3px 8px;
}

.detail-info.compact .detail-thumbnail {
  margin-top: 10px;
  width: 100%;
  height: 120px;
  border-radius: 6px;
  overflow: hidden;
  background: #f5f7fa;
}

.detail-info.compact .detail-thumbnail img {
  width: 100%;
  height: 100%;
  object-fit: contain;
}

.detail-item {
  display: flex;
  flex-wrap: wrap;
  align-items: center;
  gap: 8px;
}

.detail-item .label {
  font-size: 14px;
  color: #909399;
  min-width: 70px;
}

.detail-item code.notation {
  font-family: 'Courier New', monospace;
  font-size: 14px;
  color: #e6a23c;
  background: #23232e;
  padding: 4px 12px;
  border-radius: 4px;
}

.detail-demo {
  display: flex;
  flex-direction: column;
  gap: 10px;
}

.detail-demo h4 {
  margin: 0;
  font-size: 15px;
  color: #303133;
  border-bottom: 1px solid #e4e7ed;
  padding-bottom: 8px;
}

/* 移动端适配 */
@media (max-width: 768px) {
  .formula-library {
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

  /* 工具栏浓缩为一行 */
  .toolbar {
    flex-direction: row;
    align-items: center;
    gap: 8px;
    margin-bottom: 10px;
    flex-wrap: wrap;
  }

  .result-count {
    font-size: 12px;
    flex-shrink: 0;
  }

  .toolbar-right {
    width: auto;
    margin-left: auto;
    gap: 6px;
  }

  .toolbar-right .el-button {
    padding: 6px 10px;
    font-size: 12px;
  }

  .toolbar-right .el-select {
    width: 90px !important;
    margin-left: 0 !important;
  }

  .toolbar-right .el-select :deep(.el-input__wrapper) {
    padding: 0 8px;
  }

  /* 公式卡片 */
  .formula-grid {
    grid-template-columns: repeat(auto-fill, minmax(160px, 1fr));
    gap: 10px;
  }

  /* 紧凑模式：手机每行约 3 个 */
  .formula-grid.compact {
    grid-template-columns: repeat(auto-fill, minmax(90px, 1fr));
    gap: 8px;
  }

  .compact-notation {
    margin-top: 4px;
    font-size: 12px;
  }

  /* 视图切换在手机上只显示图标，节省工具栏空间 */
  .view-mode-switch {
    margin-right: 0;
  }

  .view-mode-switch .mode-text {
    display: none;
  }

  .view-mode-switch :deep(.el-radio-button__inner) {
    padding: 5px 8px;
  }

  .formula-card :deep(.el-card__body) {
    padding: 10px;
  }

  .formula-header {
    margin-bottom: 6px;
    gap: 6px;
  }

  .formula-name {
    font-size: 14px;
  }

  .formula-notation {
    font-size: 11px;
    padding: 4px 8px;
    margin-bottom: 8px;
  }

  .formula-thumbnail {
    height: 100px;
    margin-bottom: 8px;
  }

  .formula-footer {
    flex-direction: column;
    align-items: flex-start;
    gap: 6px;
  }

  .footer-left {
    flex-wrap: wrap;
    gap: 8px;
    width: 100%;
  }

  .footer-right {
    width: 100%;
    display: flex;
    justify-content: flex-end;
    gap: 2px;
  }

  .footer-right .el-button {
    font-size: 11px;
    padding: 4px 6px;
  }

  .view-count,
  .category-tag,
  .author-name {
    font-size: 11px;
  }

  /* 分页缩小 */
  .pagination-wrapper {
    margin-top: 16px;
  }

  .pagination-wrapper :deep(.el-pagination) {
    font-size: 12px;
  }

  .pagination-wrapper :deep(.el-pagination .btn-prev),
  .pagination-wrapper :deep(.el-pagination .btn-next),
  .pagination-wrapper :deep(.el-pagination .el-pager li) {
    min-width: 28px;
    height: 28px;
    line-height: 26px;
    font-size: 12px;
  }

  /* 详情弹窗移动端适配 */
  .formula-detail {
    max-height: 75vh;
  }

  .formula-detail :deep(.el-col) {
    margin-bottom: 16px;
  }

  .formula-detail :deep(.el-col:last-child) {
    margin-bottom: 0;
  }

  /* 移动端 3D 演示在上，公式信息在下 */
  .formula-detail .detail-demo {
    order: -1;
  }

  .formula-detail :deep(.el-col:nth-child(1)) {
    order: 1;
  }

  .formula-detail :deep(.el-col:nth-child(2)) {
    order: -1;
    margin-bottom: 12px;
  }

  .detail-thumbnail {
    height: 160px;
    margin-bottom: 12px;
  }
}

@media (max-width: 480px) {
  .formula-grid {
    grid-template-columns: 1fr;
  }

  .formula-thumbnail {
    height: 120px;
  }

  .formula-footer {
    flex-direction: row;
    align-items: center;
  }

  .footer-left {
    width: auto;
  }

  .footer-right {
    width: auto;
  }
}
</style>
