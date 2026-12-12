<?php
declare (strict_types = 1);

namespace app\controller;

use app\BaseController;
use app\service\PetClaimService;

/**
 * C 端：闲鱼领取链接（免鉴权）
 *
 * 买家在闲鱼付款后拿到一条 /claim/<token> 链接，此时他还没有账号，
 * 所以这三个接口必须放在 UserAuth 之外，靠 token 本身做凭据：
 *   · info  —— 打开页面先看状态（不泄露账密）
 *   · claim —— 真正领取，建账号 / 建宠物 / 发激活码
 *   · view  —— 同一浏览器凭 view_key 复看（密码不再返回）
 */
class PetClaimController extends BaseController
{
    /**
     * 链接状态
     */
    public function info($token = '')
    {
        $result = PetClaimService::info((string) $token);
        if (empty($result['ok'])) {
            return $this->fail((string) $result['msg'], (int) ($result['code'] ?? 1));
        }

        return $this->success(['claim' => $result['claim']])
            ->header(['Cache-Control' => 'no-store, no-cache, must-revalidate, max-age=0']);
    }

    /**
     * 领取
     */
    public function claim($token = '')
    {
        $result = PetClaimService::claim(
            (string) $token,
            $this->request->domain(),
            (string) $this->request->ip(),
            (string) $this->request->header('user-agent', '')
        );
        if (empty($result['ok'])) {
            return $this->fail((string) $result['msg'], (int) ($result['code'] ?? 1));
        }

        return $this->success($result['data'], '领取成功');
    }

    /**
     * 复看：任何人拿到领取链接都可以查看已领取信息
     */
    public function view($token = '')
    {
        $result = PetClaimService::view((string) $token, $this->request->domain());
        if (empty($result['ok'])) {
            return $this->fail((string) $result['msg'], (int) ($result['code'] ?? 1));
        }

        return $this->success($result['data']);
    }
}
