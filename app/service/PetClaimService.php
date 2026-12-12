<?php
declare (strict_types = 1);

namespace app\service;

use app\model\User;
use think\facade\Cache;
use think\facade\Db;

/**
 * 桌宠领取链接（闲鱼发卡）
 *
 * 为什么是「预生成」而不是「拉订单」：
 *   闲鱼个人卖家没有订单 API（开放平台只对受邀请的服务商/订购 ERP 的店铺开放），
 *   所以不能等下单再去建链接。改成先把链接当卡密批量生成，
 *   导入闲鱼的「自动发货 → 卡密」或阿奇索等工具的卡种库存，
 *   买家付款后由平台自动发一条专属链接——效果等价，且不依赖任何接口。
 *
 * 安全模型：
 *   · token 为 128 位随机十六进制，不可枚举；
 *   · 一个链接只能领取一次（状态 0→1 的条件更新保证并发下只有一个人成功）；
 *   · 有有效期，过期即不可领取；
 *   · 领取成功后，token 本身就是复看凭证（不再校验 view_key）：
 *     任何持有链接的人都能看到账号与激活码，但登录密码只在首次领取的响应里返回一次，
 *     不落库、不复看。
 *
 * 领取时才建账号、建宠物、发码：链接本身不消耗任何东西，作废无成本。
 */
class PetClaimService
{
    public const STATUS_PENDING = 0;
    public const STATUS_CLAIMED = 1;
    public const STATUS_VOID    = 2;

    /** 默认有效期（小时）：7 天 */
    public const DEFAULT_HOURS = 168;

    /** 单批最多生成多少条 */
    public const MAX_BATCH = 200;

    /** 同一 IP 10 分钟内最多尝试多少次领取（防脚本扫 token） */
    private const TRY_LIMIT = 60;

    /**
     * 批量生成领取链接
     *
     * @param array $opts template_id / count / pet_name / max_devices / expire_hours / order_no / remark
     */
    public static function createBatch(int $adminId, array $opts): array
    {
        $templateId = (int) ($opts['template_id'] ?? 0);
        if ($templateId <= 0) {
            return ['ok' => false, 'msg' => '请选择模板库中启用的模板'];
        }

        $template = Db::name('pet_template')
            ->where('id', $templateId)
            ->where('status', 1)
            ->whereNull('delete_time')
            ->find();
        if (!$template) {
            return ['ok' => false, 'msg' => '所选模板不存在或已停用'];
        }
        $template = is_array($template) ? $template : $template->toArray();

        $templateKey = trim((string) ($template['template_key'] ?? ''));
        if ($templateKey === '') {
            $templateKey = trim((string) $template['pet_type']) . '@' . trim((string) ($template['version'] ?? ''));
        }
        if ($templateKey === '@' || $templateKey === '') {
            return ['ok' => false, 'msg' => '模板缺少模板标识，请联系技术修正'];
        }

        $count = (int) ($opts['count'] ?? 1);
        if ($count < 1 || $count > self::MAX_BATCH) {
            return ['ok' => false, 'msg' => '每批数量需在 1 ~ ' . self::MAX_BATCH . ' 之间'];
        }

        $petName = trim((string) ($opts['pet_name'] ?? ''));
        if ($petName === '') {
            $petName = '圣诞树';
        }
        $petName = mb_substr($petName, 0, 20);

        $maxDevices = (int) ($opts['max_devices'] ?? 1);
        $maxDevices = min(max(1, $maxDevices), 20);

        // 0 = 长期有效：卡密池可能挂几个月才卖出，固定截止时间会让买家收到死链
        $hours = (int) ($opts['expire_hours'] ?? self::DEFAULT_HOURS);
        if ($hours < 0 || $hours > 8760) {
            return ['ok' => false, 'msg' => '有效期需在 0 ~ 8760 小时之间（0 表示长期有效）'];
        }

        $orderNo = mb_substr(trim((string) ($opts['order_no'] ?? '')), 0, 64);
        $remark  = mb_substr(trim((string) ($opts['remark'] ?? '')), 0, 100);

        $now        = date('Y-m-d H:i:s');
        $expireTime = $hours > 0 ? date('Y-m-d H:i:s', time() + $hours * 3600) : null;
        $batchNo    = date('YmdHis') . '-' . strtoupper(bin2hex(random_bytes(2)));

        $rows = [];
        for ($i = 0; $i < $count; $i++) {
            $rows[] = [
                'token'        => bin2hex(random_bytes(16)),
                'batch_no'     => $batchNo,
                'template_id'  => $templateId,
                'template_key' => $templateKey,
                'pet_name'     => $petName,
                'max_devices'  => $maxDevices,
                'order_no'     => $orderNo,
                'remark'       => $remark,
                'status'       => self::STATUS_PENDING,
                'expire_time'  => $expireTime,
                'admin_id'     => $adminId,
                'create_time'  => $now,
                'update_time'  => $now,
            ];
        }

        Db::name('pet_claim')->insertAll($rows);

        return [
            'ok'           => true,
            'batch_no'     => $batchNo,
            'count'        => $count,
            'expire_time'  => $expireTime ?: '',
            'template_key' => $templateKey,
        ];
    }

