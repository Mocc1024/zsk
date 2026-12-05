<?php
declare (strict_types = 1);

namespace app\service;

use think\facade\Db;

/**
 * 全民健身 - 门店课程类型
 *
 * 课程类型按门店隔离；绩效 / 预约 / 消课记录只保存 {course_id, course_name} 快照，
 * 管理端删除课程类型后历史名称仍可追溯。
 */
class FitnessCourseService
{
    public const TABLE = 'fitness_course_type';

    /** 某门店可用的课程类型下拉 */
    public static function options(int $storeId): array
    {
        if ($storeId <= 0) {
            return [];
        }
        return Db::name(self::TABLE)
            ->where('store_id', $storeId)
            ->whereNull('delete_time')
            ->field('id, store_id, name, sort')
            ->order('sort', 'desc')->order('id', 'asc')
            ->select()->toArray();
    }

    /**
     * 某会员在某教练名下各课程的剩余次数
     *
     * 有效绩效课时（含冲销负数行） - 已消课次数；历史无 course_id 的记录不计入。
     * 消课通过 booking.coach_id 归属到教练，确保按「教练 + 课程」口径一致。
     *
     * @return array<int, int> course_id => remaining
     */
    public static function remainingMap(int $memberId, int $coachId): array
    {
        if ($memberId <= 0 || $coachId <= 0) {
            return [];
        }

        $added = Db::name('fitness_performance')->alias('p')
            ->where('p.member_id', $memberId)
            ->where('p.coach_id', $coachId)
            ->where('p.course_id', '>', 0)
            ->field('p.course_id, SUM(p.lessons) AS total')
            ->group('p.course_id')
            ->select()->toArray();

        $used = Db::name('fitness_lesson_consume')->alias('lc')
            ->join('fitness_booking b', 'lc.booking_id = b.id')
            ->where('lc.member_id', $memberId)
            ->where('b.coach_id', $coachId)
            ->where('lc.course_id', '>', 0)
            ->field('lc.course_id, SUM(lc.lessons) AS total')
            ->group('lc.course_id')
            ->select()->toArray();

        $map = [];
        foreach ($added as $row) {
            $map[(int) $row['course_id']] = (int) $row['total'];
        }
        foreach ($used as $row) {
            $courseId = (int) $row['course_id'];
            $map[$courseId] = ($map[$courseId] ?? 0) - (int) $row['total'];
        }
        foreach ($map as $courseId => $remaining) {
            $map[$courseId] = max(0, $remaining);
        }
        return $map;
    }

    /** 某会员在某教练名下指定课程的剩余次数 */
    public static function remaining(int $memberId, int $coachId, int $courseId): int
    {
        if ($courseId <= 0) {
            return 0;
        }
        return self::remainingMap($memberId, $coachId)[$courseId] ?? 0;
    }

    /** 某会员在某教练名下所有课程的剩余次数合计 */
    public static function remainingTotal(int $memberId, int $coachId): int
    {
        return array_sum(self::remainingMap($memberId, $coachId));
    }

    /**
     * 预约时自动分配一条可用绩效记录（最早创建、未被预约/消课占用、仍有剩余课时）
     *
     * @return array{id:int,remaining:int}|null
     */
    public static function allocatePerformance(int $memberId, int $coachId, int $courseId): ?array
    {
        if ($memberId <= 0 || $coachId <= 0 || $courseId <= 0) {
            return null;
        }

        $rows = Db::name('fitness_performance')->alias('p')
            ->where('p.member_id', $memberId)
            ->where('p.coach_id', $coachId)
            ->where('p.course_id', $courseId)
            ->where('p.reverse_of', 0)
            ->where('p.amount', '>=', 0)
            ->field('p.id, p.lessons')
            ->order('p.id', 'asc')
            ->select()->toArray();
        if (!$rows) {
            return null;
        }

        $ids = array_map(static function ($row) { return (int) $row['id']; }, $rows);
        $reversedIds = array_map('intval', Db::name('fitness_performance')
            ->whereIn('reverse_of', $ids)->column('reverse_of'));
        $bookedIds = array_map('intval', Db::name('fitness_booking')
            ->whereIn('performance_id', $ids)->whereNull('delete_time')->column('performance_id'));
        $usedRows = Db::name('fitness_lesson_consume')
            ->whereIn('performance_id', $ids)
            ->field('performance_id, SUM(lessons) AS total')
            ->group('performance_id')->select()->toArray();
        $usedMap = [];
        foreach ($usedRows as $row) {
            $usedMap[(int) $row['performance_id']] = (int) $row['total'];
        }

        $reversed = array_flip($reversedIds);
        $booked   = array_flip($bookedIds);
        foreach ($rows as $row) {
            $id = (int) $row['id'];
            if (isset($reversed[$id]) || isset($booked[$id])) {
                continue;
            }
            $remaining = (int) $row['lessons'] - ($usedMap[$id] ?? 0);
            if ($remaining > 0) {
                return ['id' => $id, 'remaining' => $remaining];
            }
        }
        return null;
    }

