<?php
use think\facade\Route;

// 健康检查：只返回存活状态，不暴露版本号与框架信息
Route::get('/', function () {
    return json([
        'code' => 0,
        'msg'  => 'ok',
        'data' => ['status' => 'ok'],
    ]);
});

Route::group('api', function () {
    // ---- 登录认证 ----
    Route::post('auth/login', '\app\controller\AuthController@login');
    // 两步验证第二步：凭登录时拿到的一次性票据 + 6 位码换正式令牌。
    // 必须免鉴权——此刻用户还没有令牌。
    Route::post('auth/totp/login', '\app\controller\AuthController@totpLogin');

    // ---- 需要登录令牌 ----
    Route::group(function () {
        Route::get('auth/profile', '\app\controller\AuthController@profile');
        Route::post('auth/logout', '\app\controller\AuthController@logout');
        Route::post('auth/password', '\app\controller\AuthController@password');
        // 修改个人资料（昵称 / 邮箱 / 头像）：同样是「对自己」的操作
        Route::put('auth/profile', '\app\controller\AuthController@updateProfile');

        // 两步验证（TOTP）管理：都是「对自己」的操作，登录后即可访问
        Route::get('auth/totp/status', '\app\controller\AuthController@totpStatus');
        Route::post('auth/totp/setup', '\app\controller\AuthController@totpSetup');
        Route::post('auth/totp/enable', '\app\controller\AuthController@totpEnable');
        Route::post('auth/totp/disable', '\app\controller\AuthController@totpDisable');

        // 数据看板
        Route::get('dashboard', '\app\controller\DashboardController@index');

        // 异步导出任务：创建 / 轮询进度 / 超时取消 / 流式下载
        // 这几个接口不在 config/auth_route.php 映射固定权限：统一走登录中间件，
        // 由 ExportTaskController 按导出 type 调用 checkPermission 做内部鉴权。
        Route::post('export/task', '\app\controller\ExportTaskController@create');
        Route::get('export/task/:id', '\app\controller\ExportTaskController@status');
        Route::post('export/task/:id/fail', '\app\controller\ExportTaskController@markFailed');
        Route::get('export/file/:id', '\app\controller\ExportTaskController@download');

        // 内容管理
        Route::get('content', '\app\controller\ContentController@index');
        Route::post('content', '\app\controller\ContentController@save');
        Route::post('content/batch-delete', '\app\controller\ContentController@batchDelete');
        // 具体路径必须排在 content/:id 之前，否则会被 :id 抢先匹配
        Route::get('content/trash', '\app\controller\ContentController@trashed');
        Route::get('content/trash/:id', '\app\controller\ContentController@trashedRead');
        Route::post('content/autosave', '\app\controller\ContentController@autosave');
        Route::post('content/batch-restore', '\app\controller\ContentController@batchRestore');
        Route::post('content/batch-force-delete', '\app\controller\ContentController@batchForceDelete');
        Route::post('content/export', '\app\controller\ContentController@export');

        Route::get('content/:id', '\app\controller\ContentController@read');
        Route::put('content/:id', '\app\controller\ContentController@update');
        Route::delete('content/:id', '\app\controller\ContentController@delete');
        Route::put('content/:id/status', '\app\controller\ContentController@setStatus');
        Route::put('content/:id/top', '\app\controller\ContentController@setTop');
        Route::post('content/:id/restore', '\app\controller\ContentController@restore');
        Route::post('content/:id/force-delete', '\app\controller\ContentController@forceDelete');
        Route::post('content/:id/copy', '\app\controller\ContentController@copy');

        // 文件上传（素材库）
        Route::post('upload/image', '\app\controller\UploadController@image');
        Route::post('upload/video', '\app\controller\UploadController@video');
        Route::post('upload/file', '\app\controller\UploadController@file');

        // 素材分组（具体路径排在 attachment/:id 之前）
        Route::get('attachment/folders', '\app\controller\AttachmentFolderController@index');
        Route::post('attachment/folders', '\app\controller\AttachmentFolderController@save');
        Route::put('attachment/folders/:id', '\app\controller\AttachmentFolderController@update');
        Route::delete('attachment/folders/:id', '\app\controller\AttachmentFolderController@delete');

        // 素材库
        Route::get('attachment', '\app\controller\AttachmentController@index');
        Route::put('attachment/move', '\app\controller\AttachmentController@move');
        Route::put('attachment/:id', '\app\controller\AttachmentController@update');
        Route::delete('attachment/:id', '\app\controller\AttachmentController@delete');
        Route::post('attachment/batch-delete', '\app\controller\AttachmentController@batchDelete');

        // 标签管理
        Route::get('tag/options', '\app\controller\TagController@options');
        Route::get('tag', '\app\controller\TagController@index');
        Route::post('tag', '\app\controller\TagController@save');
        Route::put('tag/:id', '\app\controller\TagController@update');
        Route::delete('tag/:id', '\app\controller\TagController@delete');

        // 分类管理
        Route::get('category/options', '\app\controller\CategoryController@options');
        Route::get('category', '\app\controller\CategoryController@index');
        Route::post('category', '\app\controller\CategoryController@save');
        Route::get('category/:id', '\app\controller\CategoryController@read');
        Route::put('category/:id', '\app\controller\CategoryController@update');
        Route::delete('category/:id', '\app\controller\CategoryController@delete');
        Route::put('category/:id/status', '\app\controller\CategoryController@setStatus');

        // 权限菜单管理
        Route::get('permission/tree', '\app\controller\AuthRuleController@index');
        Route::get('permission', '\app\controller\AuthRuleController@index');
        Route::post('permission', '\app\controller\AuthRuleController@save');
        Route::put('permission/:id', '\app\controller\AuthRuleController@update');
        Route::put('permission/:id/status', '\app\controller\AuthRuleController@setStatus');
        Route::delete('permission/:id', '\app\controller\AuthRuleController@delete');

        // 用户组管理
        Route::get('group/options', '\app\controller\AuthGroupController@options');
        Route::get('group', '\app\controller\AuthGroupController@index');
        Route::post('group', '\app\controller\AuthGroupController@save');
        Route::get('group/:id/rules', '\app\controller\AuthGroupController@rules');
        Route::put('group/:id', '\app\controller\AuthGroupController@update');
        Route::put('group/:id/rules', '\app\controller\AuthGroupController@authorize');
        Route::put('group/:id/status', '\app\controller\AuthGroupController@setStatus');
        Route::delete('group/:id', '\app\controller\AuthGroupController@delete');

        // 管理员管理
        Route::get('admin', '\app\controller\AdminController@index');
        Route::post('admin', '\app\controller\AdminController@save');
        Route::put('admin/:id', '\app\controller\AdminController@update');
        Route::delete('admin/:id', '\app\controller\AdminController@delete');
        Route::put('admin/:id/status', '\app\controller\AdminController@setStatus');

        // 操作日志
        Route::get('log', '\app\controller\LogController@index');
        Route::delete('log/clear', '\app\controller\LogController@clear');

        // 开放平台（应用管理）
        Route::get('open-app', '\app\controller\OpenAppController@index');
        Route::post('open-app', '\app\controller\OpenAppController@save');
        Route::get('open-app/:id', '\app\controller\OpenAppController@read');
        Route::put('open-app/:id', '\app\controller\OpenAppController@update');
        Route::put('open-app/:id/status', '\app\controller\OpenAppController@status');
        Route::post('open-app/:id/rotate', '\app\controller\OpenAppController@rotate');

        // 用户管理（C 端用户，与后台管理员 AdminController 是两套）
        Route::get('user-manage', '\app\controller\UserManageController@index');
        Route::post('user-manage', '\app\controller\UserManageController@save');
        Route::get('user-manage/:id', '\app\controller\UserManageController@read');
        Route::put('user-manage/:id', '\app\controller\UserManageController@update');
        Route::put('user-manage/:id/status', '\app\controller\UserManageController@status');
        Route::post('user-manage/:id/reset-password', '\app\controller\UserManageController@resetPassword');
        Route::post('user-manage/:id/points', '\app\controller\UserManageController@points');
        Route::post('user-manage/:id/exp', '\app\controller\UserManageController@exp');
        Route::post('user-manage/:id/restore', '\app\controller\UserManageController@restore');

        // 桌面宠物（后台发码与管理）
        // 具体路径（license/status）排在 pet-manage/:id 之后也不会冲突：
        // 它是多段路径，不会命中单段 :id。
        Route::get('pet-manage', '\app\controller\PetManageController@index');
        Route::post('pet-manage', '\app\controller\PetManageController@save');
        Route::get('pet-manage/:id', '\app\controller\PetManageController@read');
        Route::put('pet-manage/:id/status', '\app\controller\PetManageController@status');
        Route::put('pet-manage/:id/license/status', '\app\controller\PetManageController@licenseStatus');

        // 成长规则（经验 / 冷却 / 衰减 / 升级；存在 zsk_setting，group=pet）
        Route::get('pet-config', '\app\controller\PetConfigController@rules');
        Route::post('pet-config', '\app\controller\PetConfigController@saveRules');

        // 桌宠模板库（上传 exe / 启停 / 编辑 / 删除；具体路径排在 :id 之前）
        Route::get('pet-template', '\app\controller\PetTemplateController@index');
        Route::get('pet-template/enabled', '\app\controller\PetTemplateController@enabled');
        Route::get('pet-template/content-options', '\app\controller\PetTemplateController@contentOptions');
        Route::post('pet-template', '\app\controller\PetTemplateController@save');
        Route::put('pet-template/:id/status', '\app\controller\PetTemplateController@status');
        Route::put('pet-template/:id', '\app\controller\PetTemplateController@update');
        Route::delete('pet-template/:id', '\app\controller\PetTemplateController@delete');

        // 桌宠词库（说句话 / 自动说话的内容源；具体路径排在 :id 之前）
        Route::get('pet-word', '\app\controller\PetWordController@index');
        Route::get('pet-word/types', '\app\controller\PetWordController@types');
        Route::post('pet-word', '\app\controller\PetWordController@save');
        Route::put('pet-word/:id/status', '\app\controller\PetWordController@status');
        Route::put('pet-word/:id', '\app\controller\PetWordController@update');
        Route::delete('pet-word/:id', '\app\controller\PetWordController@delete');

        // 桌宠领取链接（闲鱼发卡：批量生成一次性链接，导入闲鱼自动发货的卡密库）
        Route::get('pet-claim', '\app\controller\PetClaimManageController@index');
        Route::get('pet-claim/templates', '\app\controller\PetClaimManageController@templates');
        Route::post('pet-claim', '\app\controller\PetClaimManageController@create');
        Route::post('pet-claim/void', '\app\controller\PetClaimManageController@void');
        Route::post('pet-claim/order-no', '\app\controller\PetClaimManageController@updateOrderNo');

        // 等级规则
        Route::get('level', '\app\controller\LevelController@index');
        Route::post('level', '\app\controller\LevelController@save');
        Route::post('level/recalculate', '\app\controller\LevelController@recalculate');
        Route::put('level/:id', '\app\controller\LevelController@update');

        // 积分规则与统计（/points/rule 要注册在 /points/:id 之前，这里没有 :id 路由，顺序无碍）
        Route::get('points/rule', '\app\controller\PointConfigController@rules');
        Route::post('points/rule', '\app\controller\PointConfigController@saveRules');
        Route::get('points/stat', '\app\controller\PointConfigController@stat');

        // 评论审核与配置（config 必须注册在 :id 之前，否则会被当成 id 匹配）
        Route::get('comment-audit/config', '\app\controller\CommentAuditController@config');
        Route::put('comment-audit/config', '\app\controller\CommentAuditController@saveConfig');
        Route::get('comment-audit', '\app\controller\CommentAuditController@index');
        Route::put('comment-audit/:id/audit', '\app\controller\CommentAuditController@audit');
        Route::put('comment-audit/:id', '\app\controller\CommentAuditController@update');
        Route::delete('comment-audit/:id', '\app\controller\CommentAuditController@delete');

        // 敏感词库
        Route::get('sensitive-word', '\app\controller\CommentAuditController@sensitiveWords');
        Route::post('sensitive-word', '\app\controller\CommentAuditController@saveSensitiveWord');
        Route::put('sensitive-word/:id', '\app\controller\CommentAuditController@updateSensitiveWord');
        Route::delete('sensitive-word/:id', '\app\controller\CommentAuditController@deleteSensitiveWord');

        // 举报处理
        Route::get('report', '\app\controller\ReportManageController@index');
        Route::put('report/:id/handle', '\app\controller\ReportManageController@handle');

        // ---- 全民健身（具体路径必须排在 :id 之前）----
        // 统计管理
        Route::get('fitness/stat', '\app\controller\FitnessStatController@index');

        // 门店管理
        Route::get('fitness/store/options', '\app\controller\FitnessStoreController@options');
        Route::get('fitness/store', '\app\controller\FitnessStoreController@index');
        Route::post('fitness/store', '\app\controller\FitnessStoreController@save');
        Route::put('fitness/store/:id/restore', '\app\controller\FitnessStoreController@restore');
        Route::put('fitness/store/:id', '\app\controller\FitnessStoreController@update');
        Route::delete('fitness/store/:id', '\app\controller\FitnessStoreController@delete');

        // 门店课程类型（在门店管理弹窗内维护）
        Route::get('fitness/course-type/options', '\app\controller\FitnessCourseController@options');
        Route::post('fitness/course-type', '\app\controller\FitnessCourseController@save');
        Route::put('fitness/course-type/:id', '\app\controller\FitnessCourseController@update');
        Route::delete('fitness/course-type/:id', '\app\controller\FitnessCourseController@delete');

        // 教练管理
        Route::get('fitness/coach/options', '\app\controller\FitnessCoachController@options');
        Route::get('fitness/coach/students', '\app\controller\FitnessCoachController@studentOptions');
        Route::post('fitness/coach/performance-reverse', '\app\controller\FitnessCoachController@performanceReverse');
        Route::get('fitness/coach', '\app\controller\FitnessCoachController@index');
        Route::post('fitness/coach', '\app\controller\FitnessCoachController@save');
        Route::get('fitness/coach/:id/lesson-detail', '\app\controller\FitnessCoachController@lessonDetail');
        Route::get('fitness/coach/:id', '\app\controller\FitnessCoachController@read');
        Route::put('fitness/coach/:id', '\app\controller\FitnessCoachController@update');
        Route::put('fitness/coach/:id/students', '\app\controller\FitnessCoachController@bindStudents');
        Route::post('fitness/coach/:id/performance', '\app\controller\FitnessCoachController@performance');
        Route::get('fitness/coach/:id/performance', '\app\controller\FitnessCoachController@performanceList');
        Route::get('fitness/coach/:id/bound-students', '\app\controller\FitnessCoachController@boundStudents');
        Route::post('fitness/coach/:id/resign', '\app\controller\FitnessCoachController@resign');
        Route::post('fitness/coach/:id/restore', '\app\controller\FitnessCoachController@restore');

        // 会员管理
        Route::get('fitness/member', '\app\controller\FitnessMemberController@index');
        Route::post('fitness/member', '\app\controller\FitnessMemberController@save');
        Route::get('fitness/member/:id', '\app\controller\FitnessMemberController@read');
        Route::get('fitness/member/:id/lesson-detail', '\app\controller\FitnessMemberController@lessonDetail');
        Route::put('fitness/member/:id', '\app\controller\FitnessMemberController@update');
        Route::delete('fitness/member/:id', '\app\controller\FitnessMemberController@delete');
        Route::post('fitness/member/:id/restore', '\app\controller\FitnessMemberController@restore');
        Route::post('fitness/member/:id/consume', '\app\controller\FitnessMemberController@consume');
        Route::get('fitness/member/:id/consume', '\app\controller\FitnessMemberController@consumeList');
        Route::delete('fitness/member/consume/:id', '\app\controller\FitnessMemberController@consumeDelete');
        Route::get('fitness/member/:id/card', '\app\controller\FitnessMemberController@cardList');
        Route::post('fitness/member/:id/card', '\app\controller\FitnessMemberController@cardCreate');
        Route::post('fitness/member/card/reverse', '\app\controller\FitnessMemberController@cardReverse');

        // 预约课程（会员按绑定教练约课 / 教练查看与取消）
        Route::get('fitness/booking/times', '\app\controller\FitnessBookingController@times');
        Route::get('fitness/booking/list-by-member', '\app\controller\FitnessBookingController@listByMember');
        Route::get('fitness/booking/list-by-coach', '\app\controller\FitnessBookingController@listByCoach');
        Route::post('fitness/booking/create', '\app\controller\FitnessBookingController@create');
        Route::post('fitness/booking/cancel', '\app\controller\FitnessBookingController@cancel');

        // 企业管理
        Route::get('fitness/enterprise/options', '\app\controller\FitnessEnterpriseController@options');
        Route::get('fitness/enterprise', '\app\controller\FitnessEnterpriseController@index');
        Route::post('fitness/enterprise', '\app\controller\FitnessEnterpriseController@save');
        Route::get('fitness/enterprise/:id', '\app\controller\FitnessEnterpriseController@read');
        Route::put('fitness/enterprise/:id', '\app\controller\FitnessEnterpriseController@update');
        Route::delete('fitness/enterprise/:id', '\app\controller\FitnessEnterpriseController@delete');
        Route::post('fitness/enterprise/:id/restore', '\app\controller\FitnessEnterpriseController@restore');
        Route::put('fitness/enterprise/:id/students', '\app\controller\FitnessEnterpriseController@bindStudents');
        Route::get('fitness/enterprise/:id/students', '\app\controller\FitnessEnterpriseController@boundStudents');
    })->middleware(\app\middleware\Auth::class);
});