    /**
     * 领取页打开时的状态（不含任何敏感信息）
     */
    public static function info(string $token): array
    {
        $row = self::findByToken($token);
        if ($row === null) {
            return ['ok' => false, 'code' => 404, 'msg' => '链接无效或已被删除，请联系卖家重新获取'];
        }

        $status    = self::publicStatus($row);
        $downloads = self::templateDownloads((int) $row['template_id']);

        return [
            'ok'    => true,
            'claim' => [
                'status'        => $status,
                'pet_name'      => (string) $row['pet_name'],
                'template_name' => self::templateName((int) $row['template_id'], (string) $row['template_key']),
                'max_devices'   => (int) $row['max_devices'],
                'expire_time'   => (string) ($row['expire_time'] ?? ''),
                'claim_time'    => (string) ($row['claim_time'] ?? ''),
                'download_url'  => self::firstDownloadUrl($downloads),
                'downloads'     => $downloads,
            ],
        ];
    }

    /**
     * 领取：建账号 + 建宠物 + 发激活码
     *
     * 并发安全：先用「status=0 且未过期」的条件更新抢占这一行，
     * 抢到的人才有资格建号；没抢到说明已被别人领走。
     * 建号失败时把状态放回 0，避免链接白白废掉。
     *
     * @param string $baseUrl 站点根地址，用于拼登录地址
     */
    public static function claim(string $token, string $baseUrl, string $ip, string $ua): array
    {
        if (!self::allowTry($ip)) {
            return ['ok' => false, 'code' => 429, 'msg' => '操作过于频繁，请稍后再试'];
        }

        $row = self::findByToken($token);
        if ($row === null) {
            return ['ok' => false, 'code' => 404, 'msg' => '链接无效或已被删除，请联系卖家重新获取'];
        }

        $status = self::publicStatus($row);
        if ($status === 'claimed') {
            return ['ok' => false, 'code' => 409, 'msg' => '该链接已被领取，如未保存账密请联系卖家'];
        }
        if ($status === 'void') {
            return ['ok' => false, 'code' => 410, 'msg' => '该链接已作废，请联系卖家重新获取'];
        }
        if ($status === 'expired') {
            return ['ok' => false, 'code' => 410, 'msg' => '该链接已过期，请联系卖家重新获取'];
        }

        $now     = date('Y-m-d H:i:s');
        $viewKey = bin2hex(random_bytes(16));

        $affected = Db::name('pet_claim')
            ->where('id', (int) $row['id'])
            ->where('status', self::STATUS_PENDING)
            // 长期有效的链接 expire_time 为 NULL，同样允许领取
            ->where(function ($query) use ($now) {
                $query->whereNull('expire_time')->whereOr('expire_time', '>', $now);
            })
            ->update([
                'status'     => self::STATUS_CLAIMED,
                'view_key'   => $viewKey,
                'claim_ip'   => mb_substr($ip, 0, 45),
                'claim_ua'   => mb_substr($ua, 0, 255),
                'claim_time' => $now,
                'update_time' => $now,
            ]);

        if ($affected < 1) {
            // 极端并发：刚好被别人抢先
            return ['ok' => false, 'code' => 409, 'msg' => '该链接已被领取，如未保存账密请联系卖家'];
        }

        try {
            $created = self::buildAccountAndPet($row);
        } catch (\Throwable $e) {
            // 建号失败就把链接还回去，卖家可以重发或让买家再点一次
            Db::name('pet_claim')->where('id', (int) $row['id'])->update([
                'status'      => self::STATUS_PENDING,
                'view_key'    => '',
                'claim_ip'    => '',
                'claim_ua'    => '',
                'claim_time'  => null,
                'update_time' => date('Y-m-d H:i:s'),
            ]);

            return ['ok' => false, 'code' => 500, 'msg' => '领取失败，请稍后重试或联系卖家'];
        }

        Db::name('pet_claim')->where('id', (int) $row['id'])->update([
            'user_id'      => $created['user_id'],
            'pet_id'       => $created['pet_id'],
            'license_id'   => $created['license_id'],
            'license_code' => $created['code'],
            'update_time'  => date('Y-m-d H:i:s'),
        ]);

        return [
            'ok'   => true,
            'data' => self::resultPayload($created, $row, $baseUrl, $viewKey, true),
        ];
    }

