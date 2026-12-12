import request from './request';

/** 认证 */
export const authApi = {
  login: (data) => request.post('/auth/login', data),
  // 两步验证第二步：凭 login 返回的一次性 ticket + 6 位动态码换正式令牌
  totpLogin: (data) => request.post('/auth/totp/login', data),
  profile: () => request.get('/auth/profile'),
  // 修改个人资料（昵称 / 邮箱 / 头像）
  updateProfile: (data) => request.put('/auth/profile', data),
  logout: () => request.post('/auth/logout'),
  password: (data) => request.post('/auth/password', data),

  // 两步验证（TOTP）管理
  totpStatus: () => request.get('/auth/totp/status'),
  totpSetup: () => request.post('/auth/totp/setup'),
  totpEnable: (data) => request.post('/auth/totp/enable', data),
  totpDisable: (data) => request.post('/auth/totp/disable', data),
};

/** 数据看板 */
export const dashboardApi = {
  index: () => request.get('/dashboard'),
};

/**
 * 异步导出任务
 *
 * 后台所有导出都走这里：建任务 → 轮询进度 → 点「完成」拿票据下载。
 * 桌宠相关类型：pet_manage_list（桌宠管理）、pet_word_list（词库）、
 * pet_claim_list（领取链接 Excel）、pet_claim_links（领取链接纯文本）。
 */
export const exportTaskApi = {
  create: (data) => request.post('/export/task', data),
  status: (taskId) => request.get(`/export/task/${taskId}`),
  // 轮询超时后让服务端把任务置为失败
  markFailed: (taskId) => request.post(`/export/task/${taskId}/fail`),
  // URL 只带一次性签发的短 TTL 下载票据；JWT 不进 URL，由 axios 拦截器放 Authorization 头
  fileUrl: (taskId, downloadToken = '') => `${import.meta.env.VITE_API_BASE || '/api'}/export/file/${taskId}?download_token=${encodeURIComponent(downloadToken || '')}`,
};

/** 开放平台（应用管理，M3.1） */
export const openAppApi = {
  list: (params) => request.get('/open-app', { params }),
  detail: (id) => request.get(`/open-app/${id}`),
  create: (data) => request.post('/open-app', data),
  update: (id, data) => request.put(`/open-app/${id}`, data),
  setStatus: (id, status) => request.put(`/open-app/${id}/status`, { status }),
  rotate: (id) => request.post(`/open-app/${id}/rotate`),
};

/** C 端用户管理（M3.7） */
export const userManageApi = {
  list: (params) => request.get('/user-manage', { params }),
  create: (data) => request.post('/user-manage', data),
  detail: (id) => request.get(`/user-manage/${id}`),
  update: (id, data) => request.put(`/user-manage/${id}`, data),
  setStatus: (id, status) => request.put(`/user-manage/${id}/status`, { status }),
  resetPassword: (id) => request.post(`/user-manage/${id}/reset-password`),
  points: (id, data) => request.post(`/user-manage/${id}/points`, data),
  exp: (id, data) => request.post(`/user-manage/${id}/exp`, data),
  restore: (id) => request.post(`/user-manage/${id}/restore`),
};

/** 桌面宠物（后台发码与管理） */
export const petManageApi = {
  list: (params) => request.get('/pet-manage', { params }),
  create: (data) => request.post('/pet-manage', data),
  detail: (id) => request.get(`/pet-manage/${id}`),
  setStatus: (id, status) => request.put(`/pet-manage/${id}/status`, { status }),
  setLicenseStatus: (id, status) => request.put(`/pet-manage/${id}/license/status`, { status }),
  // 导出：exportTaskApi.create({ type: 'pet_manage_list', params, filename })
};

/** 桌宠成长规则（经验 / 冷却 / 自然衰减 / 升级，存在 zsk_setting） */
export const petConfigApi = {
  rules: () => request.get('/pet-config'),
  saveRules: (data) => request.post('/pet-config', data),
};

/** 桌宠词库（说句话 / 自动说话的内容源） */
export const petWordApi = {
  list: (params) => request.get('/pet-word', { params }),
  /** 绑定类型下拉：模板库里出现过的 pet_type */
  types: () => request.get('/pet-word/types'),
  create: (data) => request.post('/pet-word', data),
  update: (id, data) => request.put(`/pet-word/${id}`, data),
  setStatus: (id, status) => request.put(`/pet-word/${id}/status`, { status }),
  remove: (id) => request.delete(`/pet-word/${id}`),
  // 导出：exportTaskApi.create({ type: 'pet_word_list', params, filename })
};

