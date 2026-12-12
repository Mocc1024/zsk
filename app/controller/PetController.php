<?php
declare (strict_types = 1);

namespace app\controller;

use app\BaseController;
use app\middleware\UserAuth;
use app\service\Context;
use app\service\Jwt;
use app\service\PetService;
use app\service\Setting;
use think\facade\Db;

/**
 * C 端：桌面宠物
 *
 * activate 免鉴权：用激活码换令牌，此刻调用方还没有令牌，必须放在 UserAuth 之外；
 * 其余接口走 UserAuth，只能操作自己名下的宠物（user_id 全部取自令牌上下文，
 * 不接受前端传入，避免越权操作他人宠物）。
 */
class PetController extends BaseController
{
    /**
     * 桌面客户端专用：校验令牌里的设备是否仍已绑定
     *
     * 网站「我的桌宠」用的是普通登录令牌（没有 pet 标记），不受设备解绑影响；
     * 客户端令牌带 pet=1 + device_id，解绑后马上被拒绝，不必等 7 天令牌过期。
     *
     * @return array|null 有错误时返回 ['code'=>..,'msg'=>..]，正常返回 null
     */
    private function guardDevice(int $petId): ?array
    {
        $payload = Jwt::decode(UserAuth::bearer($this->request));
        if ($payload === null) {
            return ['code' => 401, 'msg' => '登录令牌无效，请重新激活'];
        }
        if (empty($payload['pet'])) {
            // 网站登录态：可以在网页上查看/管理自己名下所有宠物
            return null;
        }

        $deviceId = (string) ($payload['device_id'] ?? '');
        if ($deviceId === '' || !PetService::deviceActive(Context::userId(), $petId, $deviceId)) {
            return [
                'code' => 403,
                'msg'  => '该设备已被解绑，请在网站「我的桌宠」重新获取激活码',
            ];
        }

        // 激活码停用 / 过期必须立即生效，不能等 access token 过期（默认 7 天）后
        // 重新激活才拒绝。这里用独立状态码 451，避免客户端把 403 当成「设备已解绑」
        // 而清空本地激活信息（清掉以后用户还得重新找回激活码）。
        $license = Db::name('pet_license')
            ->field('status,expire_time')
            ->where('pet_id', $petId)
            ->find();
        if (!$license) {
            return ['code' => 451, 'msg' => '该宠物没有激活码，请联系卖家'];
        }
        if ((int) $license['status'] !== 1) {
            return ['code' => 451, 'msg' => '激活码已被停用，请联系卖家'];
        }
        if (!empty($license['expire_time']) && strtotime((string) $license['expire_time']) < time()) {
            return ['code' => 451, 'msg' => '激活码已过期，请联系卖家'];
        }

        // 令牌绑定的模板必须与宠物所属模板一致：
        // 拿 A 模板的令牌去驱动 B 模板的宠物直接拒绝（老安装包令牌没有该字段，沿用旧逻辑放行）
        $tokenKey = trim((string) ($payload['template_key'] ?? ''));
        if ($tokenKey !== '') {
            $petKey = PetService::templateOf($petId);
            if ($petKey !== '' && $petKey !== $tokenKey) {
                return [
                    'code' => 403,
                    'msg'  => '当前安装包与该宠物所属模板不一致，请下载对应模板后重新激活',
                ];
            }
        }

        return null;
    }

    /**
     * 激活：绑定设备并签发 role=user 令牌
     *
     * 参数：code（激活码）、device_id（设备唯一标识）、device_name（可选）、
     *       template_key（安装包自带的模板标识 pet_type@version，用于校验模板是否匹配）
     */
    public function activate()
    {
        $data        = $this->params();
        $code        = (string) ($data['code'] ?? '');
        $deviceId    = (string) ($data['device_id'] ?? $data['deviceId'] ?? '');
        $deviceName  = (string) ($data['device_name'] ?? $data['deviceName'] ?? '');
        $templateKey = (string) ($data['template_key'] ?? $data['templateKey'] ?? '');

        $result = PetService::activate($code, $deviceId, $deviceName, $this->request->ip(), $templateKey);
        if (empty($result['ok'])) {
            return $this->fail((string) ($result['msg'] ?? '激活失败'), (int) ($result['code'] ?? 1));
        }

        return $this->success([
            'tokens'  => $result['tokens'],
            'pet'     => $result['pet'],
            'license' => $result['license'],
        ], (string) $result['msg']);
    }

    /**
     * 我名下的宠物列表
     */
    public function pets()
    {
        $result = PetService::listPets(Context::userId());

        // rules：等级/经验规则，前端用来展示「还需 X 经验升级」和规则说明
        return $this->success([
            'list'  => $result['list'] ?? [],
            'rules' => PetService::levelRules(),
        ]);
    }

    /**
     * 宠物状态（顺带结算衰减）
     */
    public function state()
    {
        $petId = (int) $this->request->param('id', 0);
        if ($error = $this->guardDevice($petId)) {
            return $this->fail($error['msg'], $error['code']);
        }
        $result = PetService::state(Context::userId(), $petId);
        if (empty($result['ok'])) {
            return $this->fail((string) $result['msg'], 404);
        }

        return $this->success(['pet' => $result['pet']]);
    }

