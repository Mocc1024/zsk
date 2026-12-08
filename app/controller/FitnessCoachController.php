<?php
declare (strict_types = 1);

namespace app\controller;

use app\BaseController;
use app\service\FitnessCourseService;
use app\service\FitnessExportService;
use app\service\FitnessService;
use think\facade\Db;
use think\facade\Log;

/**
 * 全民健身 - 教练管理
 *
 * 教练档案与 zsk_user 一对一：加入教练时新开前台账号（手机号=用户名，
 * 初始密码为系统随机生成并在创建响应中返回一次）；档案手机号可改，但不回写 zsk_user。
 */
class FitnessCoachController extends BaseController
{
    /** 列表（分页 + 搜索） */
    public function index()
    {
        $this->checkPermission('fitness.coach.list');

        [$page, $limit] = $this->pageInfo();
        $keyword = trim((string) $this->input('keyword', ''));
        $status  = (int) $this->input('status', 1);
        $storeId = (int) $this->input('store_id', 0);

        $query = Db::name('fitness_coach')->alias('c')
            ->field('c.*, s.name AS store_name')
            ->join('fitness_store s', 'c.store_id = s.id', 'LEFT')
            ->whereNull('c.delete_time');
        if ($keyword !== '') {
            $query->where('c.name|c.mobile', 'like', '%' . $keyword . '%');
        }
        if ($storeId > 0) {
            $query->where('c.store_id', $storeId);
        }
        if (in_array($status, [1, 2], true)) {
            $query->where('c.status', $status);
        }

        $total = (int) (clone $query)->count();
        $list  = $query->order('c.id', 'desc')->page($page, $limit)->select()->toArray();

        $coachIds = array_column($list, 'id');
        $lessonMap = [];
        $doneMap   = [];
        if ($coachIds) {
            $studentRows = Db::name('fitness_member_coach')->alias('mc')
                ->join('fitness_member m', 'mc.member_id = m.id', 'LEFT')
                ->whereIn('mc.coach_id', $coachIds)->whereNull('m.delete_time')
                ->field('mc.coach_id, COUNT(*) AS student_count')
                ->group('mc.coach_id')
                ->select()->toArray();
            foreach ($studentRows as $row) {
                $lessonMap[(int) $row['coach_id']] = [
                    'student_count' => (int) $row['student_count'],
                    'balance'       => 0,
                ];
            }

            // 剩余课时 = 该教练绩效记录新增课时 - 该教练约课消课课时（冲销负数已计入绩效）
            $givenMap = [];
            $perfRows = Db::name('fitness_performance')->alias('p')
                ->join('fitness_member m', 'p.member_id = m.id', 'LEFT')
                ->whereIn('p.coach_id', $coachIds)
                ->whereNull('m.delete_time')
                ->field('p.coach_id, SUM(p.lessons) AS lessons')
                ->group('p.coach_id')
                ->select()->toArray();
            foreach ($perfRows as $row) {
                $givenMap[(int) $row['coach_id']] = (int) $row['lessons'];
            }

            // 已上课时：直接按消课记录统计，归属取预约记录中的教练，不按当前绑定关系分摊
            $doneRows = Db::name('fitness_lesson_consume')->alias('c')
                ->join('fitness_booking b', 'c.booking_id = b.id')
                ->whereIn('b.coach_id', $coachIds)
                ->field('b.coach_id, SUM(c.lessons) AS lessons_total')
                ->group('b.coach_id')
                ->select()->toArray();
            foreach ($doneRows as $row) {
                $doneMap[(int) $row['coach_id']] = (int) $row['lessons_total'];
            }

            // 剩余课时与已上课时同源：绩效新增课时 - 消课课时
            foreach ($lessonMap as $cid => &$info) {
                $given = $givenMap[$cid] ?? 0;
                $used  = $doneMap[$cid] ?? 0;
                $info['balance'] = max(0, $given - $used);
            }
            unset($info);
        }
        foreach ($list as &$item) {
            $cid = (int) $item['id'];
            $item['student_count']   = $lessonMap[$cid]['student_count'] ?? 0;
            $item['lesson_pending']  = $lessonMap[$cid]['balance'] ?? 0;
            $item['lesson_done']     = $doneMap[$cid] ?? 0;
            $item['certificates']    = json_decode((string) $item['certificates'], true) ?: [];
            $item['status_text']     = (int) $item['status'] === FitnessService::COACH_ACTIVE ? '在职' : '离职';
        }
        unset($item);

        return $this->success([
            'list' => $list, 'total' => $total, 'page' => $page, 'pageSize' => $limit,
        ]);
    }

