<template>
  <!-- 通知铃铛组件：点击展开通知列表 -->
  <el-popover
    v-model:visible="visible"
    placement="bottom-end"
    :width="360"
    trigger="click"
    popper-class="notification-popover"
    @show="handlePopoverShow"
  >
    <template #reference>
      <div class="notification-bell" @click.stop>
        <el-badge :value="unreadCount" :max="99" :hidden="unreadCount <= 0" class="bell-badge">
          <el-icon size="24" color="#409EFF">
            <Bell />
          </el-icon>
        </el-badge>
      </div>
    </template>

    <div class="notification-panel">
      <div class="panel-header">
        <span class="panel-title">通知</span>
        <el-button link type="primary" size="small" @click="handleMarkAllRead" v-if="unreadCount > 0">
          全部已读
        </el-button>
      </div>

      <div class="notification-list" v-loading="loading">
        <template v-if="list.length > 0">
          <div
            v-for="item in list"
            :key="item.id"
            class="notification-item"
            :class="{ unread: !item.is_read }"
            @click="handleItemClick(item)"
          >
            <el-avatar :size="36" :src="item.actor_avatar_url || defaultAvatar" />
            <div class="item-content">
              <div class="item-text">
                <span v-if="item.actor_username" class="actor-name">{{ item.actor_username }}</span>
                {{ getNotificationText(item) }}
              </div>
              <div class="item-time">{{ formatTime(item.created_at) }}</div>
            </div>
            <div class="unread-dot" v-if="!item.is_read"></div>
          </div>
        </template>
        <div v-else class="empty-state">
          <el-icon size="48" color="#c0c4cc">
            <Bell />
          </el-icon>
          <p>暂无通知</p>
        </div>
      </div>
    </div>
  </el-popover>
</template>

<script setup>
/**
 * NotificationBell.vue - 通知铃铛组件
 *
 * 功能：
 *   1. 显示未读消息数徽标
 *   2. 点击展开通知列表
 *   3. 单条点击标记已读并跳转到对应业务页面
 *   4. 全部标记已读
 *   5. WebSocket 实时更新未读数
 */

import { ref, computed, onMounted } from 'vue'
import { useRouter } from 'vue-router'
import { Bell } from '@element-plus/icons-vue'
import { useNotificationStore } from '@/stores/notification'
import { useUserStore } from '@/stores/user'
import defaultAvatar from '@/assets/default_avatar.svg'

const router = useRouter()
const notificationStore = useNotificationStore()
const userStore = useUserStore()

const visible = ref(false)
const unreadCount = computed(() => notificationStore.unreadCount)
const list = computed(() => notificationStore.list)
const loading = computed(() => notificationStore.loading)

/**
 * 根据通知类型生成展示文本
 */
const getNotificationText = (item) => {
  const extra = item.extra || {}
  const orderNo = extra.order_no || ''
  const afterSaleNo = extra.after_sale_no || ''
  const map = {
    like_post: '赞了你的帖子',
    comment_post: '评论了你的帖子',
    like_comment: '赞了你的评论',
    collect_post: '收藏了你的帖子',
    follow: '关注了你',
    order_paid: `订单 ${orderNo} 已付款`,
    order_shipped: extra.tracking_no
      ? `订单 ${orderNo} 已发货，运单号 ${extra.tracking_no}`
      : `订单 ${orderNo} 已发货`,
    order_completed: `订单 ${orderNo} 已完成`,
    order_refunded: `订单 ${orderNo} 已退款${extra.amount ? ` ¥${extra.amount}` : ''}`,
    after_sale_approved: `售后单 ${afterSaleNo} 已通过审核`,
    after_sale_rejected: `售后单 ${afterSaleNo} 已被拒绝`,
    after_sale_refunded: `售后单 ${afterSaleNo} 退款成功${extra.amount ? ` ¥${extra.amount}` : ''}`,
    after_sale_reshipped: `售后单 ${afterSaleNo} 已换货重发，运单号 ${extra.tracking_no || ''}`,
  }
  return map[item.type] || '有新通知'
}