/**
 * 桌宠领取链接（闲鱼发卡）
 *
 * 闲鱼个人卖家没有订单 API，所以反过来：先批量生成一次性链接当卡密，
 * 导入闲鱼「自动发货 → 卡密」或阿奇索等工具，付款后由平台自动发一条给买家。
 */
export const petClaimApi = {
  list: (params) => request.get('/pet-claim', { params }),
  create: (data) => request.post('/pet-claim', data),
  /** 生成时可选模板（挂 pet.claim.create 权限，不依赖 pet.create） */
  templates: () => request.get('/pet-claim/templates'),
  // 导出：exportTaskApi.create({ type: 'pet_claim_list' | 'pet_claim_links', params, filename })
  voidLinks: (ids) => request.post('/pet-claim/void', { ids }),
  /** 修改单条链接的第三方订单号（传空字符串表示清空） */
  updateOrderNo: (id, orderNo) => request.post('/pet-claim/order-no', { id, order_no: orderNo }),
};

/**
 * 桌宠模板库（后台上传 exe / 启停 / 编辑 / 删除）
 * 安装包可能上百 MB，上传请求单独放宽超时。
 */export const petTemplateApi = {
  list: (params) => request.get('/pet-template', { params }),
  /** 新增宠物 / 发码时只允许选这里返回的启用模板 */
  enabled: () => request.get('/pet-template/enabled'),
  /** 绑定详情页：已发布且未删除的内容，供下拉搜索 */
  contentOptions: (params) => request.get('/pet-template/content-options', { params }),
  upload: (formData) => request.post('/pet-template', formData, { timeout: 300000 }),
  update: (id, data) => request.put(`/pet-template/${id}`, data),
  setStatus: (id, status) => request.put(`/pet-template/${id}/status`, { status }),
  remove: (id) => request.delete(`/pet-template/${id}`),
};

/** 等级规则（M3.7） */
export const levelApi = {
  list: () => request.get('/level'),
  create: (data) => request.post('/level', data),
  update: (id, data) => request.put(`/level/${id}`, data),
  recalculate: () => request.post('/level/recalculate'),
};

/** 评论审核与配置（M3.7） */
export const commentAuditApi = {
  list: (params) => request.get('/comment-audit', { params }),
  audit: (id, result, note) => request.put(`/comment-audit/${id}/audit`, { result, handle_result: note }),
  update: (id, content) => request.put(`/comment-audit/${id}`, { content }),
  remove: (id) => request.delete(`/comment-audit/${id}`),
  config: () => request.get('/comment-audit/config'),
  saveConfig: (data) => request.put('/comment-audit/config', data),
};

/** 敏感词库（M3.7） */
export const sensitiveApi = {
  update: (id, data) => request.put(`/sensitive-word/${id}`, data),
  list: (params) => request.get('/sensitive-word', { params }),
  create: (data) => request.post('/sensitive-word', data),
  remove: (id) => request.delete(`/sensitive-word/${id}`),
};

/** 举报处理（M3.7） */
export const reportApi = {
  list: (params) => request.get('/report', { params }),
  handle: (id, data) => request.put(`/report/${id}/handle`, data),
};

/** 积分规则与统计（M3.7） */
export const pointConfigApi = {
  rules: () => request.get('/points/rule'),
  saveRules: (data) => request.post('/points/rule', data),
  stat: () => request.get('/points/stat'),
};

/** 内容管理 */
export const contentApi = {
  list: (params) => request.get('/content', { params }),
  detail: (id) => request.get(`/content/${id}`),
  create: (data) => request.post('/content', data),
  update: (id, data) => request.put(`/content/${id}`, data),
  remove: (id) => request.delete(`/content/${id}`),
  batchDelete: (ids) => request.post('/content/batch-delete', { ids }),
  setStatus: (id, status) => request.put(`/content/${id}/status`, { status }),
  setTop: (id, isTop) => request.put(`/content/${id}/top`, { is_top: isTop ? 1 : 0 }),
  // 自动保存（M2.4）
  autosave: (data) => request.post('/content/autosave', data),
  // 回收站（M2.3）
  trash: (params) => request.get('/content/trash', { params }),
  trashDetail: (id) => request.get(`/content/trash/${id}`),
  restore: (id) => request.post(`/content/${id}/restore`),
  forceDelete: (id) => request.post(`/content/${id}/force-delete`),
  batchRestore: (ids) => request.post('/content/batch-restore', { ids }),
  batchForceDelete: (ids) => request.post('/content/batch-force-delete', { ids }),
  // 复制（M2.5）
  copy: (id, data) => request.post(`/content/${id}/copy`, data),
  // 导出（M2.6）
  exportFile: (data) => request.post('/content/export', data),
};