    /**
     * 批量取多组「会员 + 教练」的课程剩余合计
     *
     * @param array<int, array{member_id:int, coach_id:int}> $pairs
     * @return array<string, int> "memberId:coachId" => remaining
     */
    public static function remainingTotals(array $pairs): array
    {
        $memberIds = [];
        foreach ($pairs as $pair) {
            $memberIds[(int) ($pair['member_id'] ?? 0)] = true;
        }
        $memberIds = array_keys(array_filter($memberIds));
        if (!$memberIds) {
            return [];
        }

        $added = Db::name('fitness_performance')->alias('p')
            ->whereIn('p.member_id', $memberIds)
            ->where('p.course_id', '>', 0)
            ->field('p.member_id, p.coach_id, SUM(p.lessons) AS total')
            ->group('p.member_id, p.coach_id')
            ->select()->toArray();

        $used = Db::name('fitness_lesson_consume')->alias('lc')
            ->join('fitness_booking b', 'lc.booking_id = b.id')
            ->whereIn('lc.member_id', $memberIds)
            ->where('lc.course_id', '>', 0)
            ->field('lc.member_id, b.coach_id, SUM(lc.lessons) AS total')
            ->group('lc.member_id, b.coach_id')
            ->select()->toArray();

        $map = [];
        foreach ($added as $row) {
            $key = (int) $row['member_id'] . ':' . (int) $row['coach_id'];
            $map[$key] = ($map[$key] ?? 0) + (int) $row['total'];
        }
        foreach ($used as $row) {
            $key = (int) $row['member_id'] . ':' . (int) $row['coach_id'];
            $map[$key] = ($map[$key] ?? 0) - (int) $row['total'];
        }
        foreach ($map as $key => $remaining) {
            $map[$key] = max(0, $remaining);
        }
        return $map;
    }

    /**
     * 教练课时明细：按课程类型拆分「已上」和「剩余」
     *
     * 已上 = 消课记录（归属取 booking.coach_id）
     * 剩余 = 该教练绩效课时 - 该教练消课课时
     *
     * @return array{done:array,remaining:array}
     */
    public static function coachLessonDetail(int $coachId): array
    {
        if ($coachId <= 0) {
            return ['done' => [], 'remaining' => []];
        }

        $added = Db::name('fitness_performance')->alias('p')
            ->where('p.coach_id', $coachId)
            ->where('p.course_id', '>', 0)
            ->field('p.course_id, MAX(p.course_name) AS course_name, SUM(p.lessons) AS total')
            ->group('p.course_id')
            ->select()->toArray();

        $used = Db::name('fitness_lesson_consume')->alias('c')
            ->join('fitness_booking b', 'c.booking_id = b.id')
            ->where('b.coach_id', $coachId)
            ->where('c.course_id', '>', 0)
            ->field('c.course_id, MAX(c.course_name) AS course_name, SUM(c.lessons) AS total')
            ->group('c.course_id')
            ->select()->toArray();

        $doneMap = [];
        foreach ($used as $row) {
            $courseId = (int) $row['course_id'];
            $doneMap[$courseId] = [
                'course_id'   => $courseId,
                'course_name' => self::courseNameById($courseId, (string) ($row['course_name'] ?? '')),
                'count'       => (int) $row['total'],
            ];
        }
        $remainingMap = [];
        foreach ($added as $row) {
            $courseId = (int) $row['course_id'];
            $remaining = (int) $row['total'] - (int) ($doneMap[$courseId]['count'] ?? 0);
            if ($remaining <= 0) {
                continue;
            }
            $remainingMap[$courseId] = [
                'course_id'   => $courseId,
                'course_name' => self::courseNameById($courseId, (string) ($row['course_name'] ?? '')),
                'count'       => $remaining,
            ];
        }

        $sort = static function ($a, $b) {
            return [$a['course_name'], $a['course_id']] <=> [$b['course_name'], $b['course_id']];
        };
        $done = array_values($doneMap);
        $remaining = array_values($remainingMap);
        usort($done, $sort);
        usort($remaining, $sort);
        return ['done' => $done, 'remaining' => $remaining];
    }