    /** 在职教练下拉选项 */
    public function options()
    {
        $this->checkPermission('fitness.coach.list');
        $list = Db::name('fitness_coach')
            ->whereNull('delete_time')->where('status', FitnessService::COACH_ACTIVE)
            ->field('id,name,store_id')->order('id', 'asc')->select()->toArray();
        return $this->success($list);
    }

    /** 教练课时明细：剩余课时 / 已上课时按课程类型拆分 */
    public function lessonDetail($id = 0)
    {
        $this->checkPermission('fitness.coach.list');

        $id = (int) ($id ?: $this->request->param('id'));
        if (!Db::name('fitness_coach')->where('id', $id)->whereNull('delete_time')->find()) {
            return $this->fail('教练不存在或已删除', 404);
        }
        return $this->success(FitnessCourseService::coachLessonDetail($id));
    }

    /** 详情 */
    public function read($id = 0)
    {
        $this->checkPermission('fitness.coach.list');
        $id  = (int) ($id ?: $this->request->param('id'));
        $row = Db::name('fitness_coach')->where('id', $id)->whereNull('delete_time')->find();
        if (!$row) {
            return $this->fail('教练不存在或已删除', 404);
        }
        $row['certificates'] = json_decode((string) $row['certificates'], true) ?: [];
        return $this->success($row);
    }

    /** 加入教练（同时创建 zsk_user 账号） */
    public function save()
    {
        $this->checkPermission('fitness.coach.create');

        $data   = $this->params();
        $mobile = trim((string) ($data['mobile'] ?? ''));
        $name   = trim((string) ($data['name'] ?? ''));

        $this->validate($data, [
            'name'   => 'require|max:50',
            'mobile' => 'require',
        ], [
            'name.require'   => '请输入教练姓名',
            'mobile.require' => '请输入手机号',
        ]);

        $check = FitnessService::checkMobileAvailable($mobile);
        if (!$check['ok']) {
            return $this->fail($check['msg']);
        }
        $birthDate = trim((string) ($data['birth_date'] ?? ''));
        if ($birthDate !== '' && !FitnessService::isValidDate($birthDate, 'Y-m-d')) {
            return $this->fail('出生日期格式不正确');
        }
        $storeId = (int) ($data['store_id'] ?? 0);
        if ($storeId <= 0 || !Db::name('fitness_store')->where('id', $storeId)->whereNull('delete_time')->find()) {
            return $this->fail('请选择有效门店');
        }

        Db::startTrans();
        try {
            $user = FitnessService::createFrontUser($mobile, $name, trim((string) ($data['avatar'] ?? '')));
            $id = Db::name('fitness_coach')->insertGetId([
                'user_id'      => $user['id'],
                'name'         => $name,
                'mobile'       => $mobile,
                'avatar'       => trim((string) ($data['avatar'] ?? '')),
                'birth_date'   => $birthDate !== '' ? $birthDate : null,
                'bio'          => trim((string) ($data['bio'] ?? '')),
                'certificates' => json_encode($this->cleanUrls($data['certificates'] ?? []), JSON_UNESCAPED_UNICODE),
                'store_id'     => $storeId,
                'status'       => FitnessService::COACH_ACTIVE,
                'create_time'  => date('Y-m-d H:i:s'),
                'update_time'  => date('Y-m-d H:i:s'),
            ]);
            Db::commit();
        } catch (\Throwable $e) {
            Db::rollback();
            Log::error('加入教练失败：' . $e->getMessage());
            if (FitnessService::isDuplicateKeyException($e)) {
                return $this->fail('该手机号已关联前台账号，不能重复创建档案');
            }
            return $this->fail('加入失败，请稍后重试');
        }

        $this->log('fitness.coach', 'create', '加入教练：' . $name);
        return $this->success(['id' => (int) $id, 'initial_password' => $user['password']], '已加入');
    }