/** 文件上传 */
export const uploadApi = {
  image: (formData) => request.post('/upload/image', formData, { timeout: 120000 }),
  video: (formData) => request.post('/upload/video', formData, { timeout: 120000 }),
  file: (formData) => request.post('/upload/file', formData, { timeout: 120000 }),
};

/** 素材库 */
export const attachmentApi = {
  list: (params) => request.get('/attachment', { params }),
  folders: () => request.get('/attachment/folders'),
  update: (id, data) => request.put(`/attachment/${id}`, data),
  remove: (id) => request.delete(`/attachment/${id}`),
  batchDelete: (ids) => request.post('/attachment/batch-delete', { ids }),
  move: (ids, folder) => request.put('/attachment/move', { ids, folder }),
};

/** 素材分组 */
export const folderApi = {
  create: (data) => request.post('/attachment/folders', data),
  update: (id, data) => request.put(`/attachment/folders/${id}`, data),
  remove: (id) => request.delete(`/attachment/folders/${id}`),
};

/** 标签管理 */
export const tagApi = {
  list: (params) => request.get('/tag', { params }),
  options: () => request.get('/tag/options'),
  create: (data) => request.post('/tag', data),
  update: (id, data) => request.put(`/tag/${id}`, data),
  remove: (id) => request.delete(`/tag/${id}`),
};

/** 分类管理 */
export const categoryApi = {
  list: (params) => request.get('/category', { params }),
  // params 可选：传 { include_disabled: 1 } 时连同禁用分类一起返回（编辑内容用），
  // 不传则保持原行为——只返回启用分类（列表筛选用）
  options: (params) => request.get('/category/options', { params }),
  detail: (id) => request.get(`/category/${id}`),
  create: (data) => request.post('/category', data),
  update: (id, data) => request.put(`/category/${id}`, data),
  remove: (id) => request.delete(`/category/${id}`),
  setStatus: (id, status) => request.put(`/category/${id}/status`, { status }),
};

/** 管理员管理 */
export const adminApi = {
  list: (params) => request.get('/admin', { params }),
  create: (data) => request.post('/admin', data),
  update: (id, data) => request.put(`/admin/${id}`, data),
  remove: (id) => request.delete(`/admin/${id}`),
  setStatus: (id, status) => request.put(`/admin/${id}/status`, { status }),
};

/** 权限菜单 */
export const ruleApi = {
  tree: (params) => request.get('/permission/tree', { params }),
  create: (data) => request.post('/permission', data),
  update: (id, data) => request.put(`/permission/${id}`, data),
  remove: (id) => request.delete(`/permission/${id}`),
  setStatus: (id, status) => request.put(`/permission/${id}/status`, { status }),
};

/** 用户组（角色） */
export const groupApi = {
  list: (params) => request.get('/group', { params }),
  options: () => request.get('/group/options'),
  create: (data) => request.post('/group', data),
  update: (id, data) => request.put(`/group/${id}`, data),
  remove: (id) => request.delete(`/group/${id}`),
  setStatus: (id, status) => request.put(`/group/${id}/status`, { status }),
  rules: (id) => request.get(`/group/${id}/rules`),
  authorize: (id, rules) => request.put(`/group/${id}/rules`, { rules }),
};

/** 全民健身 - 统计管理 */
export const fitnessStatApi = {
  list: (params) => request.get('/fitness/stat', { params }),
};

/** 全民健身 - 门店管理 */
export const fitnessStoreApi = {
  list: (params) => request.get('/fitness/store', { params }),
  options: () => request.get('/fitness/store/options'),
  create: (data) => request.post('/fitness/store', data),
  update: (id, data) => request.put(`/fitness/store/${id}`, data),
  restore: (id) => request.put(`/fitness/store/${id}/restore`),
  remove: (id) => request.delete(`/fitness/store/${id}`),
};