    /**
     * 已领取信息复看：token 本身就是查看凭证
     *
     * 用户明确要求：只要拿到领取链接，任何人都可以查看领取结果；
     * 不再用 view_key / localStorage 限制浏览器。
     */
    public static function view(string $token, string $baseUrl): array
    {
        $row = self::findByToken($token);
        if ($row === null) {
            return ['ok' => false, 'code' => 404, 'msg' => '链接无效或已被删除'];
        }
        if ((int) $row['status'] !== self::STATUS_CLAIMED) {
            return ['ok' => false, 'code' => 409, 'msg' => '该链接尚未领取或已作废'];
        }

        // 兼容修复：历史记录可能状态已是已领取，但账号/激活码没有写成功。
        // 这类记录只补建缺失的账号、桌宠和激活码，不修改已有账号，也不重置密码。
        if (empty($row['user_id']) && empty($row['license_id']) && empty($row['license_code'])) {
            try {
                $created = self::buildAccountAndPet($row);
                Db::name('pet_claim')->where('id', (int) $row['id'])->update([
                    'user_id'        => $created['user_id'],
                    'pet_id'         => $created['pet_id'],
                    'license_id'     => $created['license_id'],
                    'license_code'   => $created['code'],
                    'update_time'    => date('Y-m-d H:i:s'),
                ]);
                $row = self::findByToken($token);
            } catch (\Throwable $e) {
                return ['ok' => false, 'code' => 500, 'msg' => '领取信息修复失败，请联系卖家重试'];
            }
        }

        $created = [
            'user_id'    => (int) $row['user_id'],
            'username'   => (string) Db::name('user')->where('id', (int) $row['user_id'])->value('username'),
            // 复看不再返回密码明文：登录密码只在首次领取成功时展示
            'password'   => '',
            'pet_id'     => (int) $row['pet_id'],
            'license_id' => (int) $row['license_id'],
            'code'       => (string) $row['license_code'],
        ];

        return [
            'ok'   => true,
            'data' => self::resultPayload($created, $row, $baseUrl, '', false),
        ];
    }

    /**
     * 安装包下载放行：只有该链接的模板对得上、且已被领取，才允许下载
     *
     * 前台默认不公开下载安装包（pet.template_public_download=0），
     * 但买家领取后必须能拿到安装包，否则还得回闲鱼找卖家要。
     */
    public static function allowsDownload(string $token, int $templateId): bool
    {
        if ($token === '' || $templateId <= 0) {
            return false;
        }

        $row = self::findByToken($token);
        if ($row === null) {
            return false;
        }

        return (int) $row['status'] === self::STATUS_CLAIMED
            && (int) $row['template_id'] === $templateId;
    }

