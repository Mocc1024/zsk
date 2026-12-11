<?php
declare (strict_types = 1);

namespace app\controller;

use app\BaseController;
use app\service\PetService;
use think\facade\Db;

/**
 * 后台：桌面宠物管理（发码 / 启停 / 轮换激活码）
 *
 * 与 C 端 PetController 分工：
 *   · 这里由管理员在后台为用户创建宠物并拿到激活码（明文只出现一次，请转告用户）
 *   · 用户端只能操作自己名下宠物，且看不到别人的激活码
 */
class PetManageController extends BaseController
{
    /**
     * 列表（分页 + 关键字 + 宠物类型 + 状态）
     */
    public function index()
    {
        $this->checkPermission('pet.list');

        [$page, $limit] = $this->pageInfo();

        $query = Db::name('pet')->alias('p')
            ->field('p.*, u.username, u.nickname')
            ->join('user u', 'p.user_id = u.id', 'LEFT')
            ->whereNull('p.delete_time');

        $keyword = trim((string) $this->input('keyword', ''));
        if ($keyword !== '') {
            $query->where('u.username|u.nickname|p.name', 'like', '%' . $keyword . '%');
        }

        $petType = trim((string) $this->input('pet_type', ''));
        if ($petType !== '') {
            $query->where('p.pet_type', $petType);
        }

        $status = $this->input('status', '');
        if ($status !== '' && $status !== null) {
            $query->where('p.status', (int) $status);
        }

        $total = (int) (clone $query)->count();
        $list  = $query->order('p.id', 'desc')->page($page, $limit)->select()->toArray();

        // 已绑定设备数：按宠物一次聚合查询，status=1 才算在绑（解绑只置 0，记录保留）
        $deviceCounts = [];
        $petIds = array_column($list, 'id');
        if ($petIds) {
            $rows = Db::name('pet_device')
                ->field('pet_id, COUNT(*) AS device_count')
                ->whereIn('pet_id', $petIds)
                ->where('status', 1)
                ->group('pet_id')
                ->select();
            foreach ($rows as $row) {
                $deviceCounts[(int) $row['pet_id']] = (int) $row['device_count'];
            }
        }

        foreach ($list as &$item) {
            $license = Db::name('pet_license')->where('pet_id', (int) $item['id'])->find();
            if ($license) {
                $license = is_array($license) ? $license : $license->toArray();
                $item['license_code'] = self::maskCode((string) $license['code']);
                $item['license_status'] = (int) $license['status'];
                $item['max_devices'] = (int) ($license['max_devices'] ?? 0);
            } else {
                $item['license_code']   = '';
                $item['license_status'] = 0;
                $item['max_devices']    = 0;
            }
            $item['device_count'] = $deviceCounts[(int) $item['id']] ?? 0;
            $item['status_text'] = (int) $item['status'] === PetService::STATUS_NORMAL ? '正常' : '停用';
        }
        unset($item);

        return $this->success([
            'list'     => $list,
            'total'    => $total,
            'page'     => $page,
            'pageSize' => $limit,
            // 等级/经验规则：后台页面直接展示，避免运营不知道 exp 怎么算
            'rules'    => PetService::levelRules(),
        ]);
    }

    /**
     * 新建宠物并为该用户发放激活码
     *
     * 参数：user_id、template_id、name（可选）、max_devices（可选）
     * 宠物类型由模板决定，激活码只能给该模板的安装包用。
     * 返回的 code 是明文激活码，仅在本次响应里完整出现。
     */
    public function save()
    {
        $this->checkPermission('pet.create');

        $data       = $this->params();
        $userId     = (int) ($data['user_id'] ?? 0);
        $templateId = (int) ($data['template_id'] ?? 0);
        $name       = trim((string) ($data['name'] ?? ''));
        $maxDevices = (int) ($data['max_devices'] ?? 0);

        if ($userId <= 0) {
            return $this->fail('请选择归属用户');
        }
        if ($templateId <= 0) {
            return $this->fail('请选择模板库中启用的模板');
        }

        $result = PetService::createPet($userId, [
            'template_id' => $templateId,
            'name'        => $name,
            'max_devices' => $maxDevices,
        ]);
        if (empty($result['ok'])) {
            return $this->fail((string) $result['msg']);
        }

        $template = Db::name('pet_template')->where('id', $templateId)->find();
        $this->log('pet', 'create', '为用户 #' . $userId . ' 创建宠物 #' . $result['pet_id']
            . '（模板 #' . $templateId . ' ' . (string) ($template['template_key'] ?? '') . '）');

        return $this->success([
            'pet_id'     => $result['pet_id'],
            'license_id' => $result['license_id'],
            'code'       => $result['code'],
        ], '宠物已创建，激活码：' . $result['code']);
    }

