import request from './request';

/**
 * 前台内容接口（免鉴权只读，M3.2 实现）
 * 与 /api/open/* 的区别见 ADR-011：前者给自家 SPA 用，后者给第三方签名调用。
 */
export const frontApi = {
  home: () => request.get('/front/home'),
  contents: (params) => request.get('/front/contents', { params }),
  content: (id) => request.get(`/front/content/${id}`),
  search: (params) => request.get('/front/search', { params }),
  // 导航栏的分类列表：BasicLayout 全局取一次。
  // 这里曾是漏网之鱼——调用方写在 useEffect 里，构建能过、curl 也全 200，
  // 只有真开浏览器才能看到 TypeError: frontApi.categories is not a function，
  // 然后整棵 React 树崩溃白屏。
  categories: () => request.get('/front/categories'),
  statView: (data) => request.post('/front/stat/view', data),
};

/** 收藏（M3.4） */
export const favoriteApi = {
  list: (params) => request.get('/front/favorites', { params }),
  check: (contentId) => request.get('/front/favorite/check', { params: { content_id: contentId } }),
  add: (contentId) => request.post('/front/favorite', { content_id: contentId }),
  remove: (contentId) => request.delete(`/front/favorite/${contentId}`),
};

/** 评论 / 点赞 / 举报（M3.5） */
export const commentApi = {
  list: (contentId, params = {}) =>
    request.get('/front/comments', { params: { content_id: contentId, ...params } }),
  create: (data) => request.post('/front/comment', data),
  like: (id) => request.post(`/front/comment/${id}/like`),
  unlike: (id) => request.delete(`/front/comment/${id}/like`),
  report: (data) => request.post('/front/report', data),
};

/**
 * 桌面宠物（M3.8）
 *
 * 成长数值全部由服务端计算，前端只发动作；
 * 激活码属于账号资产，只有登录后才能取到自己的那一份。
 */
export const petApi = {
  list: () => request.get('/front/pets'),
  state: (id) => request.get(`/front/pet/${id}/state`),
  interact: (id, action) => request.post(`/front/pet/${id}/interact`, { action }),
  logs: (id, params) => request.get(`/front/pet/${id}/logs`, { params }),
  rename: (id, name) => request.post(`/front/pet/${id}/rename`, { name }),
  // 换电脑时取当前激活码（不会重发新的，只是展示）
  license: (id) => request.post(`/front/pet/${id}/rebind`),
  devices: (id) => request.get(`/front/pet/${id}/devices`),
  revokeDevice: (id, deviceRowId) =>
    request.post(`/front/pet/${id}/devices/revoke`, { device_row_id: deviceRowId }),
};

/**
 * 桌宠集合（免鉴权只读）
 * 前台只展示上架桌宠，不再提供安装包下载，所以这里只有列表接口。
 */
export const petTemplateApi = {
  list: () => request.get('/front/pet-templates'),
};

/**
 * 闲鱼领取链接（免登录）
 *
 * 买家从闲鱼拿到 /claim/<token>，打开即建账号、建宠物、发激活码。
 * token 本身就是查看凭证；已领取后，任何拿到这条链接的人都可以查看领取信息。
 */
export const petClaimApi = {
  // 领取状态必须实时：加随机参数避免浏览器缓存旧的「待领取」状态
  info: (token) => request.get(`/front/pet-claim/${token}`, { params: { _: Date.now() } }),
  claim: (token) => request.post(`/front/pet-claim/${token}/claim`),
  view: (token) => request.post(`/front/pet-claim/${token}/view`),
};

/** 签到 / 积分 / 等级（M3.6） */
export const pointApi = {
  signin: () => request.post('/front/signin'),
  signinStatus: () => request.get('/front/signin/status'),
  points: (params) => request.get('/front/points', { params }),
  exp: (params) => request.get('/front/exp', { params }),
  levels: () => request.get('/front/levels'),
};

/**
 * C 端用户接口（M3.3）
 * ping 用于令牌探活，captcha/login/register 免鉴权，其余需登录。
 */
export const userApi = {
  ping: () => request.get('/front/ping'),
  captcha: () => request.post('/front/auth/captcha'),
  register: (data) => request.post('/front/auth/register', data),
  login: (data) => request.post('/front/auth/login', data),
  logout: (data) => request.post('/front/auth/logout', data),
  profile: () => request.get('/front/user/profile'),
  updateProfile: (data) => request.put('/front/user/profile', data),
  uploadAvatar: (file) => {
    const formData = new FormData();
    formData.append('file', file);
    return request.post('/front/user/avatar', formData);
  },
  password: (data) => request.post('/front/user/password', data),
  deactivate: () => request.post('/front/user/deactivate'),
};
