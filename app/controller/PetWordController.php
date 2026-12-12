<?php
declare (strict_types = 1);

namespace app\controller;

use app\BaseController;
use app\service\Context;
use think\facade\Db;

/**
 * 后台：桌面宠物词库
 *
 * 词库是桌宠「说句话」与自动说话的内容源：
 *   · pet_type 为空 → 全部模板通用；
 *   · pet_type 有值 → 只对同类桌宠生效（例如 xmas-tree）。
 * 前台取词走 PetController@phrases，按当前宠物的模板类型过滤。
 */
class PetWordController extends BaseController
{
    /** 单条词条长度上限，与表字段 varchar(255) 一致 */
    private const MAX_LEN = 255;

    /**
     * 列表筛选条件
     *
     * 导出已迁到分片任务（ExportRowProvider::petWordQuery），筛选字段保持一致；
     * 加/改筛选条件时两处一起改。
     */
    private function filterQuery()
    {
        $query = Db::name('pet_word')->whereNull('delete_time');

        $keyword = trim((string) $this->input('keyword', ''));
        if ($keyword !== '') {
            $query->where('content', 'like', '%' . $keyword . '%');
        }

        $petType = trim((string) $this->input('pet_type', ''));

        // 单独筛「全部通用」：pet_type 传 __all__，避免和「不筛选」混淆
        if ($petType === '__all__') {
            $query->where('pet_type', '');
        } elseif ($petType !== '') {
            $query->where('pet_type', $petType);
        }

        $status = $this->input('status', '');
        if ($status !== '' && $status !== null) {
            $query->where('status', (int) $status);
        }

        return $query;
    }

    /**
     * 词条列表（支持关键词 / 绑定类型 / 状态筛选）
     */
    public function index()
    {
        $this->checkPermission('pet.word.list');

        [$page, $limit] = $this->pageInfo();

        $query = $this->filterQuery();

        $total = (int) (clone $query)->count();
        $list  = $query->order('sort', 'desc')->order('id', 'desc')
            ->page($page, $limit)->select()->toArray();

        foreach ($list as &$item) {
            $item = self::format($item);
        }
        unset($item);

        return $this->success([
            'list'     => $list,
            'total'    => $total,
            'page'     => $page,
            'pageSize' => $limit,
        ]);
    }

    /**
     * 绑定类型下拉：模板库 / 现有宠物 / 已有词条里出现过的 pet_type（去重）
     *
     * 不看模板的删除状态：模板下架后，它对应的类型仍然可能挂着词条，
     * 下拉里要是没有这个值，编辑时就会把绑定关系弄丢。
     */
    public function types()
    {
        $this->checkPermission('pet.word.list');

        $types = [];

        $sources = [
            Db::name('pet_template')->where('pet_type', '<>', '')->distinct(true)->column('pet_type'),
            Db::name('pet')->where('pet_type', '<>', '')->distinct(true)->column('pet_type'),
            Db::name('pet_word')->where('pet_type', '<>', '')->whereNull('delete_time')->distinct(true)->column('pet_type'),
        ];

        foreach ($sources as $rows) {
            foreach ((array) $rows as $type) {
                $type = trim((string) $type);
                if ($type !== '') {
                    $types[] = $type;
                }
            }
        }

        $types = array_values(array_unique($types));
        sort($types);

        return $this->success(['list' => $types]);
    }

    /**
     * 新增词条
     */
    public function save()
    {
        $this->checkPermission('pet.word.create');

        $data    = $this->params();
        $content = mb_substr(trim((string) ($data['content'] ?? '')), 0, self::MAX_LEN);
        if ($content === '') {
            return $this->fail('词条内容不能为空');
        }

        $id = Db::name('pet_word')->insertGetId([
            'content'     => $content,
            'pet_type'    => mb_substr(trim((string) ($data['pet_type'] ?? '')), 0, 50),
            'sort'        => (int) ($data['sort'] ?? 0),
            'status'      => (int) ($data['status'] ?? 1) === 1 ? 1 : 0,
            'admin_id'    => (int) (Context::admin()['id'] ?? 0),
            'create_time' => date('Y-m-d H:i:s'),
            'update_time' => date('Y-m-d H:i:s'),
        ]);

        $this->log('pet-word', 'create', '新增词条 #' . $id);

        return $this->success(['id' => $id], '已添加');
    }

    /**
     * 编辑词条
     */
    public function update($id = 0)
    {
        $this->checkPermission('pet.word.update');

        $id  = (int) ($id ?: $this->request->param('id'));
        $row = Db::name('pet_word')->where('id', $id)->whereNull('delete_time')->find();
        if (!$row) {
            return $this->fail('词条不存在', 404);
        }
        $row  = is_array($row) ? $row : $row->toArray();
        $data = $this->params();
        $this->checkFieldChange($data, $row, 'status', 'pet.word.status', '词条状态');

        $update = ['update_time' => date('Y-m-d H:i:s')];

        if (array_key_exists('content', $data)) {
            $content = mb_substr(trim((string) $data['content']), 0, self::MAX_LEN);
            if ($content === '') {
                return $this->fail('词条内容不能为空');
            }
            $update['content'] = $content;
        }
        if (array_key_exists('pet_type', $data)) {
            $update['pet_type'] = mb_substr(trim((string) $data['pet_type']), 0, 50);
        }
        if (array_key_exists('sort', $data)) {
            $update['sort'] = (int) $data['sort'];
        }
        if (array_key_exists('status', $data)) {
            $update['status'] = (int) $data['status'] === 1 ? 1 : 0;
        }

        Db::name('pet_word')->where('id', $id)->update($update);
        $this->log('pet-word', 'update', '编辑词条 #' . $id);

        return $this->success(null, '已保存');
    }

    /**
     * 启停词条：停用后不再被桌宠取到
     */
    public function status($id = 0)
    {
        $this->checkPermission('pet.word.status');

        $id     = (int) ($id ?: $this->request->param('id'));
        $status = (int) $this->input('status', 0) === 1 ? 1 : 0;

        Db::name('pet_word')->where('id', $id)->update([
            'status'      => $status,
            'update_time' => date('Y-m-d H:i:s'),
        ]);
        $this->log('pet-word', 'status', ($status ? '启用' : '停用') . '词条 #' . $id);

        return $this->success(null, $status ? '已启用' : '已停用');
    }

    /**
     * 删除词条（软删，便于追溯）
     */
    public function delete($id = 0)
    {
        $this->checkPermission('pet.word.delete');

        $id  = (int) ($id ?: $this->request->param('id'));
        $row = Db::name('pet_word')->where('id', $id)->whereNull('delete_time')->find();
        if (!$row) {
            return $this->fail('词条不存在', 404);
        }

        Db::name('pet_word')->where('id', $id)->update([
            'delete_time' => date('Y-m-d H:i:s'),
            'update_time' => date('Y-m-d H:i:s'),
        ]);
        $this->log('pet-word', 'delete', '删除词条 #' . $id);

        return $this->success(null, '词条已删除');
    }

    /**
     * 输出格式化：补状态文案，绑定类型空值显示「全部模板」
     */
    private static function format(array $row): array
    {
        $row['status_text'] = (int) ($row['status'] ?? 0) === 1 ? '启用' : '停用';
        $row['pet_type_text'] = (string) ($row['pet_type'] ?? '') === '' ? '全部模板' : (string) $row['pet_type'];
        return $row;
    }
}
