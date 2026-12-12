<?php
declare (strict_types = 1);

namespace app\controller;

use app\BaseController;
use app\service\Context;
use app\service\PetClaimService;
use think\facade\Db;

/**
 * 后台：桌宠领取链接（闲鱼发卡）
 *
 * 卖家在闲鱼卖桌宠，个人卖家拿不到订单 API，
 * 所以在这里按模板批量生成一次性链接，导入闲鱼的「自动发货 → 卡密」，
 * 买家付款后由平台自动发一条链接——点开即建号、建宠物、发激活码。
 */
class PetClaimManageController extends BaseController
{
    /**
     * 列表（分页 + 关键字 + 状态 + 批次 + 模板）
     */
    public function index()
    {
        $this->checkPermission('pet.claim.list');

        [$page, $limit] = $this->pageInfo();
        $data = PetClaimService::adminList($this->params(), $this->request->domain(), $page, $limit);

        return $this->success($data);
    }

    /**
     * 可供领取的模板下拉
     *
     * 不用 pet-template/enabled：那个接口挂的是 pet.create 权限，
     * 只负责发链接的运营不一定有建宠物的权限。
     */
    public function templates()
    {
        $this->checkPermission('pet.claim.create');

        $list = Db::name('pet_template')
            ->field('id, name, template_key')
            ->where('status', 1)
            ->whereNull('delete_time')
            ->order('sort', 'desc')
            ->order('id', 'desc')
            ->select()
            ->toArray();

        return $this->success(['list' => $list]);
    }

    /**
     * 批量生成
     *
     * 参数：template_id、count、pet_name、max_devices、expire_hours、order_no、remark
     */
    public function create()
    {
        $this->checkPermission('pet.claim.create');

        $result = PetClaimService::createBatch((int) $this->adminId(), $this->params());
        if (empty($result['ok'])) {
            return $this->fail((string) $result['msg']);
        }

        $rows = Db::name('pet_claim')
            ->field('token, order_no')
            ->where('batch_no', (string) $result['batch_no'])
            ->order('id', 'asc')
            ->select()
            ->toArray();

        $base  = $this->request->domain();
        $links = array_map(
            static fn(array $row): string => PetClaimService::link($base, (string) $row['token']),
            $rows
        );

        $this->log('pet', 'claim-create', '生成领取链接 ' . $result['count'] . ' 条（批次 ' . $result['batch_no'] . '）');

        return $this->success([
            'batch_no'     => $result['batch_no'],
            'count'        => $result['count'],
            'expire_time'  => $result['expire_time'],
            'template_key' => $result['template_key'],
            'links'        => $links,
        ], '已生成 ' . $result['count'] . ' 条领取链接');
    }

    /**
     * 作废（只作废未领取的）
     */
    public function void()
    {
        $this->checkPermission('pet.claim.void');

        $data = $this->params();
        $ids  = isset($data['ids']) && is_array($data['ids']) ? $data['ids'] : [];
        if (!$ids && !empty($data['id'])) {
            $ids = [(int) $data['id']];
        }

        $result = PetClaimService::void($ids);
        if (empty($result['ok'])) {
            return $this->fail((string) $result['msg']);
        }

        $this->log('pet', 'claim-void', '作废领取链接 ' . $result['count'] . ' 条');

        return $this->success(['count' => $result['count']], '已作废 ' . $result['count'] . ' 条');
    }

    /**
     * 修改第三方订单号（对账纠错用；传空表示清空）
     */
    public function updateOrderNo()
    {
        $this->checkPermission('pet.claim.edit');

        $data    = $this->params();
        $id      = (int) ($data['id'] ?? 0);
        $orderNo = (string) ($data['order_no'] ?? '');

        $result = PetClaimService::updateOrderNo($id, $orderNo);
        if (empty($result['ok'])) {
            return $this->fail((string) $result['msg']);
        }

        $this->log(
            'pet',
            'claim-order-no',
            '修改领取链接 #' . $id . ' 的第三方订单号为 ' . ($result['order_no'] === '' ? '（空）' : $result['order_no'])
        );

        return $this->success(['order_no' => $result['order_no']], '已保存');
    }

    /**
     * 当前登录管理员 ID
     */
    private function adminId(): int
    {
        return Context::adminId();
    }
}
