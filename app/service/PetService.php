<?php
declare (strict_types = 1);

namespace app\service;

use think\facade\Db;

/**
 * 桌面宠物服务
 *
 * 设计原则：
 *   1. 服务端是唯一真相源：饱食度 / 心情 / 经验的推进全部在服务端计算，
 *      客户端只上报「点了什么动作」，不能上报「加了多少」，从根上防作弊。
 *   2. 衰减靠检查点推进（last_tick_time），按整周期进位：
 *      客户端频繁轮询 state 也不会把衰减重置掉。
 *   3. 互动冷却以 zsk_pet_log 里该动作最近一条记录为准，不额外存字段，
 *      日志本身就是冷却依据，也方便用户申诉追溯。
 *   4. 激活码只是「可撤销的长期凭据」，真正的接口鉴权仍是 JWT；
 *      激活成功后签发的是与前台登录同款的 role=user 令牌。
 *      宠物客户端保存「激活码 + 设备标识」，令牌过期或重启时重新激活即可，
 *      设备已绑定则不会重复占用名额。
 */
class PetService
{
    public const STATUS_NORMAL  = 1;
    public const STATUS_DISABLE = 0;

    /**
     * 互动动作 → 效果配置
     * 经验、冷却、饱食度/心情增益全部允许后台通过 zsk_setting（group=pet）覆盖。
     */
    private static function actionConfig(string $action): ?array
    {
        switch ($action) {
            case 'feed':
                return [
                    'label'  => '喂食',
                    'exp'    => Setting::int('pet.exp_feed', 3),
                    'hunger' => Setting::int('pet.feed_hunger', 20),
                    'mood'   => Setting::int('pet.feed_mood', 0),
                    'cd'     => Setting::int('pet.feed_cd', 600),
                ];
            case 'water':
                return [
                    'label'  => '喝水',
                    'exp'    => Setting::int('pet.exp_water', 2),
                    'hunger' => Setting::int('pet.water_hunger', 0),
                    'mood'   => Setting::int('pet.water_mood', 10),
                    'cd'     => Setting::int('pet.water_cd', 600),
                ];
            case 'pat':
                return [
                    'label'  => '抚摸',
                    'exp'    => Setting::int('pet.exp_pat', 1),
                    'hunger' => Setting::int('pet.pat_hunger', 0),
                    'mood'   => Setting::int('pet.pat_mood', 5),
                    'cd'     => Setting::int('pet.pat_cd', 60),
                ];
        }

        return null;
    }

    /**
     * 生成可读激活码：PET-XXXX-XXXX-XXXX
     * 字母表去掉易混字符（I/O/0/1），共 32 个字符，12 位 ≈ 1.1e18 组合。
     */
    public static function generateCode(): string
    {
        $alphabet = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
        $groups   = [];
        for ($g = 0; $g < 3; $g++) {
            $chunk = '';
            for ($i = 0; $i < 4; $i++) {
                $chunk .= $alphabet[random_int(0, strlen($alphabet) - 1)];
            }
            $groups[] = $chunk;
        }

        return 'PET-' . implode('-', $groups);
    }

    /**
     * 为用户创建宠物并发放激活码
     *
     * @param array $opts template_id / name / max_devices
     * @return array ['ok'=>bool,'msg'=>string,'pet_id'?:int,'license_id'?:int,'code'?:string]
     */
    public static function createPet(int $userId, array $opts): array
    {
        $userId = (int) $userId;
        if ($userId <= 0) {
            return ['ok' => false, 'msg' => '用户不存在'];
        }

        // 必须来自模板库中启用的模板：宠物类型由模板决定，不再让管理员手填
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
            return ['ok' => false, 'msg' => '所选模板不存在或已停用，请重新选择'];
        }
        $template = is_array($template) ? $template : $template->toArray();

        $petType     = trim((string) $template['pet_type']);
        $templateKey = trim((string) ($template['template_key'] ?? ''));
        if ($templateKey === '') {
            $templateKey = $petType . '@' . trim((string) ($template['version'] ?? ''));
        }
        if ($petType === '') {
            return ['ok' => false, 'msg' => '模板缺少宠物类型标识，请联系管理员修正'];
        }

        $name = trim((string) ($opts['name'] ?? ''));
        if ($name === '') {
            $name = (string) $template['name'] ?: $petType;
        }

