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
  // 连接代号：每次建连递增。旧连接迟到的回调（onopen/onmessage/onclose）因代号不匹配被忽略，
  // 避免刷新 token 主动重连时，旧连接的 onclose 误停新连接心跳、误置连接状态
  let connectionId = 0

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
   * 解析 JWT 的过期时间戳（毫秒），解析失败返回 0
   */
  const getTokenExpireAt = (token) => {
    try {
      const payload = token.split('.')[1]
      if (!payload) return 0
      const base64 = payload.replace(/-/g, '+').replace(/_/g, '/')
      const padded = base64 + '='.repeat((4 - (base64.length % 4)) % 4)
      const data = JSON.parse(atob(padded))
      return typeof data.exp === 'number' ? data.exp * 1000 : 0
    } catch (err) {
      return 0
    }
  }

  /**
   * 建立 WebSocket 连接
   * 自动从 user store 读取最新 token，无需传入
   */
  const connect = () => {
    const token = getCurrentToken()
    if (!token) return
    if (ws && (ws.readyState === WebSocket.OPEN || ws.readyState === WebSocket.CONNECTING)) return

    // access token 已过期时，先用一次需鉴权的 HTTP 请求触发统一的 401 刷新流程；
    // 刷新成功后响应拦截器会调用 refreshConnection() 用新 token 重连，
    // 避免拿过期 token 反复建连被服务端 4001 拒绝
    const expireAt = getTokenExpireAt(token)
    if (expireAt && expireAt <= Date.now()) {
      fetchUnreadCount()
      return
    }

    manuallyDisconnected = false
    // 递增代号后，旧连接后续触发的任何回调都会因 id 不匹配被忽略
    const id = ++connectionId
    const url = `${getWsUrl()}?token=${token}`
    const socket = new WebSocket(url)
    ws = socket
    // 清理可能残留的旧心跳，避免同一时段发出多个 ping
    stopHeartbeat()

    socket.onopen = () => {
      if (id !== connectionId) return
      wsConnected.value = true
      reconnectDelay = 1000 // 连接成功，重置重连延迟
      startHeartbeat()
    }

    socket.onmessage = (event) => {
      if (id !== connectionId) return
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

    socket.onclose = (event) => {
      if (id !== connectionId) return
      wsConnected.value = false
      stopHeartbeat()
      // 4001：服务端认证失败（token 过期或已进入黑名单）。走一次 HTTP 鉴权：
      // 过期会触发刷新并重连，被拉黑则刷新失败、由拦截器清登录态并断开
      if (event?.code === 4001) {
        fetchUnreadCount()
      }
      if (!manuallyDisconnected) {
        scheduleReconnect()
      }
    }

    socket.onerror = () => {
      // 只关闭自身，避免旧连接报错时误关新连接
      socket.close()
    }
  }

  /**
   * 刷新 WebSocket 连接（token 变更后调用，用新 token 重连）
   */
  const refreshConnection = () => {
    if (!getCurrentToken()) return
    const oldSocket = ws
    ws = null
    // 先关闭旧连接：connect() 会递增代号，旧连接迟到的 onclose 不再影响新连接
    if (oldSocket) oldSocket.close()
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
   * connect() 会检查 token 有效期，过期时先走 HTTP 刷新流程再建连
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
    // 使当前连接的回调失效，防止关闭后 onclose 再触发重连
    connectionId += 1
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