    /** 编辑资料（手机号仅改档案，不回写 zsk_user） */
    public function update($id = 0)
    {
        $this->checkPermission('fitness.coach.update');

        $id   = (int) ($id ?: $this->request->param('id'));
        $data = $this->params();
        $row  = Db::name('fitness_coach')->where('id', $id)->whereNull('delete_time')->find();
        if (!$row) {
            return $this->fail('教练不存在或已删除', 404);
        }

        if (array_key_exists('mobile', $data)) {
            $mobile = trim((string) $data['mobile']);
            if (!preg_match('/^1\d{10}$/', $mobile)) {
                return $this->fail('请输入 11 位手机号');
            }
            if ($mobile !== (string) $row['mobile']) {
                $occupied = Db::name('fitness_coach')->where('mobile', $mobile)->where('id', '<>', $id)->whereNull('delete_time')->find()
                    ?: Db::name('fitness_member')->where('mobile', $mobile)->whereNull('delete_time')->find();
                if ($occupied) {
                    return $this->fail('该手机号已关联其他档案');
                }
            }
        }

        if (array_key_exists('birth_date', $data)) {
            $birthDate = trim((string) $data['birth_date']);
            if ($birthDate !== '' && !FitnessService::isValidDate($birthDate, 'Y-m-d')) {
                return $this->fail('出生日期格式不正确');
            }
        }

        if (array_key_exists('name', $data)) {
            $name = trim((string) $data['name']);
            if ($name === '' || mb_strlen($name) > 50) {
                return $this->fail('请输入教练姓名，最多 50 个字符');
            }
        }

        $storeChanged = false;
        if (array_key_exists('store_id', $data)) {
            $storeId = (int) $data['store_id'];
            if ($storeId <= 0 || !Db::name('fitness_store')->where('id', $storeId)->whereNull('delete_time')->find()) {
                return $this->fail('请选择有效门店');
            }
            $old = is_array($row) ? $row : $row->toArray();
            $this->checkFieldChange($data, $old, 'store_id', 'fitness.coach.bind-store', '绑定门店');
            $storeChanged = $storeId !== (int) $row['store_id'];
            if ($storeChanged) {
                $remaining = FitnessService::coachPerformanceRemaining($id);
                if ($remaining > 0) {
                    return $this->fail('该教练还有 ' . $remaining . ' 次绩效课时未上完，请先处理后再修改门店');
                }
            }
        }

        $payload = ['update_time' => date('Y-m-d H:i:s')];
        foreach (['name', 'mobile', 'avatar', 'birth_date', 'bio', 'store_id'] as $field) {
            if (array_key_exists($field, $data)) {
                if ($field === 'birth_date') {
                    $payload[$field] = (($birthDate ?? '') !== '' ? $birthDate : null);
                } elseif ($field === 'store_id') {
                    $payload[$field] = (int) $data[$field];
                } else {
                    $payload[$field] = trim((string) $data[$field]);
                }
            }
        }
        if (array_key_exists('certificates', $data)) {
            $payload['certificates'] = json_encode($this->cleanUrls($data['certificates']), JSON_UNESCAPED_UNICODE);
        }
        try {
            Db::name('fitness_coach')->where('id', $id)->update($payload);
        } catch (\Throwable $e) {
            Log::error('编辑教练失败：' . $e->getMessage());
            if (FitnessService::isDuplicateKeyException($e)) {
                return $this->fail('该手机号已关联其他档案');
            }
            return $this->fail('保存失败，请稍后重试');
        }

        if ($storeChanged) {
            $this->log('fitness.coach', 'bind-store', '编辑教练 #' . $id . ' 变更门店 #' . (int) $row['store_id'] . ' -> #' . (int) $data['store_id']);
        }
        $this->log('fitness.coach', 'update', '编辑教练 #' . $id);
        return $this->success(null, '保存成功');
    }