    /**
     * 互动：喂食 / 喝水 / 抚摸
     *
     * 参数：action（feed / water / pat）、device_id（可选，用于日志来源）
     */
    public function interact()
    {
        $petId = (int) $this->request->param('id', 0);
        if ($error = $this->guardDevice($petId)) {
            return $this->fail($error['msg'], $error['code']);
        }
        $data  = $this->params();

        $action   = (string) ($data['action'] ?? '');
        $deviceId = (string) ($data['device_id'] ?? $data['deviceId'] ?? '');

        $result = PetService::interact(Context::userId(), $petId, $action, $deviceId);
        if (empty($result['ok'])) {
            return $this->fail(
                (string) $result['msg'],
                (int) ($result['code'] ?? 1),
                $result
            );
        }

        return $this->success([
            'pet'     => $result['pet'],
            'expGain' => $result['expGain'],
            'levelUp' => $result['levelUp'],
        ], (string) $result['msg']);
    }

    /**
     * 成长日志（分页）
     */
    public function logs()
    {
        $petId = (int) $this->request->param('id', 0);
        if ($error = $this->guardDevice($petId)) {
            return $this->fail($error['msg'], $error['code']);
        }
        [$page, $limit] = $this->pageInfo();

        $result = PetService::logs(Context::userId(), $petId, $page, $limit);

        return $this->success([
            'list'     => $result['list'] ?? [],
            'total'    => $result['total'] ?? 0,
            'page'     => $result['page'] ?? $page,
            'pageSize' => $result['pageSize'] ?? $limit,
        ]);
    }

    /**
     * 改名
     */
    public function renamePet()
    {
        $petId = (int) $this->request->param('id', 0);
        if ($error = $this->guardDevice($petId)) {
            return $this->fail($error['msg'], $error['code']);
        }
        $data  = $this->params();

        $result = PetService::rename(Context::userId(), $petId, (string) ($data['name'] ?? ''));
        if (empty($result['ok'])) {
            return $this->fail((string) $result['msg']);
        }

        return $this->success(null, (string) $result['msg']);
    }

    /**
     * 重新获取授权：换电脑时在网站点它，拿到当前激活码
     */
    public function rebind()
    {
        $petId = (int) $this->request->param('id', 0);
        if ($error = $this->guardDevice($petId)) {
            return $this->fail($error['msg'], $error['code']);
        }
        $result = PetService::licenseOf(Context::userId(), $petId);
        if (empty($result['ok'])) {
            return $this->fail((string) $result['msg'], 404);
        }

        return $this->success(['license' => $result['license']], '请在新电脑用该激活码重新激活');
    }

    /**
     * 已绑定设备
     */
    public function devices()
    {
        $petId = (int) $this->request->param('id', 0);
        if ($error = $this->guardDevice($petId)) {
            return $this->fail($error['msg'], $error['code']);
        }
        $result = PetService::devices(Context::userId(), $petId);
        if (empty($result['ok'])) {
            return $this->fail((string) $result['msg'], 404);
        }

        return $this->success(['list' => $result['list']]);
    }

    /**
     * 词库：取当前桌宠可用的「说句话」内容
     *
     * 规则与后台词库管理一致：
     *   · pet_type 为空的词条 → 全部模板通用；
     *   · pet_type 与当前宠物类型相同的词条 → 只对该类型生效。
     * 只返回启用且未删除的词条；按排序值倒序，客户端随机取一条。
     */
    public function phrases()
    {
        $petId = (int) $this->request->param('id', 0);
        if ($error = $this->guardDevice($petId)) {
            return $this->fail($error['msg'], $error['code']);
        }

        $pet = Db::name('pet')->where('id', $petId)->where('user_id', Context::userId())->find();
        if (!$pet) {
            return $this->fail('宠物不存在', 404);
        }

        $petType = trim((string) ($pet['pet_type'] ?? ''));
        if ($petType === '') {
            // 老数据没写 pet_type 时，从模板标识里兜底解析（pet_type@version）
            $key     = PetService::templateOf($petId);
            $petType = $key !== '' ? explode('@', $key)[0] : '';
        }

        $list = Db::name('pet_word')
            ->field('id, content, pet_type')
            ->where('status', 1)
            ->whereNull('delete_time')
            ->where(function ($query) use ($petType) {
                $query->where('pet_type', '');
                if ($petType !== '') {
                    $query->whereOr('pet_type', $petType);
                }
            })
            ->order('sort', 'desc')
            ->order('id', 'desc')
            ->select()
            ->toArray();

        $words = [];
        foreach ($list as $row) {
            $content = trim((string) ($row['content'] ?? ''));
            if ($content !== '') {
                $words[] = $content;
            }
        }

        return $this->success([
            'pet_type'        => $petType,
            'list'            => $words,
            'auto_say_sec'    => max(0, Setting::int('pet.auto_say_sec', 0)),
        ]);
    }

    /**
     * 解绑某台设备
     *
     * 参数：device_row_id（zsk_pet_device.id，注意不是客户端的 device_id）
     */
    public function revokeDevice()
    {
        $petId = (int) $this->request->param('id', 0);
        if ($error = $this->guardDevice($petId)) {
            return $this->fail($error['msg'], $error['code']);
        }
        $data  = $this->params();

        $deviceRowId = (int) ($data['device_row_id'] ?? 0);

        $result = PetService::revokeDevice(Context::userId(), $petId, $deviceRowId);
        if (empty($result['ok'])) {
            return $this->fail((string) $result['msg']);
        }

        return $this->success(null, (string) $result['msg']);
    }
}