        $maxDevices = (int) ($opts['max_devices'] ?? 0);
        if ($maxDevices <= 0) {
            $maxDevices = max(1, Setting::int('pet.max_devices_default', 3));
        }

        $user = Db::name('user')->where('id', $userId)->whereNull('delete_time')->find();
        if (!$user) {
            return ['ok' => false, 'msg' => '用户不存在或已注销'];
        }

        return Db::transaction(function () use ($userId, $petType, $name, $maxDevices, $templateId, $templateKey) {
            $now   = date('Y-m-d H:i:s');
            $petId = (int) Db::name('pet')->insertGetId([
                'user_id'            => $userId,
                'pet_type'           => $petType,
                'template_id'        => $templateId,
                'template_key'       => $templateKey,
                'name'               => $name,
                'level'              => 1,
                'exp'                => 0,
                'hunger'             => 100,
                'mood'               => 100,
                'state'              => '{}',
                'status'             => self::STATUS_NORMAL,
                'last_interact_time' => $now,
                'last_tick_time'     => $now,
                'create_time'        => $now,
                'update_time'        => $now,
            ]);

            $code      = self::generateCode();
            $licenseId = (int) Db::name('pet_license')->insertGetId([
                'pet_id'       => $petId,
                'template_id'  => $templateId,
                'template_key' => $templateKey,
                'user_id'      => $userId,
                'code'         => $code,
                'max_devices' => $maxDevices,
                'status'      => 1,
                'create_time' => $now,
                'update_time' => $now,
            ]);

            Db::name('pet_log')->insert([
                'pet_id'      => $petId,
                'user_id'     => $userId,
                'action'      => 'system',
                'detail'      => '宠物已创建',
                'exp_delta'   => 0,
                'level_after' => 1,
                'create_time' => $now,
            ]);

            return [
                'ok'         => true,
                'msg'        => '创建成功',
                'pet_id'     => $petId,
                'license_id' => $licenseId,
                'code'       => $code,
            ];
        });
    }

    /**
     * 激活：用激活码换取令牌，并校验 / 绑定设备
     *
     * @return array ['ok'=>bool,'msg'=>string,'code'?:int,'tokens'?:array,'pet'?:array,'license'?:array]
     */
    public static function activate(string $code, string $deviceId, string $deviceName, string $ip, string $templateKey = ''): array
    {
        $code        = strtoupper(trim($code));
        $deviceId    = trim($deviceId);
        $templateKey = trim($templateKey);
        if ($code === '' || $deviceId === '') {
            return ['ok' => false, 'msg' => '缺少激活码或设备标识'];
        }

        $license = Db::name('pet_license')->where('code', $code)->find();
        if (!$license) {
            return ['ok' => false, 'msg' => '激活码无效'];
        }
        $license = is_array($license) ? $license : $license->toArray();

        if ((int) $license['status'] !== 1) {
            return ['ok' => false, 'msg' => '激活码已被停用'];
        }
        if (!empty($license['expire_time']) && strtotime((string) $license['expire_time']) < time()) {
            return ['ok' => false, 'msg' => '激活码已过期'];
        }

        $pet = Db::name('pet')->where('id', (int) $license['pet_id'])->whereNull('delete_time')->find();
        if (!$pet) {
            return ['ok' => false, 'msg' => '宠物不存在'];
        }
        $pet = is_array($pet) ? $pet : $pet->toArray();
        if ((int) $pet['status'] !== self::STATUS_NORMAL) {
            return ['ok' => false, 'msg' => '宠物已停用'];
        }

        // 激活码绑定模板：只有对应安装包才能激活。
        // 老数据模板标识为空时跳过，避免打断已经发出去的历史激活码。
        $boundKey = trim((string) ($license['template_key'] ?? ''));
        if ($boundKey === '') {
            $boundKey = trim((string) ($pet['template_key'] ?? ''));
        }
        if ($boundKey !== '') {
            if ($templateKey === '') {
                return [
                    'ok'   => false,
                    'code' => 426,
                    'msg'  => '当前安装包版本过旧，请到网站「桌宠下载」重新下载最新版后再激活',
                ];
            }
            if ($templateKey !== $boundKey) {
                return [
                    'ok'   => false,
                    'code' => 426,
                    'msg'  => '该激活码只能用于 ' . $boundKey . ' 这个模板，当前安装包不匹配，请下载对应模板',
                ];
            }
        }

        $user = Db::name('user')
            ->where('id', (int) $license['user_id'])
            ->where('status', 1)
            ->whereNull('delete_time')
            ->find();
        if (!$user) {
            return ['ok' => false, 'msg' => '账号不存在或已被禁用'];
        }
        $user = is_array($user) ? $user : $user->toArray();

        $now      = date('Y-m-d H:i:s');
        $existing = Db::name('pet_device')
            ->where('license_id', (int) $license['id'])
            ->where('device_id', $deviceId)
            ->find();

        if ($existing) {
            $existing = is_array($existing) ? $existing : $existing->toArray();
            if ((int) $existing['status'] !== 1) {
                return ['ok' => false, 'code' => 403, 'msg' => '该设备已被解绑，请到网站重新获取授权'];
            }
            Db::name('pet_device')->where('id', (int) $existing['id'])->update([
                'device_name'    => $deviceName !== '' ? $deviceName : (string) $existing['device_name'],
                'last_ip'        => $ip,
                'last_seen_time' => $now,
                'update_time'    => $now,
            ]);
        } else {
            $active = (int) Db::name('pet_device')
                ->where('license_id', (int) $license['id'])
                ->where('status', 1)
                ->count();
            if ($active >= (int) $license['max_devices']) {
                return [
                    'ok'   => false,
                    'code' => 409,
                    'msg'  => '已达最大激活设备数（' . (int) $license['max_devices'] . ' 台），请先到网站解绑旧设备',
                ];
            }
            Db::name('pet_device')->insert([
                'license_id'     => (int) $license['id'],
                'pet_id'         => (int) $license['pet_id'],
                'user_id'        => (int) $license['user_id'],
                'device_id'      => $deviceId,
                'device_name'    => $deviceName,
                'last_ip'        => $ip,
                'last_seen_time' => $now,
                'status'         => 1,
                'create_time'    => $now,
                'update_time'    => $now,
            ]);
        }

        Db::name('pet_license')->where('id', (int) $license['id'])->update([
            'last_used_time' => $now,
            'update_time'    => $now,
        ]);

        $state = self::state((int) $license['user_id'], (int) $license['pet_id']);

        return [
            'ok'      => true,
            'msg'     => '激活成功',
            'tokens'  => self::issueTokens($user, $deviceId, $boundKey),
            'pet'     => $state['pet'] ?? null,
            'license' => [
                'code'        => (string) $license['code'],
                'max_devices' => (int) $license['max_devices'],
            ],
        ];
    }

    /**
     * 读取宠物状态（顺带结算衰减并落库）
     */
    public static function state(int $userId, int $petId): array
    {
        $pet = Db::name('pet')
            ->where('id', $petId)
            ->where('user_id', $userId)
            ->whereNull('delete_time')
            ->find();
        if (!$pet) {
            return ['ok' => false, 'msg' => '宠物不存在'];
        }
        $pet = is_array($pet) ? $pet : $pet->toArray();

        $pet = self::settleDecay($pet, true);

        return ['ok' => true, 'pet' => self::formatPet($pet)];
    }

    /**
     * 我名下的宠物列表
     */
    public static function listPets(int $userId): array
    {
        $rows = Db::name('pet')
            ->where('user_id', $userId)
            ->whereNull('delete_time')
            ->order('id', 'desc')
            ->select()
            ->toArray();

        $list = [];
        foreach ($rows as $row) {
            $row    = is_array($row) ? $row : $row->toArray();
            $row    = self::settleDecay($row, true);
            $list[] = self::formatPet($row);
        }

        return ['ok' => true, 'list' => $list];
    }

    /**
     * 互动：喂食 / 喝水 / 抚摸
     *
     * 全部效果由服务端计算；客户端只给 action。
     */
    public static function interact(int $userId, int $petId, string $action, string $deviceId): array
    {
        $cfg = self::actionConfig($action);
        if (!$cfg) {
            return ['ok' => false, 'msg' => '不支持的动作'];
        }

        return Db::transaction(function () use ($userId, $petId, $action, $deviceId, $cfg) {
            $pet = Db::name('pet')
                ->where('id', $petId)
                ->where('user_id', $userId)
                ->whereNull('delete_time')
                ->lock(true)
                ->find();
            if (!$pet) {
                return ['ok' => false, 'msg' => '宠物不存在'];
            }
            $pet = is_array($pet) ? $pet : $pet->toArray();
            if ((int) $pet['status'] !== self::STATUS_NORMAL) {
                return ['ok' => false, 'msg' => '宠物已停用'];
            }

            // 先把衰减结算到此刻（只算不落库）
            $pet = self::settleDecay($pet, false);

            // 冷却校验：以日志中该动作最近一条为准
            $cd = max(0, (int) $cfg['cd']);
            if ($cd > 0) {
                $last = Db::name('pet_log')
                    ->where('pet_id', $petId)
                    ->where('action', $action)
                    ->order('id', 'desc')
                    ->find();
                if ($last) {
                    $last   = is_array($last) ? $last : $last->toArray();
                    $remain = $cd - (time() - (int) strtotime((string) $last['create_time']));
                    if ($remain > 0) {
                        // 冷却没到也要把衰减结果落库，避免反复尝试白嫖结算
                        self::persistDecay($pet);

                        return [
                            'ok'   => false,
                            'code' => 429,
                            'msg'  => $cfg['label'] . '太频繁啦，请 ' . $remain . ' 秒后再试',
                            'wait' => $remain,
                        ];
                    }
                }
            }

            $now         = date('Y-m-d H:i:s');
            $beforeLevel = (int) $pet['level'];
            $beforeExp   = (int) $pet['exp'];

            $pet['hunger'] = min(100, (int) $pet['hunger'] + (int) $cfg['hunger']);
            $pet['mood']   = min(100, (int) $pet['mood'] + (int) $cfg['mood']);
            $pet['exp']    = $beforeExp + (int) $cfg['exp'];
            $pet['level']  = self::levelFor((int) $pet['exp']);

            $pet['last_interact_time'] = $now;
            $pet['last_tick_time']     = $now;

            Db::name('pet')->where('id', $petId)->update([
                'hunger'             => $pet['hunger'],
                'mood'               => $pet['mood'],
                'exp'                => $pet['exp'],
                'level'              => $pet['level'],
                'last_interact_time' => $now,
                'last_tick_time'     => $now,
                'update_time'        => $now,
            ]);

            Db::name('pet_log')->insert([
                'pet_id'      => $petId,
                'user_id'     => $userId,
                'action'      => $action,
                'detail'      => $cfg['label'] . '成功',
                'exp_delta'   => (int) $cfg['exp'],
                'level_after' => (int) $pet['level'],
                'device_id'   => $deviceId,
                'create_time' => $now,
            ]);

            if ((int) $pet['level'] > $beforeLevel) {
                Db::name('pet_log')->insert([
                    'pet_id'      => $petId,
                    'user_id'     => $userId,
                    'action'      => 'levelup',
                    'detail'      => '升到 Lv.' . (int) $pet['level'] . ' 啦',
                    'exp_delta'   => 0,
                    'level_after' => (int) $pet['level'],
                    'device_id'   => $deviceId,
                    'create_time' => $now,
                ]);
            }

            return [
                'ok'      => true,
                'msg'     => $cfg['label'] . '成功',
                'pet'     => self::formatPet($pet),
                'expGain' => (int) $cfg['exp'],
                'levelUp' => (int) $pet['level'] > $beforeLevel,
            ];
        });
    }

    /**
     * 成长日志（分页）
     */
    public static function logs(int $userId, int $petId, int $page, int $limit): array
    {
        $query = Db::name('pet_log')->where('pet_id', $petId)->where('user_id', $userId);

        $total = (int) (clone $query)->count();
        $rows  = $query->order('id', 'desc')->page($page, $limit)->select()->toArray();

        $list = [];
        foreach ($rows as $row) {
            $row    = is_array($row) ? $row : $row->toArray();
            $list[] = [
                'id'         => (int) $row['id'],
                'action'     => (string) $row['action'],
                'detail'     => (string) $row['detail'],
                'expDelta'   => (int) $row['exp_delta'],
                'levelAfter' => (int) $row['level_after'],
                'createTime' => (string) $row['create_time'],
            ];
        }

        return ['ok' => true, 'list' => $list, 'total' => $total, 'page' => $page, 'pageSize' => $limit];
    }

    /**
     * 改名
     */
    public static function rename(int $userId, int $petId, string $name): array
    {
        $name = trim($name);
        if ($name === '' || mb_strlen($name, 'UTF-8') > 20) {
            return ['ok' => false, 'msg' => '昵称需为 1-20 个字'];
        }

        $pet = Db::name('pet')->where('id', $petId)->where('user_id', $userId)->whereNull('delete_time')->find();
        if (!$pet) {
            return ['ok' => false, 'msg' => '宠物不存在'];
        }

        $now = date('Y-m-d H:i:s');
        Db::name('pet')->where('id', $petId)->update([
            'name'        => $name,
            'update_time' => $now,
        ]);
        Db::name('pet_log')->insert([
            'pet_id'      => $petId,
            'user_id'     => $userId,
            'action'      => 'rename',
            'detail'      => '改名为「' . $name . '」',
            'exp_delta'   => 0,
            'level_after' => 0,
            'create_time' => $now,
        ]);

        return ['ok' => true, 'msg' => '已改名'];
    }

    /**
     * 取当前激活码（换电脑时在网站展示给用户）
     */
    public static function licenseOf(int $userId, int $petId): array
    {
        $license = Db::name('pet_license')->where('pet_id', $petId)->where('user_id', $userId)->find();
        if (!$license) {
            return ['ok' => false, 'msg' => '激活码不存在'];
        }
        $license = is_array($license) ? $license : $license->toArray();

        return [
            'ok'      => true,
            'license' => [
                'code'         => (string) $license['code'],
                'maxDevices'   => (int) $license['max_devices'],
                'status'       => (int) $license['status'],
                'expireTime'   => (string) ($license['expire_time'] ?? ''),
                'lastUsedTime' => (string) ($license['last_used_time'] ?? ''),
            ],
        ];
    }

    /**
     * 已绑定设备
     */
    public static function devices(int $userId, int $petId): array
    {
        $pet = Db::name('pet')->where('id', $petId)->where('user_id', $userId)->whereNull('delete_time')->find();
        if (!$pet) {
            return ['ok' => false, 'msg' => '宠物不存在'];
        }

        $rows = Db::name('pet_device')->where('pet_id', $petId)->order('id', 'desc')->select()->toArray();
        $list = [];
        foreach ($rows as $row) {
            $row    = is_array($row) ? $row : $row->toArray();
            $list[] = [
                'id'           => (int) $row['id'],
                'deviceId'     => (string) $row['device_id'],
                'deviceName'   => (string) $row['device_name'],
                'lastIp'       => (string) $row['last_ip'],
                'lastSeenTime' => (string) ($row['last_seen_time'] ?? ''),
                'status'       => (int) $row['status'],
            ];
        }

        return ['ok' => true, 'list' => $list];
    }

    /**
     * 校验客户端令牌绑定的设备是否仍然有效
     *
     * 解绑只是把 status 置 0（保留记录，便于用户看到历史设备），
     * 所以每次请求都要查当前状态，不能只看令牌是否没过期。
     */
    public static function deviceActive(int $userId, int $petId, string $deviceId): bool
    {
        if ($userId <= 0 || $petId <= 0 || $deviceId === '') {
            return false;
        }
        $row = Db::name('pet_device')
            ->where('user_id', $userId)
            ->where('pet_id', $petId)
            ->where('device_id', $deviceId)
            ->find();
        if (!$row) {
            return false;
        }
        $row = is_array($row) ? $row : $row->toArray();

        return (int) $row['status'] === 1;
    }

    /**
     * 宠物绑定的模板标识（令牌里也带一份，防止把配置复制到别的安装包上用）
     */
    public static function templateOf(int $petId): string
    {
        if ($petId <= 0) {
            return '';
        }

        return (string) Db::name('pet')
            ->where('id', $petId)
            ->whereNull('delete_time')
            ->value('template_key');
    }

    /**
     * 解绑设备（用户自助换机）
     */
    public static function revokeDevice(int $userId, int $petId, int $deviceRowId): array
    {
        $row = Db::name('pet_device')
            ->where('id', $deviceRowId)
            ->where('pet_id', $petId)
            ->where('user_id', $userId)
            ->find();
        if (!$row) {
            return ['ok' => false, 'msg' => '设备不存在'];
        }

        Db::name('pet_device')->where('id', $deviceRowId)->update([
            'status'      => 0,
            'update_time' => date('Y-m-d H:i:s'),
        ]);

        return ['ok' => true, 'msg' => '设备已解绑，可在新电脑重新激活'];
    }

    /**
     * 轮换激活码（旧码立即失效）
     */
    public static function rotateLicense(int $petId): array
    {
        $license = Db::name('pet_license')->where('pet_id', $petId)->find();
        if (!$license) {
            return ['ok' => false, 'msg' => '激活码不存在'];
        }
        $license = is_array($license) ? $license : $license->toArray();

        $code = self::generateCode();
        Db::name('pet_license')->where('id', (int) $license['id'])->update([
            'code'        => $code,
            'update_time' => date('Y-m-d H:i:s'),
        ]);

        return ['ok' => true, 'msg' => '激活码已重新生成，旧码立即失效', 'code' => $code];
    }

    /**
     * 等级 / 经验 / 衰减规则（前端展示说明用）
     *
     * 等级由经验直接换算，没有单独的升级曲线：
     *   level = floor(exp / step) + 1，step 默认 100，可被 pet.level_max 封顶
     * 即 Lv.1 = 0~99、Lv.2 = 100~199，每级固定需要的经验相同。
     * 衰减间隔与每次扣减量同样来自 zsk_setting，后台改完即时反映到这里。
     */
    public static function levelRules(): array
    {
        $step = max(1, Setting::int('pet.level_step', 100));

        $actions = [];
        foreach (['feed', 'water', 'pat'] as $action) {
            $cfg = self::actionConfig($action);
            if ($cfg === null) {
                continue;
            }
            $actions[] = [
                'key'      => $action,
                'label'    => $cfg['label'],
                'exp'      => (int) $cfg['exp'],
                'hunger'   => (int) $cfg['hunger'],
                'mood'     => (int) $cfg['mood'],
                'cooldown' => (int) $cfg['cd'],
            ];
        }

        return [
            'levelStep'    => $step,
            'maxLevel'     => self::maxLevel(),
            'actions'      => $actions,
            'decaySeconds' => max(60, Setting::int('pet.decay_sec', 1200)),
            'decayHunger'  => max(0, Setting::int('pet.decay_hunger', 1)),
            'decayMood'    => max(0, Setting::int('pet.decay_mood', 1)),
        ];
    }

    /**
     * 统一输出结构（把数据库行转成前端友好的驼峰字段）
     */
    public static function formatPet(array $pet): array
    {
        $state = [];
        if (!empty($pet['state'])) {
            $decoded = json_decode((string) $pet['state'], true);
            if (is_array($decoded)) {
                $state = $decoded;
            }
        }

        // 等级/经验：level = exp / step + 1，这里顺带给出本级进度与升级差额，
        // 前端不用自己猜公式，改 step 也不会各页面不一致。
        $step     = max(1, Setting::int('pet.level_step', 100));
        $maxLevel = self::maxLevel();
        $level    = max(1, (int) $pet['level']);
        $exp      = max(0, (int) $pet['exp']);
        $atMax    = $maxLevel > 0 && $level >= $maxLevel;
        $inLevel  = $atMax ? $step : $exp % $step;

        return [
            'id'               => (int) $pet['id'],
            'petType'          => (string) $pet['pet_type'],
            'templateId'       => (int) ($pet['template_id'] ?? 0),
            'templateKey'      => (string) ($pet['template_key'] ?? ''),
            'name'             => (string) $pet['name'],
            'level'            => $level,
            'exp'              => $exp,
            'levelStep'        => $step,
            'maxLevel'         => $maxLevel,
            'expInLevel'       => $inLevel,
            'expToNext'        => $atMax ? 0 : $step - $inLevel,
            'nextLevel'        => $atMax ? $level : $level + 1,
            'levelProgress'    => $atMax ? 1 : round($inLevel / $step, 4),
            // 三个时期的分界等级：幼年体 → 成熟期 → 完全体，客户端按这两个值切图
            'stageMature'      => max(2, Setting::int('pet.stage_mature', 3)),
            'stageFull'        => max(3, Setting::int('pet.stage_full', 10)),
            // 自动说话间隔（秒，0=关闭）：客户端据此决定多久自己说一句词库内容
            'autoSaySeconds'   => max(0, Setting::int('pet.auto_say_sec', 0)),
            'hunger'           => (int) $pet['hunger'],
            'mood'             => (int) $pet['mood'],
            'state'            => $state,
            'status'           => (int) $pet['status'],
            'lastInteractTime' => (string) ($pet['last_interact_time'] ?? ''),
            'createTime'       => (string) ($pet['create_time'] ?? ''),
        ];
    }

    /**
     * 衰减结算
     *
     * 按 last_tick_time 到现在的整周期数扣减饱食度与心情；
     * 间隔与每次扣减量都走 zsk_setting（group=pet），运营改完即时生效。
     * 检查点只前进「整周期」的整数倍，余量保留，避免频繁轮询把衰减重置。
     *
     * @param bool $persist 是否把结算结果写回数据库
     */
    private static function settleDecay(array $pet, bool $persist = false): array
    {
        $interval = max(60, Setting::int('pet.decay_sec', 1200));
        $lastTick = strtotime((string) ($pet['last_tick_time'] ?? ''));
        if ($lastTick === false || $lastTick <= 0) {
            $lastTick = strtotime((string) ($pet['create_time'] ?? '')) ?: time();
        }

        $elapsed = max(0, time() - $lastTick);
        $ticks   = intdiv($elapsed, $interval);
        if ($ticks <= 0) {
            return $pet;
        }

        // 每次结算扣多少由后台决定，0 表示该项不衰减
        $dropHunger = max(0, Setting::int('pet.decay_hunger', 1));
        $dropMood   = max(0, Setting::int('pet.decay_mood', 1));

        $pet['hunger']         = max(0, (int) $pet['hunger'] - $ticks * $dropHunger);
        $pet['mood']           = max(0, (int) $pet['mood'] - $ticks * $dropMood);
        $pet['last_tick_time'] = date('Y-m-d H:i:s', $lastTick + $ticks * $interval);

        if ($persist) {
            self::persistDecay($pet);
        }

        return $pet;
    }

    /**
     * 把衰减结果写回数据库
     */
    private static function persistDecay(array $pet): void
    {
        Db::name('pet')->where('id', (int) $pet['id'])->update([
            'hunger'         => (int) $pet['hunger'],
            'mood'           => (int) $pet['mood'],
            'last_tick_time' => (string) $pet['last_tick_time'],
            'update_time'    => date('Y-m-d H:i:s'),
        ]);
    }

    /**
     * 经验 → 等级：level = exp / step + 1（受 level_max 上限约束）
     */
    public static function levelFor(int $exp): int
    {
        $step  = max(1, Setting::int('pet.level_step', 100));
        $level = max(1, intdiv(max(0, $exp), $step) + 1);
        $max   = self::maxLevel();

        return $max > 0 ? min($level, $max) : $level;
    }

    /**
     * 等级上限，0 表示不限制
     */
    private static function maxLevel(): int
    {
        return max(0, Setting::int('pet.level_max', 0));
    }

    /**
     * 签发宠物客户端用的令牌
     *
     * 与前台登录同款 role=user，但有效期更长，
     * 免得桌宠每天都要用户重新激活：
     *   · access 默认 7 天（令牌过期后客户端用「激活码 + 设备标识」重新激活即可）
     *   · refresh 默认 365 天（保留给需要走 refresh 的客户端）
     */
    private static function issueTokens(array $user, string $deviceId = '', string $templateKey = ''): array
    {
        $accessTtl  = max(300, Setting::int('pet.token_ttl', 604800));
        $refreshTtl = max($accessTtl, Setting::int('pet.refresh_ttl', 31536000));

        // pet=1 用来区分「桌面客户端令牌」与「网站登录令牌」：
        // 网站「我的桌宠」页只需要账号登录态，不受设备解绑影响；
        // 客户端令牌则必须带上激活时的设备，服务端每次请求都校验该设备仍是已绑定状态。
        $base = [
            'id'           => (int) $user['id'],
            'username'     => (string) ($user['username'] ?? ''),
            'role'         => Jwt::ROLE_USER,
            'pet'          => 1,
            'device_id'    => $deviceId,
            'template_key' => $templateKey,
        ];

        return [
            'token'            => Jwt::encode($base + ['type' => Jwt::TYPE_ACCESS], $accessTtl),
            'refreshToken'     => Jwt::encode($base + ['type' => Jwt::TYPE_REFRESH], $refreshTtl),
            'tokenType'        => 'Bearer',
            'expiresIn'        => $accessTtl,
            'refreshExpiresIn' => $refreshTtl,
        ];
    }
}