    /** 绑定学员（一个学员可同时绑定多个教练，允许选择已被其他教练绑定的学员） */
    public function bindStudents($id = 0)
    {
        $this->checkPermission('fitness.coach.bind-students');

        $id        = (int) ($id ?: $this->request->param('id'));
        $memberIds = $this->input('member_ids', []);
        if (!is_array($memberIds)) {
            return $this->fail('学员列表格式不正确');
        }
        $memberIds = array_values(array_unique(array_filter(array_map('intval', $memberIds))));
        $coach = Db::name('fitness_coach')->where('id', $id)->whereNull('delete_time')->find();
        if (!$coach) {
            return $this->fail('教练不存在或已删除', 404);
        }
        if ($memberIds) {
            $validRows = Db::name('fitness_member')->whereIn('id', $memberIds)->whereNull('delete_time')
                ->field('id,name,store_id')->select()->toArray();
            $validIds = array_map(static function ($row) { return (int) $row['id']; }, $validRows);
            $invalid = array_diff($memberIds, $validIds);
            if ($invalid) {
                return $this->fail('以下学员不存在或已禁用：' . implode('、', $invalid));
            }
        }

        $oldIds   = array_map('intval', Db::name('fitness_member_coach')->where('coach_id', $id)->column('member_id'));
        $removed  = array_values(array_diff($oldIds, $memberIds));
        $pairs = [];
        foreach ($removed as $memberId) {
            $pairs[] = ['member_id' => $memberId, 'coach_id' => $id];
        }
        $totals = FitnessCourseService::remainingTotals($pairs);
        $bookedIds = FitnessService::activeBookingMemberIds($id, $removed);
        $blockedIds = [];
        $blocked = [];
        foreach ($removed as $memberId) {
            if (($totals[$memberId . ':' . $id] ?? 0) <= 0 || in_array($memberId, $blockedIds, true)) {
                continue;
            }
            $blockedIds[] = $memberId;
            $name = Db::name('fitness_member')->where('id', $memberId)->value('name');
            $blocked[] = $name ?: ('学员 #' . $memberId);
        }
        foreach ($bookedIds as $memberId) {
            if (in_array($memberId, $blockedIds, true)) {
                continue;
            }
            $blockedIds[] = $memberId;
            $name = Db::name('fitness_member')->where('id', $memberId)->value('name');
            $blocked[] = $name ?: ('学员 #' . $memberId);
        }
        if ($blocked) {
            return $this->fail('以下学员在该教练名下还有未上完的课程或未消课预约，不能解绑：' . implode('、', $blocked));
        }

        Db::startTrans();
        try {
            FitnessService::replaceCoachMembers($id, $memberIds);
            $now = date('Y-m-d H:i:s');
            if ($memberIds) {
                Db::name('fitness_member')->whereIn('id', $memberIds)->where('coach_id', 0)
                    ->update(['coach_id' => $id, 'update_time' => $now]);
            }
            // 兼容旧字段：取消本教练绑定且无其他绑定时清空主教练ID
            $stillBound = Db::name('fitness_member_coach')->where('coach_id', $id)->column('member_id');
            $clear = Db::name('fitness_member')->where('coach_id', $id)->whereNull('delete_time');
            if ($stillBound) {
                $clear->whereNotIn('id', $stillBound);
            }
            $clear->update(['coach_id' => 0, 'update_time' => $now]);
            Db::commit();
        } catch (\Throwable $e) {
            Db::rollback();
            Log::error('教练绑定学员失败：' . $e->getMessage());
            return $this->fail('绑定失败，请稍后重试');
        }

        $this->log('fitness.coach', 'bind-students', '教练 #' . $id . ' 绑定 ' . count($memberIds) . ' 名学员');
        return $this->success(null, '绑定成功');
    }

    /** 可选学员列表（全部有效会员，标注已绑定的教练） */
    public function studentOptions()
    {
        $this->checkPermission('fitness.coach.bind-students');
        $keyword = trim((string) $this->input('keyword', ''));
        $boundCoachId = (int) $this->input('bound_coach_id', 0);
        $query = Db::name('fitness_member')->alias('m')
            ->whereNull('m.delete_time')
            ->field('m.id,m.name,m.mobile,m.store_id');
        if ($keyword !== '') {
            $query->where('m.name|m.mobile', 'like', '%' . $keyword . '%');
        }
        $list = $query->order('m.id', 'desc')->limit(200)->select()->toArray();

        // 已绑定学员必须全量带入，否则分页/搜索后保存会把未出现在列表里的绑定关系清掉
        if ($boundCoachId > 0) {
            $boundQuery = Db::name('fitness_member_coach')->alias('mc')
                ->join('fitness_member m', 'mc.member_id = m.id')
                ->where('mc.coach_id', $boundCoachId)->whereNull('m.delete_time')
                ->field('m.id,m.name,m.mobile,m.store_id');
            if ($keyword !== '') {
                $boundQuery->where('m.name|m.mobile', 'like', '%' . $keyword . '%');
            }
            $merged = [];
            foreach ($list as $row) {
                $merged[(int) $row['id']] = $row;
            }
            foreach ($boundQuery->order('m.id', 'desc')->select()->toArray() as $row) {
                $merged[(int) $row['id']] = $row;
            }
            $list = array_values($merged);
        }

        $coachMap = FitnessService::coachesOfMembers(array_column($list, 'id'));
        $pairs = [];
        foreach ($list as $row) {
            foreach ($coachMap[(int) $row['id']]['ids'] ?? [] as $coachId) {
                $pairs[] = ['member_id' => (int) $row['id'], 'coach_id' => (int) $coachId];
            }
        }
        $totals = FitnessCourseService::remainingTotals($pairs);
        foreach ($list as &$row) {
            $memberId = (int) $row['id'];
            $info = $coachMap[$memberId] ?? ['ids' => [], 'names' => []];
            $row['coach_ids']   = $info['ids'];
            $row['coach_names'] = $info['names'];
            $row['remaining_by_coach'] = [];
            foreach ($info['ids'] as $coachId) {
                $key = $memberId . ':' . (int) $coachId;
                $row['remaining_by_coach'][(int) $coachId] = $totals[$key] ?? 0;
            }
        }
        unset($row);
        return $this->success($list);
    }