    /**
     * 列表与导出共用的筛选条件
     *
     * 两个入口各写一遍迟早会不一致（比如列表加了筛选、导出忘了加），
     * 所以条件集中在这里，改动只需要动一处。
     */
    private static function listQuery(array $params)
    {
        $query = Db::name('pet_claim')->alias('c')
            ->field('c.*, t.name AS template_name, u.username')
            ->leftJoin('pet_template t', 'c.template_id = t.id')
            ->leftJoin('user u', 'c.user_id = u.id');

        $keyword = trim((string) ($params['keyword'] ?? ''));
        if ($keyword !== '') {
            $query->where('c.order_no|c.license_code|c.token|c.remark|u.username', 'like', '%' . $keyword . '%');
        }

        $status = $params['status'] ?? '';
        if ($status !== '' && $status !== null) {
            $query->where('c.status', (int) $status);
        }

        $batchNo = trim((string) ($params['batch_no'] ?? ''));
        if ($batchNo !== '') {
            $query->where('c.batch_no', $batchNo);
        }

        $templateId = (int) ($params['template_id'] ?? 0);
        if ($templateId > 0) {
            $query->where('c.template_id', $templateId);
        }

        return $query;
    }

    /**
     * 后台列表
     */
    public static function adminList(array $params, string $baseUrl, int $page, int $limit): array
    {
        $query = self::listQuery($params);

        $total = (int) (clone $query)->count();
        $rows  = $query->order('c.id', 'desc')->page($page, $limit)->select()->toArray();

        $now  = time();
        $list = [];
        foreach ($rows as $row) {
            $row['status_text'] = self::statusText($row, $now);
            $row['link']        = self::link($baseUrl, (string) $row['token']);
            $row['template_name'] = (string) ($row['template_name'] ?? '') ?: (string) $row['template_key'];
            // view_key 已不再校验；password_plain 只写不读，且明文密码不该下发到浏览器
            unset($row['view_key'], $row['password_plain']);
            $list[] = $row;
        }

        $now     = date('Y-m-d H:i:s');
        $pending = (int) Db::name('pet_claim')
            ->where('status', self::STATUS_PENDING)
            ->where(function ($q) use ($now) {
                $q->whereNull('expire_time')->whereOr('expire_time', '>', $now);
            })
            ->count();
        $claimed = (int) Db::name('pet_claim')->where('status', self::STATUS_CLAIMED)->count();

        return [
            'list'     => $list,
            'total'    => $total,
            'page'     => $page,
            'pageSize' => $limit,
            'stats'    => ['pending' => $pending, 'claimed' => $claimed],
        ];
    }

    /**
     * 对账 Excel 导出用的查询（列表同款筛选 + 可选 id 集合）
     *
     * 分片导出任务（export/task）直接复用，筛选条件只维护 listQuery 一处。
     */
    public static function exportQuery(array $params, array $ids = [])
    {
        $query = self::listQuery($params);
        if ($ids) {
            $query->whereIn('c.id', array_map('intval', $ids));
        }
        return $query;
    }

    /**
     * 待领取链接查询（纯文本导出用：只取 token，按生成顺序）
     *
     * 传了 ids 就按选中行导出，否则只导「待领取且未过期」的，喂给闲鱼卡密库。
     */
    public static function linksQuery(array $params, array $ids = [])
    {
        $query = Db::name('pet_claim')->field('token, order_no, status, expire_time');

        if ($ids) {
            $query->whereIn('id', array_map('intval', $ids));
            return $query;
        }

        $batchNo = trim((string) ($params['batch_no'] ?? ''));
        if ($batchNo !== '') {
            $query->where('batch_no', $batchNo);
        }

        $status = $params['status'] ?? '';
        if ($status !== '' && $status !== null) {
            $query->where('status', (int) $status);
        }

        $templateId = (int) ($params['template_id'] ?? 0);
        if ($templateId > 0) {
            $query->where('template_id', $templateId);
        }

        $query->where('status', self::STATUS_PENDING);
        $now = date('Y-m-d H:i:s');
        $query->where(function ($q) use ($now) {
            $q->whereNull('expire_time')->whereOr('expire_time', '>', $now);
        });

        return $query;
    }

