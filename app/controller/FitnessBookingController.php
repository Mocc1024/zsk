<?php
declare (strict_types = 1);

namespace app\controller;

use app\BaseController;
use app\service\FitnessBookingService;
use app\service\FitnessExportService;
use app\service\FitnessService;
use think\facade\Db;

/**
 * 全民健身 - 预约课程
 *
 * 后台管理员代会员/教练操作：会员选起止时间段预约绑定教练，教练查看与取消。
 * 前台自助端后续开发，本控制器只挂在 /api/fitness/* 的 admin 鉴权组内。
 */
class FitnessBookingController extends BaseController
{
    /** 某教练某日期已被预约的时间段 */
    public function times()
    {
        $this->checkPermission('fitness.booking.list');

        $coachId = (int) $this->input('coach_id', 0);
        $date    = trim((string) $this->input('date', ''));
        if ($coachId <= 0) {
            return $this->fail('请选择教练');
        }
        if (!FitnessService::isValidDate($date, 'Y-m-d')) {
            return $this->fail('请选择有效日期');
        }
        $coach = Db::name('fitness_coach')
            ->where('id', $coachId)->whereNull('delete_time')->find();
        if (!$coach) {
            return $this->fail('教练档案不存在');
        }

        return $this->success([
            'coach_name'    => $coach['name'],
            'date'          => $date,
            'booked_ranges' => FitnessBookingService::bookedRanges($coachId, $date),
        ]);
    }

    /** 新增预约（起止时间段） */
    public function create()
    {
        $this->checkPermission('fitness.booking.create');

        $memberId  = (int) $this->input('member_id', 0);
        $coachId   = (int) $this->input('coach_id', 0);
        $startTime = trim((string) $this->input('start_time', ''));
        $endTime   = trim((string) $this->input('end_time', ''));
        $remark    = trim((string) $this->input('remark', ''));
        $courseId  = (int) $this->input('course_id', 0);

        $result = FitnessBookingService::create($memberId, $coachId, $startTime, $endTime, $remark, $courseId);
        if (!$result['ok']) {
            return $this->fail($result['msg']);
        }
        return $this->success(['id' => $result['id']], $result['msg']);
    }

    /** 会员的预约记录（含已取消） */
    public function listByMember()
    {
        $this->checkPermission('fitness.booking.list');
        $memberId = (int) $this->input('member_id', 0);
        [$page, $limit] = $this->pageInfo();
        if ($memberId <= 0) {
            return $this->fail('缺少会员ID');
        }
        return $this->success(FitnessBookingService::listBy('member', $memberId, $limit, $page));
    }

    /** 教练的预约记录（含已取消） */
    public function listByCoach()
    {
        $this->checkPermission('fitness.booking.list');
        $coachId = (int) $this->input('coach_id', 0);
        [$page, $limit] = $this->pageInfo();
        if ($coachId <= 0) {
            return $this->fail('缺少教练ID');
        }
        return $this->success(FitnessBookingService::listBy('coach', $coachId, $limit, $page));
    }

    /** 取消预约（保留记录） */
    public function cancel()
    {
        $this->checkPermission('fitness.booking.cancel');
        $id = (int) $this->input('id', 0);
        if ($id <= 0) {
            return $this->fail('缺少预约记录ID');
        }
        $result = FitnessBookingService::cancel($id);
        if (!$result['ok']) {
            return $this->fail($result['msg']);
        }
        return $this->success(null, $result['msg']);
    }

    /** 导出教练的约课记录 */
    public function export()
    {
        $this->checkPermission('fitness.booking.list');
        $coachId = (int) $this->input('coach_id', 0);
        if ($coachId <= 0) {
            return $this->fail('缺少教练ID');
        }

        $data = [];
        foreach (FitnessBookingService::exportRows($coachId) as $row) {
            $data[] = [
                $row['id'],
                $row['member_name'] ?? '',
                ($row['store_name'] ?? '') ?: '-',
                ($row['course_name'] ?? '') ?: '-',
                $row['start_time'] ?? '',
                $row['end_time'] ?? '',
                $row['cancelled'] ? '已取消' : ($row['consumed'] ? '已消课' : '已预约'),
                $row['consume_date'] ?? '',
                $row['remark'] ?? '',
                $row['create_time'] ?? '',
                $row['cancelled'] ? ($row['delete_time'] ?? '') : '',
            ];
        }

        return $this->success(FitnessExportService::payload(
            '约课记录_' . $coachId . '_' . date('Ymd_His') . '.csv',
            ['记录ID', '会员', '门店', '课程类型', '开始时间', '结束时间', '状态', '消课时间', '备注', '预约时间', '取消时间'],
            $data
        ));
    }
}