    /** 本教练名下已绑定的学员（绩效弹框专用） */
    public function boundStudents($id = 0)
    {
        $this->checkPermission('fitness.coach.performance');
        $id = (int) ($id ?: $this->request->param('id'));
        $list = Db::name('fitness_member_coach')->alias('mc')
            ->join('fitness_member m', 'mc.member_id = m.id')
            ->where('mc.coach_id', $id)->whereNull('m.delete_time')
            ->field('m.id,m.name,m.mobile,m.store_id')->order('m.id', 'desc')->select()->toArray();
        return $this->success($list);
    }

    /** 绩效管理：新增一条绩效（单选学员） */
    public function performance($id = 0)
    {
        $this->checkPermission('fitness.coach.performance');

        $id   = (int) ($id ?: $this->request->param('id'));
        $data = $this->params();
        $coach = Db::name('fitness_coach')->where('id', $id)->whereNull('delete_time')->find();
        if (!$coach) {
            return $this->fail('教练不存在或已删除', 404);
        }
        if ((int) $coach['status'] !== FitnessService::COACH_ACTIVE) {
            return $this->fail('该教练已离职，不能再记录绩效');
        }

        $res = FitnessService::createPerformance([
            'coach_id'  => $id,
            'member_id' => (int) ($data['member_id'] ?? 0),
            'store_id'  => (int) $coach['store_id'],
            'course_id' => (int) ($data['course_id'] ?? 0),
            'perf_date' => trim((string) ($data['perf_date'] ?? '')),
            'amount'    => (float) ($data['amount'] ?? 0),
            'lessons'   => (int) ($data['lessons'] ?? 0),
        ]);
        if (!$res['ok']) {
            return $this->fail($res['msg']);
        }
        $this->log('fitness.coach', 'performance', '教练 #' . $id . ' 新增绩效 #' . $res['id']);
        return $this->success(['id' => $res['id']], '保存成功');
    }

    /** 绩效记录列表（含冲销） */
    public function performanceList($id = 0)
    {
        $this->checkPermission('fitness.coach.performance');

        [$page, $limit] = $this->pageInfo();
        $id = (int) ($id ?: $this->request->param('id'));

        $query = Db::name('fitness_performance')->alias('p')
            ->field('p.*, m.name AS member_name, s.name AS store_name')
            ->join('fitness_member m', 'p.member_id = m.id', 'LEFT')
            ->join('fitness_store s', 'p.store_id = s.id', 'LEFT')
            ->where('p.coach_id', $id);
        $total = (int) (clone $query)->count();
        $list  = $query->order('p.id', 'desc')->page($page, $limit)->select()->toArray();

        $ids = array_map('intval', array_column($list, 'id'));
        $reversalMap = [];
        if ($ids) {
            $reversalRows = Db::name('fitness_performance')
                ->whereIn('reverse_of', $ids)
                ->field('id, reverse_of')->select()->toArray();
            foreach ($reversalRows as $reversalRow) {
                $reversalMap[(int) $reversalRow['reverse_of']] = (int) $reversalRow['id'];
            }
        }
        foreach ($list as &$row) {
            $row['reversal_id'] = $reversalMap[(int) $row['id']] ?? 0;
            $row['is_reversed'] = $row['reversal_id'] > 0;
        }
        unset($row);

        return $this->success([
            'list' => $list, 'total' => $total, 'page' => $page, 'pageSize' => $limit,
        ]);
    }