    /**
     * 详情（含激活码明文、绑定设备）
     */
    public function read($id = 0)
    {
        $this->checkPermission('pet.list');

        $id  = (int) ($id ?: $this->request->param('id'));
        $pet = Db::name('pet')->where('id', $id)->whereNull('delete_time')->find();
        if (!$pet) {
            return $this->fail('宠物不存在', 404);
        }
        $pet = is_array($pet) ? $pet : $pet->toArray();

        $license = Db::name('pet_license')->where('pet_id', $id)->find();
        if ($license) {
            $license = is_array($license) ? $license : $license->toArray();
            $license = [
                'code'           => (string) $license['code'],
                'max_devices'    => (int) $license['max_devices'],
                'status'         => (int) $license['status'],
                'expire_time'    => (string) ($license['expire_time'] ?? ''),
                'last_used_time' => (string) ($license['last_used_time'] ?? ''),
            ];
        }

        $devices = Db::name('pet_device')->where('pet_id', $id)->order('id', 'desc')->select()->toArray();

        return $this->success([
            'pet'     => $pet,
            'license' => $license,
            'devices' => $devices,
        ]);
    }

    /**
     * 启停宠物
     */
    public function status($id = 0)
    {
        $this->checkPermission('pet.status');

        $id     = (int) ($id ?: $this->request->param('id'));
        $status = (int) $this->input('status', 0) === PetService::STATUS_NORMAL
            ? PetService::STATUS_NORMAL
            : PetService::STATUS_DISABLE;

        Db::name('pet')->where('id', $id)->update([
            'status'      => $status,
            'update_time' => date('Y-m-d H:i:s'),
        ]);

        $this->log('pet', 'status', ($status === PetService::STATUS_NORMAL ? '启用' : '停用') . '宠物 #' . $id);

        return $this->success(null, $status === PetService::STATUS_NORMAL ? '已启用' : '已停用');
    }

    /**
     * 轮换激活码（旧码立即失效）
     */
    public function rotateLicense($id = 0)
    {
        $this->checkPermission('pet.license');

        $id     = (int) ($id ?: $this->request->param('id'));
        $result = PetService::rotateLicense($id);
        if (empty($result['ok'])) {
            return $this->fail((string) $result['msg'], 404);
        }

        $this->log('pet', 'rotate', '轮换宠物激活码 #' . $id);

        return $this->success(['code' => $result['code']], '已重新生成激活码，旧码立即失效');
    }

    /**
     * 启停激活码
     */
    public function licenseStatus($id = 0)
    {
        $this->checkPermission('pet.license');

        $id     = (int) ($id ?: $this->request->param('id'));
        $status = (int) $this->input('status', 0) === 1 ? 1 : 0;

        $license = Db::name('pet_license')->where('pet_id', $id)->find();
        if (!$license) {
            return $this->fail('激活码不存在', 404);
        }

        Db::name('pet_license')->where('pet_id', $id)->update([
            'status'      => $status,
            'update_time' => date('Y-m-d H:i:s'),
        ]);

        $this->log('pet', 'license-status', ($status ? '启用' : '停用') . '宠物 #' . $id . ' 的激活码');

        return $this->success(null, $status ? '激活码已启用' : '激活码已停用');
    }

    /**
     * 激活码脱敏：保留前 8 位
     */
    private static function maskCode(string $code): string
    {
        if ($code === '') {
            return '';
        }
        if (strlen($code) <= 8) {
            return $code;
        }

        return substr($code, 0, 8) . '****';
    }
}
