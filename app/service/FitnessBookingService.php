<?php
declare (strict_types = 1);

namespace app\service;

use think\facade\Db;
use think\facade\Log;

/**
 * 全民健身 - 预约课程业务逻辑
 *
 * 规则：
 *   1. 会员必须已绑定教练、课时余额大于 0，且只能预约其绑定教练的时间段；
 *   2. 时间段由管理员选择起止时间（年月日 + 时分，秒固定为 00），结束必须晚于开始；
 *   3. 同一教练的有效预约时间段不能重叠，事务内锁教练行后检查以防止并发重复；
 *   4. 不限制会员可约数量与提前天数，支持补录过去时间；仅校验同一天内结束晚于开始；
 *   5. 取消保留记录可查；已消课预约不可取消；预约创建仅校验余额不扣课时，取消未消课预约也不联动课时；
 *   6. 课程类型必须从该教练绑定门店的可用课程中选择，且会员在该教练名下该课程须有剩余次数；
 *      预约只校验不扣次数，消课时才扣，记录保存名称快照供消课与展示使用。
 */
class FitnessBookingService
{
    public const TABLE = 'fitness_booking';

    /** 规范化时间：Y-m-d H:i → Y-m-d H:i:00；非法返回 null */
    public static function normalizeTime(string $value): ?string
    {
        $value = trim($value);
        if (!preg_match('/^(\d{4}-\d{2}-\d{2}) (\d{1,2}):(\d{1,2})$/', $value, $m)) {
            return null;
        }
        $parts = explode('-', $m[1]);
        if (!checkdate((int) $parts[1], (int) $parts[2], (int) $parts[0])) {
            return null;
        }
        $hour   = (int) $m[2];
        $minute = (int) $m[3];
        if ($hour < 0 || $hour > 23 || $minute < 0 || $minute > 59) {
            return null;
        }
        return sprintf('%s %02d:%02d:00', $m[1], $hour, $minute);
    }

    /** 某教练某日期已被预约的时间段（Y-m-d H:i） */
    public static function bookedRanges(int $coachId, string $date): array
    {
        $rows = Db::name(self::TABLE)
            ->where('coach_id', $coachId)
            ->whereNull('delete_time')
            ->where('start_time', '<', $date . ' 23:59:59')
            ->where('end_time', '>', $date . ' 00:00:00')
            ->field('start_time, end_time')
            ->select()->toArray();

        $result = [];
        foreach ($rows as $row) {
            $result[] = [
                'start' => substr((string) $row['start_time'], 0, 16),
                'end'   => substr((string) $row['end_time'], 0, 16),
            ];
        }
        return $result;
    }

    /** 校验会员与该教练的绑定关系 */
    public static function checkBind(int $memberId, int $coachId): array
    {
        $member = Db::name('fitness_member')
            ->where('id', $memberId)->whereNull('delete_time')->find();
        if (!$member) {
            return ['ok' => false, 'msg' => '会员档案不存在'];
        }
        if ($coachId <= 0 || !\app\service\FitnessService::isMemberBoundToCoach($memberId, $coachId)) {
            return ['ok' => false, 'msg' => '该会员未绑定此教练，不能约课'];
        }
        $coach = Db::name('fitness_coach')
            ->where('id', $coachId)->whereNull('delete_time')->find();
        if (!$coach) {
            return ['ok' => false, 'msg' => '教练档案不存在'];
        }
        return ['ok' => true, 'msg' => '', 'store_id' => (int) $coach['store_id']];
    }