    /**
     * 单行 → 导出单元格
     *
     * 列顺序必须与 ExportRowProvider::headers('pet_claim_list') 一致，
     * 分片导出任务与表头在同一次导出里对齐。
     */
    public static function exportRowCells(array $row, string $baseUrl, int $now): array
    {
        return [
            (int) $row['id'],
            (string) $row['batch_no'],
            self::statusText($row, $now),
            (string) (($row['template_name'] ?? '') ?: ($row['template_key'] ?? '')),
            (string) $row['pet_name'],
            (string) $row['license_code'],
            (string) ($row['username'] ?? ''),
            (string) $row['order_no'],
            (string) $row['remark'],
            (int) $row['max_devices'],
            (string) ($row['claim_time'] ?? ''),
            (string) ($row['claim_ip'] ?? ''),
            self::link($baseUrl, (string) $row['token']),
        ];
    }

    /**
     * 作废（只允许作废未领取的）
     */
    public static function void(array $ids): array
    {
        $ids = array_values(array_filter(array_map('intval', $ids)));
        if (!$ids) {
            return ['ok' => false, 'msg' => '请选择要作废的链接'];
        }

        $affected = Db::name('pet_claim')
            ->whereIn('id', $ids)
            ->where('status', self::STATUS_PENDING)
            ->update([
                'status'      => self::STATUS_VOID,
                'update_time' => date('Y-m-d H:i:s'),
            ]);

        return ['ok' => true, 'count' => $affected];
    }

    public static function link(string $baseUrl, string $token): string
    {
        return rtrim($baseUrl, '/') . '/claim/' . $token;
    }

    /**
     * 修改第三方订单号（对账纠错用）
     *
     * 一个订单可能对应同批次的多条链接，这里只改指定的那一条；
     * 传空字符串表示清空（例如误填）。
     */
    public static function updateOrderNo(int $id, string $orderNo): array
    {
        if ($id <= 0) {
            return ['ok' => false, 'msg' => '参数错误：缺少领取链接 ID'];
        }
        if (!Db::name('pet_claim')->where('id', $id)->value('id')) {
            return ['ok' => false, 'msg' => '领取链接不存在'];
        }

        $orderNo = mb_substr(trim($orderNo), 0, 64);
        Db::name('pet_claim')->where('id', $id)->update([
            'order_no'    => $orderNo,
            'update_time' => date('Y-m-d H:i:s'),
        ]);

        return ['ok' => true, 'order_no' => $orderNo];
    }

    /**
     * 解析模板里填的网盘地址（后台 textarea）
     *
     * 每行一项：名称|链接|提取码，提取码可省略；也可以只贴一个 http(s) 链接。
     * 无效行直接忽略，避免前台出现死链。
     *
     * @return array<int, array{name:string,url:string,code:string}>
     */
    public static function parseDownloadLinks(string $text): array
    {
        $out = [];

        foreach (preg_split('/\R/u', $text) ?: [] as $line) {
            $line = trim($line);
            if ($line === '') {
                continue;
            }

            $parts = array_map('trim', explode('|', $line));
            $url   = '';
            $name  = '';
            $code  = '';

            if (count($parts) >= 2) {
                $name = $parts[0];
                $url  = $parts[1];
                $code = $parts[2] ?? '';
            } elseif (preg_match('#^https?://\S+$#i', $parts[0])) {
                $name = '下载地址';
                $url  = $parts[0];
            }

            if (!preg_match('#^https?://\S+$#i', $url)) {
                continue;
            }

            $out[] = [
                'name' => mb_substr($name !== '' ? $name : '下载地址', 0, 30),
                'url'  => mb_substr($url, 0, 500),
                'code' => mb_substr($code, 0, 30),
            ];
        }

        return $out;
    }

    /**
     * 保存时把 textarea 归一成「名称|链接|提取码」每行一项
     */
    public static function normalizeDownloadLinks(string $text): string
    {
        $lines = [];
        foreach (self::parseDownloadLinks($text) as $item) {
            $lines[] = implode('|', array_filter(
                [$item['name'], $item['url'], $item['code']],
                static fn(string $v): bool => $v !== ''
            ));
        }

        return mb_substr(implode("\n", $lines), 0, 4000);
    }