    private static function courseNameById(int $courseId, string $snapshot = ''): string
    {
        if ($snapshot !== '') {
            return $snapshot;
        }
        $name = Db::name(self::TABLE)->where('id', $courseId)->value('name');
        return $name ? (string) $name : '未命名课程';
    }

    /**
     * 会员课时余额明细（教练 + 课程类型维度，只返回剩余 > 0 的行）
     *
     * @return array{ok:bool,msg:string,rows:array,total:int,balance:int}
     */
    public static function memberLessonDetail(int $memberId): array
    {
        $member = Db::name('fitness_member')->where('id', $memberId)
            ->field('id,name,lesson_balance')->find();
        if (!$member) {
            return ['ok' => false, 'msg' => '会员不存在', 'rows' => [], 'total' => 0, 'balance' => 0];
        }

        $coaches = Db::name('fitness_member_coach')->alias('mc')
            ->join('fitness_coach c', 'mc.coach_id = c.id', 'LEFT')
            ->where('mc.member_id', $memberId)
            ->field('c.id, c.name')
            ->select()->toArray();

        $rows = [];
        foreach ($coaches as $coach) {
            $coachId = (int) $coach['id'];
            foreach (self::remainingMap($memberId, $coachId) as $courseId => $remaining) {
                if ($remaining <= 0) {
                    continue;
                }
                $rows[] = [
                    'coach_id'    => $coachId,
                    'coach_name'  => (string) ($coach['name'] ?? ''),
                    'course_id'   => (int) $courseId,
                    'course_name' => self::courseName($memberId, $coachId, (int) $courseId),
                    'remaining'   => (int) $remaining,
                ];
            }
        }
        usort($rows, static function ($a, $b) {
            return [$a['coach_name'], $a['course_name'], $a['coach_id'], $a['course_id']]
                <=> [$b['coach_name'], $b['course_name'], $b['coach_id'], $b['course_id']];
        });

        return [
            'ok'      => true,
            'msg'     => '',
            'rows'    => $rows,
            'total'   => array_sum(array_column($rows, 'remaining')),
            'balance' => (int) $member['lesson_balance'],
        ];
    }

    /** 课程名称：优先用业务记录快照，课程类型已删除也能追溯 */
    private static function courseName(int $memberId, int $coachId, int $courseId): string
    {
        $snapshot = Db::name('fitness_performance')
            ->where('member_id', $memberId)->where('coach_id', $coachId)->where('course_id', $courseId)
            ->where('course_name', '<>', '')
            ->order('id', 'desc')->value('course_name');
        if ($snapshot) {
            return (string) $snapshot;
        }
        $name = Db::name(self::TABLE)->where('id', $courseId)->value('name');
        return $name ? (string) $name : '未命名课程';
    }

    /** 校验课程类型属于指定门店，返回业务记录所需快照 */
    public static function snapshot(int $courseId, int $storeId): ?array
    {
        if ($courseId <= 0 || $storeId <= 0) {
            return null;
        }
        $row = Db::name(self::TABLE)
            ->where('id', $courseId)->where('store_id', $storeId)->whereNull('delete_time')
            ->field('id, name')->find();
        if (!$row) {
            return null;
        }
        return [
            'course_id'   => (int) $row['id'],
            'course_name' => (string) $row['name'],
        ];
    }
}