    /**
     * 新增预约
     *
     * @return array{ok:bool,msg:string,id?:int}
     */
    public static function create(int $memberId, int $coachId, string $start, string $end, string $remark = '', int $courseId = 0): array
    {
        $startTime = self::normalizeTime($start);
        $endTime   = self::normalizeTime($end);
        if ($startTime === null || $endTime === null) {
            return ['ok' => false, 'msg' => '时间格式不正确，请选择年月日和时分'];
        }
        if (strtotime($endTime) <= strtotime($startTime)) {
            return ['ok' => false, 'msg' => '结束时间必须晚于开始时间'];
        }
        if (substr($startTime, 0, 10) !== substr($endTime, 0, 10)) {
            return ['ok' => false, 'msg' => '预约时间段不能跨日，请在同一天内选择'];
        }
        $bind = self::checkBind($memberId, $coachId);
        if (!$bind['ok']) {
            return $bind;
        }
        $course = FitnessCourseService::snapshot($courseId, (int) $bind['store_id']);
        if (!$course) {
            return ['ok' => false, 'msg' => '请选择该教练绑定门店的课程类型'];
        }

        Db::startTrans();
        try {
            // 锁教练行，串行化同一教练的约课检查，避免并发下时间段重叠
            $coach = Db::name('fitness_coach')->where('id', $coachId)->lock(true)->find();
            if (!$coach || !empty($coach['delete_time'])) {
                Db::rollback();
                return ['ok' => false, 'msg' => '教练档案不存在'];
            }
            // 锁会员行，确保预约时课时余额充足（预约本身不扣课时）
            $member = Db::name('fitness_member')->where('id', $memberId)->whereNull('delete_time')->lock(true)->find();
            if (!$member || (int) $member['lesson_balance'] <= 0) {
                Db::rollback();
                return ['ok' => false, 'msg' => '该会员课时余额不足，无法预约，请先增加课时'];
            }
            // 自动绑定一条仍有可预约次数的绩效（已按次数扣除消课和有效预约）
            $performance = FitnessCourseService::allocatePerformance($memberId, $coachId, $courseId);
            if (!$performance) {
                Db::rollback();
                return ['ok' => false, 'msg' => '该会员在该教练名下暂无可预约的课程次数（现有绩效已全部预约或消课）'];
            }
            $overlap = Db::name(self::TABLE)
                ->where('coach_id', $coachId)
                ->whereNull('delete_time')
                ->where('start_time', '<', $endTime)
                ->where('end_time', '>', $startTime)
                ->find();
            if ($overlap) {
                Db::rollback();
                return ['ok' => false, 'msg' => '该时间段与已有预约重叠，请重新选择'];
            }

            $now = date('Y-m-d H:i:s');
            $id  = Db::name(self::TABLE)->insertGetId([
                'coach_id'    => $coachId,
                'member_id'   => $memberId,
                'course_id'      => $course['course_id'],
                'course_name'    => $course['course_name'],
                'performance_id' => $performance['id'],
                'start_time'  => $startTime,
                'end_time'    => $endTime,
                'remark'      => mb_substr(trim($remark), 0, 200),
                'create_time' => $now,
                'update_time' => $now,
                'delete_time' => null,
            ]);
            Db::commit();
        } catch (\Throwable $e) {
            Db::rollback();
            Log::error('预约创建失败：' . $e->getMessage());
            return ['ok' => false, 'msg' => '预约失败，请稍后重试'];
        }
        return ['ok' => true, 'msg' => '预约成功', 'id' => (int) $id];
    }

    /** 取消预约（软删除，记录保留可查，时间段立即释放；已消课预约不可取消） */
    public static function cancel(int $id): array
    {
        Db::startTrans();
        try {
            $row = Db::name(self::TABLE)->where('id', $id)->lock(true)->find();
            if (!$row) {
                Db::rollback();
                return ['ok' => false, 'msg' => '预约记录不存在'];
            }
            if (!empty($row['delete_time'])) {
                Db::rollback();
                return ['ok' => false, 'msg' => '该预约已取消'];
            }
            if (Db::name('fitness_lesson_consume')->where('booking_id', $id)->find()) {
                Db::rollback();
                return ['ok' => false, 'msg' => '该预约已消课，不能取消'];
            }
            Db::name(self::TABLE)->where('id', $id)->update([
                'delete_time' => date('Y-m-d H:i:s'),
                'update_time' => date('Y-m-d H:i:s'),
            ]);
            Db::commit();
        } catch (\Throwable $e) {
            Db::rollback();
            Log::error('取消预约失败：' . $e->getMessage());
            return ['ok' => false, 'msg' => '取消失败，请稍后重试'];
        }
        return ['ok' => true, 'msg' => '已取消预约'];
    }