// ---- SEO ----
Route::get('sitemap.xml', '\app\controller\SeoController@sitemap');

// ---- C 端前台：/api/front/*（与 /api/open/* 分工见 ADR-011）----
// 免鉴权的读接口（首页 / 列表 / 详情 / 搜索）与注册登录在 M3.2 – M3.3 填充；
// 这里只先挂上需要用户登录的分组，用于验证三套鉴权互不串用。
Route::group('api/front', function () {
    // 免鉴权只读：前台首页 / 列表 / 详情 / 搜索 / 浏览上报
    Route::get('home', '\app\controller\FrontController@home');
    Route::get('categories', '\app\controller\FrontController@categories');
    Route::get('contents', '\app\controller\FrontController@contents');
    Route::get('content/:id', '\app\controller\FrontController@content');
    Route::get('search', '\app\controller\FrontController@search');
    Route::post('stat/view', '\app\controller\FrontController@statView');
    // 评论列表免鉴权：未登录也要能看
    Route::get('comments', '\app\controller\CommentController@index');
    // 等级规则免鉴权：成长体系要能展示给未登录用户
    Route::get('levels', '\app\controller\PointController@levels');

    // 认证：免鉴权（注册 / 登录 / 刷新 / 验证码）
    Route::post('auth/captcha', '\app\controller\UserAuthController@captcha');
    Route::post('auth/register', '\app\controller\UserAuthController@register');
    Route::post('auth/login', '\app\controller\UserAuthController@login');
    Route::post('auth/refresh', '\app\controller\UserAuthController@refresh');

    // 桌面宠物：用激活码换令牌
    // 此刻调用方还没有令牌，必须免鉴权（与登录同一层）
    Route::post('pet/activate', '\app\controller\PetController@activate');

    // 闲鱼领取链接：买家拿到链接时还没有账号，靠 token 做凭据，必须免鉴权
    // 具体路径排在 :token 之前，避免被单段路由抢先
    Route::get('pet-claim/:token', '\app\controller\PetClaimController@info');
    Route::post('pet-claim/:token/claim', '\app\controller\PetClaimController@claim');
    Route::post('pet-claim/:token/view', '\app\controller\PetClaimController@view');

    // 桌宠安装包模板：前台所有人可看可下载（安装包本身不含激活码）
    Route::get('pet-templates', '\app\controller\PetTemplateFrontController@index');
    // GET|HEAD：下载器和浏览器会用 HEAD 先取文件大小/是否支持断点，再发 Range 请求
    Route::rule('pet-template/:id/download', '\app\controller\PetTemplateFrontController@download', 'GET|HEAD');

    // 需要用户登录的接口
    Route::group(function () {
        // 令牌探活：前端启动时可用它判断本地 token 是否还有效
        Route::get('ping', '\app\controller\UserController@ping');
        Route::post('auth/logout', '\app\controller\UserAuthController@logout');

        // 个人中心
        Route::get('user/profile', '\app\controller\UserController@profile');
        Route::put('user/profile', '\app\controller\UserController@update');
        Route::post('user/avatar', '\app\controller\UserController@avatar');
        Route::post('user/password', '\app\controller\UserController@password');
        Route::post('user/deactivate', '\app\controller\UserController@deactivate');

        // 收藏
        Route::get('favorites', '\app\controller\FavoriteController@index');
        Route::get('favorite/check', '\app\controller\FavoriteController@check');
        Route::post('favorite', '\app\controller\FavoriteController@add');
        Route::delete('favorite/:id', '\app\controller\FavoriteController@remove');

        // 评论 / 点赞 / 举报
        Route::post('comment', '\app\controller\CommentController@save');
        Route::post('comment/:id/like', '\app\controller\CommentController@like');
        Route::delete('comment/:id/like', '\app\controller\CommentController@unlike');
        Route::post('report', '\app\controller\CommentController@report');

        // 签到 / 积分 / 经验
        Route::post('signin', '\app\controller\PointController@signin');
        Route::get('signin/status', '\app\controller\PointController@signinStatus');
        Route::get('points', '\app\controller\PointController@points');
        Route::get('exp', '\app\controller\PointController@exp');

        // 桌面宠物（只能操作自己名下的，user_id 取自令牌）
        Route::get('pets', '\app\controller\PetController@pets');
        Route::get('pet/:id/state', '\app\controller\PetController@state');
        Route::get('pet/:id/phrases', '\app\controller\PetController@phrases');
        Route::post('pet/:id/interact', '\app\controller\PetController@interact');
        Route::get('pet/:id/logs', '\app\controller\PetController@logs');
        Route::post('pet/:id/rename', '\app\controller\PetController@renamePet');
        Route::post('pet/:id/rebind', '\app\controller\PetController@rebind');
        Route::get('pet/:id/devices', '\app\controller\PetController@devices');
        Route::post('pet/:id/devices/revoke', '\app\controller\PetController@revokeDevice');
    })->middleware(\app\middleware\UserAuth::class);
});

