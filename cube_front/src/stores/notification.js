/**
 * 通知状态管理 Store
 *
 * 管理通知未读数、通知列表和 WebSocket 实时连接。
 *
 * 设计特点：
 *   - WebSocket 自动重连（指数退避，最大 30 秒）
 *   - 心跳保活（30 秒一次 ping）
 *   - 未读数实时同步，新通知推来时自动 +1
 *   - 登录后自动连接，退出登录自动断开
 */

import { defineStore } from 'pinia'
import { ref } from 'vue'
import { getUnreadCount, getNotificationList, markAllRead, markNotificationRead } from '@/api/notifications'
import { useUserStore } from '@/stores/user'

export const useNotificationStore = defineStore('notification', () => {
  /** 未读通知数 */
  const unreadCount = ref(0)
  /** 通知列表 */
  const list = ref([])
  /** 列表总条数 */
  const total = ref(0)
  /** 是否正在加载 */
  const loading = ref(false)
  /** WebSocket 连接状态 */
  const wsConnected = ref(false)

  let ws = null
  let heartbeatTimer = null
  let reconnectTimer = null
  let reconnectDelay = 1000 // 初始重连延迟 1 秒
  const MAX_RECONNECT_DELAY = 30000 // 最大重连延迟 30 秒
  let manuallyDisconnected = false // 是否手动断开（手动断开不自动重连）

  /**
   * 获取 WebSocket 连接地址
   * 根据当前页面协议自动切换 ws / wss
   */
  const getWsUrl = () => {
    const protocol = window.location.protocol === 'https:' ? 'wss:' : 'ws:'
    const host = window.location.host
    return `${protocol}//${host}/ws/notifications/`
  }

  /**
   * 获取当前最新 token（从 user store 读取，确保 token 刷新后使用新值）
   */
  const getCurrentToken = () => {
    return useUserStore().token || localStorage.getItem('token') || ''
  }

  /**
   * 建立 WebSocket 连接
   * 自动从 user store 读取最新 token，无需传入
   */
  const connect = () => {
    const token = getCurrentToken()
    if (!token) return
    if (ws && (ws.readyState === WebSocket.OPEN || ws.readyState === WebSocket.CONNECTING)) return

    manuallyDisconnected = false
    const url = `${getWsUrl()}?token=${token}`
    ws = new WebSocket(url)

    ws.onopen = () => {
      wsConnected.value = true
      reconnectDelay = 1000 // 连接成功，重置重连延迟
      startHeartbeat()
    }

    ws.onmessage = (event) => {
      try {
        const data = JSON.parse(event.data)
        if (data.type === 'notification') {
          // 收到新通知，未读数 +1，插入列表头部
          unreadCount.value += 1
          list.value.unshift(data.data)
        } else if (data.type === 'pong') {
          // 心跳响应，无需处理
        }
      } catch (err) {
        console.error('通知 WebSocket 消息解析失败:', err)
      }
    }

    ws.onclose = () => {
      wsConnected.value = false
      stopHeartbeat()
      if (!manuallyDisconnected) {
        scheduleReconnect()
      }
    }

    ws.onerror = () => {
      ws?.close()
    }
  }

  /**
   * 刷新 WebSocket 连接（token 变更后调用，用新 token 重连）
   */
  const refreshConnection = () => {
    if (!getCurrentToken()) return
    // 先断开，但标记为非手动断开，让自动重连机制接管（会用新 token）
    if (ws) {
      ws.close()
      ws = null
    }
    // 立即重连（用最新 token），不等 onclose 里的延迟重连
    if (reconnectTimer) {
      clearTimeout(reconnectTimer)
      reconnectTimer = null
    }
    reconnectDelay = 1000
    connect()
  }

  /**
   * 启动心跳
   */
  const startHeartbeat = () => {
    stopHeartbeat()
    heartbeatTimer = setInterval(() => {
      if (ws?.readyState === WebSocket.OPEN) {
        ws.send(JSON.stringify({ type: 'ping' }))
      }
    }, 30000)
  }

  /**
   * 停止心跳
   */
  const stopHeartbeat = () => {
    if (heartbeatTimer) {
      clearInterval(heartbeatTimer)
      heartbeatTimer = null
    }
  }

  /**
   * 调度重连（指数退避）
   * 每次重连都读取最新 token，避免 token 过期后无限重连失败
   */
  const scheduleReconnect = () => {
    if (reconnectTimer) clearTimeout(reconnectTimer)
    reconnectTimer = setTimeout(() => {
      reconnectDelay = Math.min(reconnectDelay * 2, MAX_RECONNECT_DELAY)
      connect()
    }, reconnectDelay)
  }

  /**
   * 断开 WebSocket 连接（手动断开，不自动重连）
   */
  const disconnect = () => {
    manuallyDisconnected = true
    if (reconnectTimer) {
      clearTimeout(reconnectTimer)
      reconnectTimer = null
    }
    stopHeartbeat()
    if (ws) {
      ws.close()
      ws = null
    }
    wsConnected.value = false
  }

  /**
   * 获取未读通知数
   */
  const fetchUnreadCount = async () => {
    try {
      const res = await getUnreadCount()
      if (res?.code === 100) {
        unreadCount.value = res?.data?.count ?? 0
      }
    } catch (err) {
      // 静默失败
    }
  }

  /**
   * 加载通知列表
   * @param {Object} params - 查询参数
   */
  const fetchList = async (params = { page: 1, page_size: 20 }) => {
    loading.value = true
    try {
      const res = await getNotificationList(params)
      if (res?.code === 100) {
        // 兼容分页结构：优先 items/results，兜底为空数组，避免读取 undefined 抛错
        const data = res?.data || {}
        list.value = data.items || data.results || []
        total.value = data.total || data.count || 0
      }
    } catch (err) {
      // 静默失败，避免未捕获的 promise 异常打断页面
    } finally {
      loading.value = false
    }
  }

  /**
   * 标记单条通知已读
   * @param {number} id - 通知 ID
   */
  const markRead = async (id) => {
    try {
      const res = await markNotificationRead(id)
      if (res.code === 100) {
        const item = list.value.find((n) => n.id === id)
        if (item && !item.is_read) {
          item.is_read = true
          if (unreadCount.value > 0) unreadCount.value -= 1
        }
      }
    } catch (err) {
      // 静默失败
    }
  }

  /**
   * 标记全部已读
   */
  const markAllAsRead = async () => {
    try {
      const res = await markAllRead()
      if (res.code === 100) {
        list.value.forEach((n) => (n.is_read = true))
        unreadCount.value = 0
      }
    } catch (err) {
      // 静默失败
    }
  }

  return {
    unreadCount,
    list,
    total,
    loading,
    wsConnected,
    connect,
    disconnect,
    refreshConnection,
    fetchUnreadCount,
    fetchList,
    markRead,
    markAllAsRead,
  }
})