    /**
     * 领取页展示的下载地址：取自该链接绑定的模板，不读全局配置
     *
     * @return array<int, array{name:string,url:string,code:string}>
     */
    public static function templateDownloads(int $templateId): array
    {
        if ($templateId <= 0) {
            return [];
        }

        $text = (string) Db::name('pet_template')->where('id', $templateId)->value('download_links');

        return $text !== '' ? self::parseDownloadLinks($text) : [];
    }

    /** 第一个下载地址（兼容只有 download_url 的旧页面） */
    public static function firstDownloadUrl(array $downloads): string
    {
        return $downloads ? (string) $downloads[0]['url'] : '';
    }

    // ------------------------------------------------------------------
    // 内部实现
    // ------------------------------------------------------------------

    /** @return array|null */
    private static function findByToken(string $token)
    {
        $token = strtolower(trim($token));
        if (!preg_match('/^[0-9a-f]{32}$/', $token)) {
            return null;
        }

        $row = Db::name('pet_claim')->where('token', $token)->find();
        if (!$row) {
            return null;
        }

        return is_array($row) ? $row : $row->toArray();
    }

    /**
     * 对外状态：待领取 / 已领取 / 已作废 / 已过期
     *
     * 过期不落库（GET 不写数据），只在展示与领取时按时间判断。
     */
    private static function publicStatus(array $row): string
    {
        $status = (int) $row['status'];
        if ($status === self::STATUS_CLAIMED) {
            return 'claimed';
        }
        if ($status === self::STATUS_VOID) {
            return 'void';
        }

        $expire = trim((string) ($row['expire_time'] ?? ''));
        if ($expire !== '' && strtotime($expire) < time()) {
            return 'expired';
        }

        return 'pending';
    }

    private static function statusText(array $row, int $now): string
    {
        $status = (int) $row['status'];
        if ($status === self::STATUS_CLAIMED) {
            return '已领取';
        }
        if ($status === self::STATUS_VOID) {
            return '已作废';
        }

        $expire = trim((string) ($row['expire_time'] ?? ''));
        if ($expire !== '' && strtotime($expire) < $now) {
            return '已过期';
        }

        return '待领取';
    }

    private static function templateName(int $templateId, string $templateKey): string
    {
        $name = (string) Db::name('pet_template')->where('id', $templateId)->value('name');

        return $name !== '' ? $name : $templateKey;
    }

    /**
     * 领取时建账号、宠物、激活码
     *
     * 这里没有复用 PetService::createPet()：那个方法会重新校验模板是否启用，
     * 而链接可能在模板下架之后才被领取——买家已经付过钱，不能因为下架就领不到。
     * 链接里存了生成时的 template_key 快照，按快照发码即可。
     */
    private static function buildAccountAndPet(array $claim): array
    {
        $username = self::randomUsername();
        $password = self::randomPassword();

        return Db::transaction(function () use ($claim, $username, $password) {
            $now = date('Y-m-d H:i:s');

            $user = new User();
            $user->username = $username;
            $user->password = $password;
            $user->nickname = $username;
            // 手机号必须显式写 NULL：唯一索引允许多个 NULL，但不允许两个空串
            $user->mobile   = null;
            $user->status   = User::STATUS_NORMAL;
            $user->level    = 1;
            $user->save();
            $userId = (int) $user->getAttr('id');
            if ($userId <= 0) {
                throw new \RuntimeException('账号创建失败');
            }

            $templateKey = trim((string) $claim['template_key']);
            $petType     = $templateKey !== '' ? explode('@', $templateKey)[0] : '';
            if ($petType === '') {
                $petType = (string) Db::name('pet_template')->where('id', (int) $claim['template_id'])->value('pet_type');
            }
            if ($petType === '') {
                throw new \RuntimeException('模板类型缺失');
            }

            $petId = (int) Db::name('pet')->insertGetId([
                'user_id'            => $userId,
                'pet_type'           => $petType,
                'template_id'        => (int) $claim['template_id'],
                'template_key'       => $templateKey,
                'name'               => (string) $claim['pet_name'],
                'level'              => 1,
                'exp'                => 0,
                'hunger'             => 100,
                'mood'               => 100,
                'state'              => '{}',
                'status'             => 1,
                'last_interact_time' => $now,
                'last_tick_time'     => $now,
                'create_time'        => $now,
                'update_time'        => $now,
            ]);

            $code      = PetService::generateCode();
            $licenseId = (int) Db::name('pet_license')->insertGetId([
                'pet_id'       => $petId,
                'template_id'  => (int) $claim['template_id'],
                'template_key' => $templateKey,
                'user_id'      => $userId,
                'code'         => $code,
                'max_devices'  => (int) $claim['max_devices'],
                'status'       => 1,
                'create_time'  => $now,
                'update_time'  => $now,
            ]);

            Db::name('pet_log')->insert([
                'pet_id'      => $petId,
                'user_id'     => $userId,
                'action'      => 'system',
                'detail'      => '宠物已创建（闲鱼领取）',
                'exp_delta'   => 0,
                'level_after' => 1,
                'create_time' => $now,
            ]);

            return [
                'user_id'    => $userId,
                'username'   => $username,
                'password'   => $password,
                'pet_id'     => $petId,
                'license_id' => $licenseId,
                'code'       => $code,
            ];
        });
    }