/** 全民健身 - 门店课程类型 */
export const fitnessCourseApi = {
  options: (storeId, params) => request.get('/fitness/course-type/options', { params: { store_id: storeId, ...params } }),
  create: (data) => request.post('/fitness/course-type', data),
  update: (id, data) => request.put(`/fitness/course-type/${id}`, data),
  remove: (id) => request.delete(`/fitness/course-type/${id}`),
};

/** 全民健身 - 教练管理 */
export const fitnessCoachApi = {
  list: (params) => request.get('/fitness/coach', { params }),
  options: () => request.get('/fitness/coach/options'),
  students: (params) => request.get('/fitness/coach/students', { params }),
  detail: (id) => request.get(`/fitness/coach/${id}`),
  lessonDetail: (id) => request.get(`/fitness/coach/${id}/lesson-detail`),
  create: (data) => request.post('/fitness/coach', data),
  update: (id, data) => request.put(`/fitness/coach/${id}`, data),
  bindStudents: (id, memberIds) => request.put(`/fitness/coach/${id}/students`, { member_ids: memberIds }),
  performance: (id, data) => request.post(`/fitness/coach/${id}/performance`, data),
  boundStudents: (id) => request.get(`/fitness/coach/${id}/bound-students`),
  performanceList: (id, params) => request.get(`/fitness/coach/${id}/performance`, { params }),
  performanceReverse: (id) => request.post('/fitness/coach/performance-reverse', { id }),
  resign: (id) => request.post(`/fitness/coach/${id}/resign`),
  restore: (id) => request.post(`/fitness/coach/${id}/restore`),
};

/** 全民健身 - 会员管理 */
export const fitnessMemberApi = {
  list: (params) => request.get('/fitness/member', { params }),
  detail: (id) => request.get(`/fitness/member/${id}`),
  lessonDetail: (id) => request.get(`/fitness/member/${id}/lesson-detail`),
  create: (data) => request.post('/fitness/member', data),
  update: (id, data) => request.put(`/fitness/member/${id}`, data),
  remove: (id) => request.delete(`/fitness/member/${id}`),
  restore: (id) => request.post(`/fitness/member/${id}/restore`),
  consume: (id, data) => request.post(`/fitness/member/${id}/consume`, data),
  consumeList: (id, params) => request.get(`/fitness/member/${id}/consume`, { params }),
  consumeDelete: (id) => request.delete(`/fitness/member/consume/${id}`),
  cardList: (id, params) => request.get(`/fitness/member/${id}/card`, { params }),
  cardCreate: (id, data) => request.post(`/fitness/member/${id}/card`, data),
  cardReverse: (id) => request.post('/fitness/member/card/reverse', { id }),
};

/** 全民健身 - 预约课程 */
export const fitnessBookingApi = {
  times: (params) => request.get('/fitness/booking/times', { params }),
  create: (data) => request.post('/fitness/booking/create', data),
  listByMember: (memberId, params) => request.get('/fitness/booking/list-by-member', { params: { member_id: memberId, ...params } }),
  listByCoach: (coachId, params) => request.get('/fitness/booking/list-by-coach', { params: { coach_id: coachId, ...params } }),
  cancel: (id) => request.post('/fitness/booking/cancel', { id }),
};

/** 全民健身 - 企业管理 */
export const fitnessEnterpriseApi = {
  list: (params) => request.get('/fitness/enterprise', { params }),
  options: () => request.get('/fitness/enterprise/options'),
  detail: (id) => request.get(`/fitness/enterprise/${id}`),
  create: (data) => request.post('/fitness/enterprise', data),
  update: (id, data) => request.put(`/fitness/enterprise/${id}`, data),
  remove: (id) => request.delete(`/fitness/enterprise/${id}`),
  restore: (id) => request.post(`/fitness/enterprise/${id}/restore`),
  bindStudents: (id, memberIds) => request.put(`/fitness/enterprise/${id}/students`, { member_ids: memberIds }),
  boundStudents: (id) => request.get(`/fitness/enterprise/${id}/students`),
};

/** 操作日志 */
export const logApi = {
  list: (params) => request.get('/log', { params }),
  clear: () => request.delete('/log/clear'),
};