/**
 * 根据通知类型生成跳转路径
 */
const getNotificationRoute = (item) => {
  const extra = item.extra || {}
  switch (item.type) {
    case 'like_post':
    case 'comment_post':
    case 'collect_post':
      return item.target_id ? `/forum/post/${item.target_id}` : '/forum'
    case 'like_comment':
      return extra.post_id ? `/forum/post/${extra.post_id}` : '/forum'
    case 'follow':
      return item.actor_username ? `/users/${item.actor_username}` : '/users'
    case 'order_paid':
    case 'order_shipped':
    case 'order_completed':
    case 'order_refunded':
      return extra.order_no ? `/shop/order/${extra.order_no}` : '/profiles/orders'
    case 'after_sale_approved':
    case 'after_sale_rejected':
    case 'after_sale_refunded':
    case 'after_sale_reshipped':
      return extra.after_sale_no
        ? `/profiles/after-sales/${extra.after_sale_no}`
        : '/profiles/after-sales'
    default:
      return null
  }
}

/**
 * 格式化时间
 */
const formatTime = (timeStr) => {
  if (!timeStr) return ''
  const date = new Date(timeStr)
  const now = new Date()
  const diff = now - date

  if (diff < 60000) return '刚刚'
  if (diff < 3600000) return `${Math.floor(diff / 60000)} 分钟前`
  if (diff < 86400000) return `${Math.floor(diff / 3600000)} 小时前`
  if (diff < 604800000) return `${Math.floor(diff / 86400000)} 天前`

  return date.toLocaleDateString()
}

/**
 * 展开通知面板时加载列表
 */
const handlePopoverShow = () => {
  notificationStore.fetchList({ page: 1, page_size: 20 })
}

/**
 * 点击单条通知
 */
const handleItemClick = (item) => {
  if (!item.is_read) {
    notificationStore.markRead(item.id)
  }
  const path = getNotificationRoute(item)
  if (path) {
    visible.value = false
    router.push(path)
  }
}

/**
 * 全部标记已读
 */
const handleMarkAllRead = () => {
  notificationStore.markAllAsRead()
}

onMounted(() => {
  if (userStore.token) {
    notificationStore.fetchUnreadCount()
  }
})
</script>

<style scoped>
.notification-bell {
  display: flex;
  align-items: center;
  justify-content: center;
  padding: 0 15px;
  cursor: pointer;
  height: 100%;
}

.bell-badge {
  cursor: pointer;
  display: flex;
  align-items: center;
}

.notification-panel {
  max-height: 480px;
  display: flex;
  flex-direction: column;
}

.panel-header {
  display: flex;
  align-items: center;
  justify-content: space-between;
  padding: 12px 16px;
  border-bottom: 1px solid #ebeef5;
}

.panel-title {
  font-size: 16px;
  font-weight: 600;
  color: #303133;
}

.notification-list {
  flex: 1;
  overflow-y: auto;
  max-height: 400px;
}

.notification-item {
  display: flex;
  align-items: flex-start;
  gap: 12px;
  padding: 12px 16px;
  cursor: pointer;
  transition: background-color 0.2s;
  position: relative;
}

.notification-item:hover {
  background-color: #f5f7fa;
}

.notification-item.unread {
  background-color: #f0f9ff;
}

.notification-item.unread:hover {
  background-color: #e8f4ff;
}

.item-content {
  flex: 1;
  min-width: 0;
}

.item-text {
  font-size: 14px;
  color: #303133;
  line-height: 1.5;
}

.actor-name {
  font-weight: 600;
  color: #409eff;
}

.item-time {
  font-size: 12px;
  color: #909399;
  margin-top: 4px;
}

.unread-dot {
  width: 8px;
  height: 8px;
  border-radius: 50%;
  background-color: #f56c6c;
  flex-shrink: 0;
  margin-top: 8px;
}

.empty-state {
  display: flex;
  flex-direction: column;
  align-items: center;
  justify-content: center;
  padding: 48px 0;
  color: #909399;
  gap: 12px;
}

.empty-state p {
  margin: 0;
  font-size: 14px;
}
</style>