// ---- 开放 API：/api/open/*（AppKey + 签名，第三方调用）----
// 签名协议见 app\middleware\OpenAuth 的类注释
Route::group('api/open', function () {
    // 签名连通性自检：第三方接入时先调它确认密钥与算法正确
    Route::get('ping', '\app\controller\OpenController@ping');
    Route::get('categories', '\app\controller\OpenController@categories');
    Route::get('tags', '\app\controller\OpenController@tags');
    Route::get('contents', '\app\controller\OpenController@contents');
    Route::get('content/:id', '\app\controller\OpenController@content');
})->middleware(\app\middleware\OpenAuth::class);

// ---- 闲管家「虚拟货源」协议：闲管家 → 本站 ----
// 鉴权靠 Query 里的 mch_id / timestamp / sign，见 app\service\XianyuOpenService。
// 闲管家后台「货源授权信息 → 接口网关」填 https://你的域名/api/xianyu
Route::group('api/xianyu', function () {
    // 平台信息 / 商户信息是「保存货源授权信息」时的连通性校验，管家用 POST，
    // 这里同时放行 GET，方便直接用浏览器打开自查路由是否生效（GET 无签名会返回 401 JSON）。
    Route::rule('goofish/open/info', '\app\controller\XianyuOpenController@platformInfo')->method('GET|POST');
    Route::rule('goofish/user/info', '\app\controller\XianyuOpenController@merchantInfo')->method('GET|POST');
    Route::post('goofish/goods/list', '\app\controller\XianyuOpenController@goodsList');
    Route::post('goofish/goods/detail', '\app\controller\XianyuOpenController@goodsDetail');
    Route::post('goofish/order/purchase/create', '\app\controller\XianyuOpenController@createOrder');
    Route::post('goofish/order/detail', '\app\controller\XianyuOpenController@orderDetail');
});