    private static function resultPayload(array $created, array $claim, string $baseUrl, string $viewKey, bool $showPassword = false): array
    {
        $base      = rtrim($baseUrl, '/');
        $downloads = self::templateDownloads((int) ($claim['template_id'] ?? 0));

        return [
            'account'         => (string) ($created['username'] ?? ''),
            'password'        => $showPassword ? (string) ($created['password'] ?? '') : '',
            'password_hidden' => !$showPassword,
            'code'            => (string) ($created['code'] ?? ''),
            'pet_name'      => (string) $claim['pet_name'],
            'template_name' => self::templateName((int) $claim['template_id'], (string) $claim['template_key']),
            'max_devices'   => (int) $claim['max_devices'],
            'login_url'     => $base . '/login',
            'pets_url'      => $base . '/pets',
            'download_url'  => self::firstDownloadUrl($downloads),
            'downloads'     => $downloads,
            'view_key'      => $viewKey,
        ];
    }

    /**
     * 账号：xy + 6 位小写字母/数字（去掉 i l o 0 1），判重含已注销记录
     */
    private static function randomUsername(): string
    {
        $alphabet = 'abcdefghjkmnpqrstuvwxyz23456789';

        for ($attempt = 0; $attempt < 20; $attempt++) {
            $name = 'xy';
            for ($i = 0; $i < 6; $i++) {
                $name .= $alphabet[random_int(0, strlen($alphabet) - 1)];
            }
            if (!Db::name('user')->where('username', $name)->find()) {
                return $name;
            }
        }

        throw new \RuntimeException('账号生成失败');
    }

    /**
     * 密码：10 位，必含字母与数字，避开容易看错的字符
     */
    private static function randomPassword(): string
    {
        $letters = 'abcdefghjkmnpqrstuvwxyzABCDEFGHJKMNPQRSTUVWXYZ';
        $digits  = '23456789';
        $all     = $letters . $digits;

        $password = $letters[random_int(0, strlen($letters) - 1)]
            . $digits[random_int(0, strlen($digits) - 1)];
        for ($i = 0; $i < 8; $i++) {
            $password .= $all[random_int(0, strlen($all) - 1)];
        }

        return str_shuffle($password);
    }

    /**
     * 同一 IP 的领取尝试频率限制
     */
    private static function allowTry(string $ip): bool
    {
        if ($ip === '') {
            return true;
        }

        try {
            $key   = 'pet_claim_try:' . md5($ip);
            $count = (int) Cache::get($key, 0) + 1;
            Cache::set($key, $count, 600);

            return $count <= self::TRY_LIMIT;
        } catch (\Throwable) {
            return true;
        }
    }
}
