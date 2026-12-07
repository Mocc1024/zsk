<?php
declare (strict_types = 1);

namespace app\controller;

use app\BaseController;
use app\service\FitnessCourseService;
use app\service\FitnessService;
use think\facade\Db;
use think\facade\Log;

/**
 * 全民健身 - 门店课程类型管理（在门店管理弹窗内维护）
 */
class FitnessCourseController extends BaseController
{
    /**
     * 课程下拉：绩效 / 预约按门店取，业务管理员只需登录
     * 预约场景传 member_id + coach_id 时，附带该会员在该教练名下的课程剩余次数
     */
    public function options()
    {
        $this->checkPermission('fitness.course.view');

        $storeId  = (int) $this->input('store_id', 0);
        $memberId = (int) $this->input('member_id', 0);
        $coachId  = (int) $this->input('coach_id', 0);
        if ($storeId <= 0) {
            return $this->fail('请选择门店');
        }

        $rows = FitnessCourseService::options($storeId);
        if ($memberId > 0 && $coachId > 0) {
            $remaining = FitnessCourseService::remainingMap($memberId, $coachId);
            foreach ($rows as &$row) {
                $row['remaining'] = $remaining[(int) $row['id']] ?? 0;
            }
            unset($row);
        }
        return $this->success($rows);
    }

    /** 新增课程类型 */
    public function save()
    {
        $this->checkPermission('fitness.store.course');

        $data = $this->params();
        $this->validate($data, [
            'store_id' => 'require|integer|gt:0',
            'name'     => 'require|max:100',
        ], [
            'store_id.require' => '缺少门店ID', 'store_id.gt' => '缺少门店ID',
            'name.require' => '请输入课程名称', 'name.max' => '课程名称不能超过 100 字',
        ]);

        $storeId = (int) $data['store_id'];
        if ($err = $this->checkStore($storeId)) {
            return $this->fail($err, 404);
        }
        $name = trim((string) $data['name']);
        if ($name === '') {
            return $this->fail('请输入课程名称');
        }
        if ($err = $this->checkDuplicate($storeId, $name)) {
            return $this->fail($err);
        }

        try {
            $id = Db::name(FitnessCourseService::TABLE)->insertGetId([
                'store_id'    => $storeId,
                'name'        => $name,
                'sort'        => (int) ($data['sort'] ?? 0),
                'create_time' => date('Y-m-d H:i:s'),
                'update_time' => date('Y-m-d H:i:s'),
            ]);
        } catch (\Throwable $e) {
            Log::error('新增课程类型失败：' . $e->getMessage());
            if (FitnessService::isDuplicateKeyException($e)) {
                return $this->fail('该门店已存在同名课程类型');
            }
            return $this->fail('新增失败，请稍后重试');
        }

        $this->log('fitness.course', 'create', '新增课程类型 #' . $id . '：' . $name);
        return $this->success(['id' => (int) $id], '新增成功');
    }

    /** 编辑课程类型（仅改名称） */
    public function update($id = 0)
    {
        $this->checkPermission('fitness.store.course');

        $id   = (int) ($id ?: $this->request->param('id'));
        $data = $this->params();
        $this->validate($data, ['name' => 'require|max:100'], [
            'name.require' => '请输入课程名称', 'name.max' => '课程名称不能超过 100 字',
        ]);

        $row = Db::name(FitnessCourseService::TABLE)->where('id', $id)->whereNull('delete_time')->find();
        if (!$row) {
            return $this->fail('课程类型不存在或已删除', 404);
        }
        $name = trim((string) $data['name']);
        if ($name === '') {
            return $this->fail('请输入课程名称');
        }
        if ($err = $this->checkDuplicate((int) $row['store_id'], $name, $id)) {
            return $this->fail($err);
        }

        try {
            Db::name(FitnessCourseService::TABLE)->where('id', $id)->update([
                'name'        => $name,
                'update_time' => date('Y-m-d H:i:s'),
            ]);
        } catch (\Throwable $e) {
            Log::error('编辑课程类型失败：' . $e->getMessage());
            if (FitnessService::isDuplicateKeyException($e)) {
                return $this->fail('该门店已存在同名课程类型');
            }
            return $this->fail('保存失败，请稍后重试');
        }

        $this->log('fitness.course', 'update', '编辑课程类型 #' . $id . '：' . $name);
        return $this->success(null, '保存成功');
    }

    /** 删除课程类型（软删，历史业务记录保留名称快照） */
    public function delete($id = 0)
    {
        $this->checkPermission('fitness.store.course');

        $id  = (int) ($id ?: $this->request->param('id'));
        $row = Db::name(FitnessCourseService::TABLE)->where('id', $id)->whereNull('delete_time')->find();
        if (!$row) {
            return $this->fail('课程类型不存在或已删除', 404);
        }
        $used = (int) Db::name('fitness_performance')->where('course_id', $id)->count();
        if ($used > 0) {
            return $this->fail('该课程类型已有绩效记录，不能删除');
        }

        Db::name(FitnessCourseService::TABLE)->where('id', $id)->update([
            'delete_time' => date('Y-m-d H:i:s'),
        ]);

        $this->log('fitness.course', 'delete', '删除课程类型 #' . $id . '：' . $row['name']);
        return $this->success(null, '删除成功');
    }

    /** @return string 错误信息，空字符串表示通过 */
    private function checkStore(int $storeId): string
    {
        $exists = Db::name('fitness_store')->where('id', $storeId)->whereNull('delete_time')->find();
        return $exists ? '' : '门店不存在或已禁用';
    }

    /** @return string 错误信息，空字符串表示通过 */
    private function checkDuplicate(int $storeId, string $name, int $exceptId = 0): string
    {
        $query = Db::name(FitnessCourseService::TABLE)
            ->where('store_id', $storeId)->where('name', $name)->whereNull('delete_time');
        if ($exceptId > 0) {
            $query->where('id', '<>', $exceptId);
        }
        return $query->find() ? '该门店已存在同名课程类型' : '';
    }
}
