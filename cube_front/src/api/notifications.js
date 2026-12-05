/**
 * 通知模块 API
 */

import request from '@/http/request'

/**
 * 获取通知列表
 * @param {Object} params - 查询参数
 * @param {number} params.page - 页码
 * @param {number} params.page_size - 每页数量
 * @param {boolean} [params.unread_only] - 只看未读
 */
export function getNotificationList(params) {
  return request.get('/api/notifications/', { params })
}

/**
 * 获取未读通知数量
 */
export function getUnreadCount() {
  return request.get('/api/notifications/unread_count/')
}

/**
 * 标记单条通知已读
 * @param {number} id - 通知 ID
 */
export function markNotificationRead(id) {
  return request.post(`/api/notifications/${id}/mark_read/`)
}

/**
 * 标记全部通知已读
 */
export function markAllRead() {
  return request.post('/api/notifications/mark_all_read/')
}