    /** 冲销绩效记录 */
    public function performanceReverse()
    {
        $this->checkPermission('fitness.coach.performance');
        $id = (int) $this->input('id', 0);
        $res = FitnessService::reverseRecord(FitnessService::TABLE_PERF, $id);
        if (!$res['ok']) {
            return $this->fail($res['msg']);
        }
        $this->log('fitness.coach', 'performance-reverse', '冲销绩效 #' . $id);
        return $this->success(null, $res['msg']);
    }

    /** 离职（仅当名下有学员存在未上完课程时拒绝；其余学员随离职自动解绑） */
    public function resign($id = 0)
    {
        $this->checkPermission('fitness.coach.resign');

        $id = (int) ($id ?: $this->request->param('id'));
        $coach = Db::name('fitness_coach')->where('id', $id)->whereNull('delete_time')->find();
        if (!$coach) {
            return $this->fail('教练不存在或已删除', 404);
        }
        if ((int) $coach['status'] === FitnessService::COACH_LEFT) {
            return $this->fail('该教练已办理离职');
        }

        $check = FitnessService::checkResign($id);
        if (!$check['ok']) {
            return $this->fail($check['msg']);
        }

        Db::startTrans();
        try {
            Db::name('fitness_coach')->where('id', $id)->update([
                'status'      => FitnessService::COACH_LEFT,
                'leave_time'  => date('Y-m-d H:i:s'),
                'update_time' => date('Y-m-d H:i:s'),
            ]);
            Db::name('fitness_member_coach')->where('coach_id', $id)->delete();
            Db::name('fitness_member')->where('coach_id', $id)->whereNull('delete_time')
                ->update(['coach_id' => 0, 'update_time' => date('Y-m-d H:i:s')]);
            FitnessService::disableFrontUser((int) $coach['user_id']);
            Db::commit();
        } catch (\Throwable $e) {
            Db::rollback();
            Log::error('教练离职失败：' . $e->getMessage());
            return $this->fail('离职办理失败，请稍后重试');
        }

        $this->log('fitness.coach', 'resign', '教练离职 #' . $id . '：' . $coach['name']);
        return $this->success(null, '离职办理成功');
    }

    /** 复职（撤销离职，恢复在职状态与前台账号） */
    public function restore($id = 0)
    {
        $this->checkPermission('fitness.coach.resign');

        $id = (int) ($id ?: $this->request->param('id'));
        $coach = Db::name('fitness_coach')->where('id', $id)->whereNull('delete_time')->find();
        if (!$coach) {
            return $this->fail('教练不存在或已删除', 404);
        }
        if ((int) $coach['status'] !== FitnessService::COACH_LEFT) {
            return $this->fail('该教练未离职，无需恢复');
        }

        Db::startTrans();
        try {
            Db::name('fitness_coach')->where('id', $id)->update([
                'status'      => FitnessService::COACH_ACTIVE,
                'leave_time'  => null,
                'update_time' => date('Y-m-d H:i:s'),
            ]);
            FitnessService::enableFrontUser((int) $coach['user_id']);
            Db::commit();
        } catch (\Throwable $e) {
            Db::rollback();
            Log::error('教练复职失败：' . $e->getMessage());
            return $this->fail('恢复失败，请稍后重试');
        }

        $this->log('fitness.coach', 'restore', '教练复职 #' . $id . '：' . $coach['name']);
        return $this->success(null, '恢复成功');
    }

