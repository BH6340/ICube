import * as Sentry from '@sentry/vue'

// 沿用 main.js 已有过滤规则，并忽略常见浏览器噪音
const IGNORE_ERRORS = [
  'toLowerCase',
  'ResizeObserver loop limit exceeded',
  'ResizeObserver loop completed with undelivered notifications.',
]

const SENSITIVE_HEADERS = ['authorization', 'cookie', 'set-cookie', 'x-csrftoken', 'x-api-key']

/**
 * 发送前清洗敏感信息：请求头、请求体、Cookie 与 URL 查询参数
 * @param {object} event Sentry 事件
 * @returns {object} 清洗后的事件
 */
function scrubEvent(event) {
  const request = event?.request
  if (!request) return event

  if (request.headers) {
    for (const key of Object.keys(request.headers)) {
      if (SENSITIVE_HEADERS.includes(key.toLowerCase())) {
        delete request.headers[key]
      }
    }
  }
  delete request.data
  delete request.cookies

  if (typeof request.url === 'string') {
    request.url = request.url.replace(
      /([?&](?:token|access_token|refresh_token|password|secret|key)=)[^&]*/gi,
      '$1[Filtered]'
    )
  }
  return event
}

/**
 * 初始化前端错误追踪（未配置 VITE_SENTRY_DSN 时自动跳过）
 * @param {import('vue').App} app Vue 应用实例
 * @param {import('vue-router').Router} router 路由实例
 */
export function initSentry(app, router) {
  const dsn = import.meta.env.VITE_SENTRY_DSN
  if (!dsn) return

  const rawRate = Number(import.meta.env.VITE_SENTRY_TRACES_SAMPLE_RATE || 0.1)
  const tracesSampleRate = Number.isFinite(rawRate) ? Math.min(Math.max(rawRate, 0), 1) : 0.1
  // 生产构建走同源 /api/report，由 Nginx 转发到 GlitchTip，避免广告拦截与跨域预检；本地 dev 保持直连 DSN
  const tunnel = import.meta.env.PROD ? '/api/report' : undefined

  Sentry.init({
    app,
    dsn,
    tunnel,
    environment: import.meta.env.VITE_SENTRY_ENVIRONMENT || import.meta.env.MODE,
    integrations: [Sentry.browserTracingIntegration({ router })],
    tracesSampleRate,
    sendDefaultPii: false,
    ignoreErrors: IGNORE_ERRORS,
    beforeSend(event) {
      return scrubEvent(event)
    },
  })
}