    /** 会员或教练的预约列表（含已取消记录，支持分页） */
    public static function listBy(string $type, int $targetId, int $limit, int $page = 1): array
    {
        $query = Db::name(self::TABLE)->alias('b')
            ->field('b.*, m.name AS member_name, c.name AS coach_name, lc.id AS consume_id, '
                . 'COALESCE(p.store_id, lc.store_id) AS store_id, COALESCE(s.name, cs.name) AS store_name')
            ->join('fitness_member m', 'b.member_id = m.id', 'LEFT')
            ->join('fitness_coach c', 'b.coach_id = c.id', 'LEFT')
            ->join('fitness_lesson_consume lc', 'lc.booking_id = b.id', 'LEFT')
            ->join('fitness_performance p', 'b.performance_id = p.id', 'LEFT')
            ->join('fitness_store s', 'p.store_id = s.id', 'LEFT')
            ->join('fitness_store cs', 'lc.store_id = cs.id', 'LEFT');
        if ($type === 'coach') {
            $query->where('b.coach_id', $targetId);
        } else {
            $query->where('b.member_id', $targetId);
        }

        $total = (int) (clone $query)->count();
        $list = $query->orderRaw('IF(b.delete_time IS NULL, 0, 1) ASC')
            ->orderRaw('IF(b.delete_time IS NULL, UNIX_TIMESTAMP(b.start_time), -UNIX_TIMESTAMP(b.start_time)) ASC')
            ->order('b.id', 'desc')
            ->page(max(1, $page), $limit)
            ->select()->toArray();

        foreach ($list as &$item) {
            $item['cancelled']   = !empty($item['delete_time']);
            $item['consumed']    = !empty($item['consume_id']);
            $item['status_text'] = $item['cancelled'] ? '已取消' : ($item['consumed'] ? '已消课' : '已预约');
            $item['store_id']    = (int) ($item['store_id'] ?? 0);
            $item['store_name']  = (string) ($item['store_name'] ?? '');
            if (!empty($item['start_time'])) {
                $item['start_time'] = substr((string) $item['start_time'], 0, 16);
            }
            if (!empty($item['end_time'])) {
                $item['end_time'] = substr((string) $item['end_time'], 0, 16);
            }
            foreach (['create_time', 'update_time', 'delete_time'] as $field) {
                if (!empty($item[$field])) {
                    $item[$field] = substr((string) $item[$field], 0, 19);
                }
            }
        }
        unset($item);

        return ['list' => $list, 'total' => $total];
    }

    /** 教练全部预约记录（导出用，按时间远近排序） */
    public static function exportRows(int $coachId): array
    {
        $rows = Db::name(self::TABLE)->alias('b')
            ->field('b.*, m.name AS member_name, c.name AS coach_name, lc.id AS consume_id, lc.consume_date AS consume_date, '
                . 'COALESCE(p.store_id, lc.store_id) AS store_id, COALESCE(s.name, cs.name) AS store_name')
            ->join('fitness_member m', 'b.member_id = m.id', 'LEFT')
            ->join('fitness_coach c', 'b.coach_id = c.id', 'LEFT')
            ->join('fitness_lesson_consume lc', 'lc.booking_id = b.id', 'LEFT')
            ->join('fitness_performance p', 'b.performance_id = p.id', 'LEFT')
            ->join('fitness_store s', 'p.store_id = s.id', 'LEFT')
            ->join('fitness_store cs', 'lc.store_id = cs.id', 'LEFT')
            ->where('b.coach_id', $coachId)
            ->orderRaw('IF(b.delete_time IS NULL, 0, 1) ASC')
            ->orderRaw('IF(b.delete_time IS NULL, UNIX_TIMESTAMP(b.start_time), -UNIX_TIMESTAMP(b.start_time)) ASC')
            ->select()->toArray();

        foreach ($rows as &$row) {
            $row['cancelled'] = !empty($row['delete_time']);
            $row['consumed']  = !empty($row['consume_id']);
            $row['store_id']  = (int) ($row['store_id'] ?? 0);
            $row['store_name'] = (string) ($row['store_name'] ?? '');
            foreach (['start_time', 'end_time', 'consume_date'] as $field) {
                $row[$field] = !empty($row[$field]) ? substr((string) $row[$field], 0, 16) : '';
            }
            foreach (['create_time', 'update_time', 'delete_time'] as $field) {
                $row[$field] = !empty($row[$field]) ? substr((string) $row[$field], 0, 19) : '';
            }
        }
        unset($row);
        return $rows;
    }
}