    /** 教练列表导出（按当前搜索条件导出全部） */
    public function export()
    {
        $this->checkPermission('fitness.coach.list');

        $keyword = trim((string) $this->input('keyword', ''));
        $status  = (int) $this->input('status', 1);
        $storeId = (int) $this->input('store_id', 0);

        $query = Db::name('fitness_coach')->alias('c')
            ->field('c.*, s.name AS store_name')
            ->join('fitness_store s', 'c.store_id = s.id', 'LEFT')
            ->whereNull('c.delete_time');
        if ($keyword !== '') {
            $query->where('c.name|c.mobile', 'like', '%' . $keyword . '%');
        }
        if ($storeId > 0) {
            $query->where('c.store_id', $storeId);
        }
        if (in_array($status, [1, 2], true)) {
            $query->where('c.status', $status);
        }

        $rows = $query->order('c.id', 'desc')->select()->toArray();
        $coachIds = array_column($rows, 'id');
        $studentNames = [];
        if ($coachIds) {
            $studentRows = Db::name('fitness_member_coach')->alias('mc')
                ->join('fitness_member m', 'mc.member_id = m.id', 'LEFT')
                ->whereIn('mc.coach_id', $coachIds)->whereNull('m.delete_time')
                ->field('mc.coach_id, m.name AS student_name')
                ->order('mc.coach_id ASC, mc.id ASC')
                ->select()->toArray();
            foreach ($studentRows as $row) {
                $name = trim((string) ($row['student_name'] ?? ''));
                if ($name === '') {
                    continue;
                }
                $studentNames[(int) $row['coach_id']][] = $name;
            }
        }

        $data = [];
        foreach ($rows as $row) {
            $data[] = [
                $row['id'],
                $row['name'] ?? '',
                $row['mobile'] ?? '',
                $row['store_name'] ?? '',
                (int) $row['status'] === FitnessService::COACH_ACTIVE ? '在职' : '离职',
                implode('、', $studentNames[$row['id']] ?? []) ?: '无',
                $row['birth_date'] ?? '',
                $row['create_time'] ?? '',
            ];
        }

        return $this->success(FitnessExportService::payload(
            '教练列表_' . date('Ymd_His') . '.csv',
            ['ID', '姓名', '手机号', '门店', '状态', '绑定学员', '出生日期', '创建时间'],
            $data
        ));
    }

    /** 绩效记录导出（CSV，Excel 可直接打开） */
    public function performanceExport($id = 0)
    {
        $this->checkPermission('fitness.coach.performance');

        $id = (int) ($id ?: $this->request->param('id'));

        $rows = Db::name('fitness_performance')->alias('p')
            ->field('p.*, m.name AS member_name, s.name AS store_name')
            ->join('fitness_member m', 'p.member_id = m.id', 'LEFT')
            ->join('fitness_store s', 'p.store_id = s.id', 'LEFT')
            ->where('p.coach_id', $id)
            ->order('p.id', 'desc')
            ->select()->toArray();

        // 消课次数：与门店绩效导出一致，按绩效唯一ID汇总；
        // 原按「会员 + 课程」汇总会把同一数值赋给多条绩效，导致重复计数。
        $ids = array_map('intval', array_column($rows, 'id'));
        $consumedMap = [];
        if ($ids) {
            $usedRows = Db::name('fitness_lesson_consume')
                ->whereIn('performance_id', $ids)
                ->field('performance_id, SUM(lessons) AS total')
                ->group('performance_id')->select()->toArray();
            foreach ($usedRows as $row) {
                $consumedMap[(int) $row['performance_id']] = (int) $row['total'];
            }
        }
        $reversalMap = [];
        if ($ids) {
            $reversalRows = Db::name('fitness_performance')
                ->whereIn('reverse_of', $ids)
                ->field('id, reverse_of')->select()->toArray();
            foreach ($reversalRows as $row) {
                $reversalMap[(int) $row['reverse_of']] = true;
            }
        }

        $data = [];
        foreach ($rows as $row) {
            $recordId = (int) $row['id'];
            $isReversal = (int) ($row['reverse_of'] ?? 0) > 0 || (float) ($row['amount'] ?? 0) < 0;
            $status = $isReversal ? '冲销记录' : (isset($reversalMap[$recordId]) ? '已冲销' : '有效');
            $data[] = [
                $row['id'],
                $row['member_name'] ?? '',
                $row['store_name'] ?? '',
                ($row['course_name'] ?? '') ?: '-',
                $row['perf_date'] ?? '',
                $row['amount'] ?? 0,
                $row['lessons'] ?? 0,
                $consumedMap[$recordId] ?? 0,
                $status,
                $row['create_time'] ?? '',
            ];
        }

        return $this->success(FitnessExportService::payload(
            '绩效记录_' . $id . '_' . date('Ymd_His') . '.csv',
            ['记录ID', '会员', '门店', '课程类型', '绩效日期', '金额(元)', '课时(次)', '消课(次)', '状态', '录入时间'],
            $data
        ));
    }

    /** 清洗证书照片 URL 列表 */
    private function cleanUrls($urls): array
    {
        if (!is_array($urls)) {
            return [];
        }
        return array_values(array_filter(array_map(function ($u) {
            $u = trim((string) $u);
            return $u !== '' ? $u : null;
        }, $urls)));
    }
}
