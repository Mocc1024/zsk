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
     * 预约时自动分配一条仍有可预约次数的绩效记录。
     * 可预约次数 = 绩效总次数 - 已消课次数 - 未消课有效预约次数。
     * 按最早创建优先，避免同一条 10 次课绩效被 1 次预约占用后整条失效。
     *
     * @return array{id:int,remaining:int}|null
     */
    public static function allocatePerformance(int $memberId, int $coachId, int $courseId): ?array
    {
        if ($memberId <= 0 || $coachId <= 0 || $courseId <= 0) {
            return null;
        }

        // 行锁：预约创建在事务内调用，防止并发冲销在「检查可用」与「写入预约」之间插入冲销记录
        $rows = Db::name('fitness_performance')->alias('p')
            ->where('p.member_id', $memberId)
            ->where('p.coach_id', $coachId)
            ->where('p.course_id', $courseId)
            ->where('p.reverse_of', 0)
            ->where('p.amount', '>=', 0)
            ->field('p.id, p.lessons')
            ->order('p.id', 'asc')
            ->lock(true)
            ->select()->toArray();
        if (!$rows) {
            return null;
        }

        $ids = array_map(static function ($row) { return (int) $row['id']; }, $rows);
        $reversedIds = array_map('intval', Db::name('fitness_performance')
            ->whereIn('reverse_of', $ids)->column('reverse_of'));
        // 只统计「未消课的有效预约」占用的次数：通过 LEFT JOIN fitness_lesson_consume
        // 排除已消课预约，避免已消课次数被重复计算。
        $bookedRows = Db::name('fitness_booking')->alias('b')
            ->join('fitness_lesson_consume lc', 'lc.booking_id = b.id', 'LEFT')
            ->whereIn('b.performance_id', $ids)
            ->whereNull('b.delete_time')
            ->whereNull('lc.id')
            ->field('b.performance_id, COUNT(*) AS total')
            ->group('b.performance_id')
            ->select()->toArray();
        $bookedMap = [];
        foreach ($bookedRows as $row) {
            $bookedMap[(int) $row['performance_id']] = (int) $row['total'];
        }
        $usedRows = Db::name('fitness_lesson_consume')
            ->whereIn('performance_id', $ids)
            ->field('performance_id, SUM(lessons) AS total')
            ->group('performance_id')->select()->toArray();
        $usedMap = [];
        foreach ($usedRows as $row) {
            $usedMap[(int) $row['performance_id']] = (int) $row['total'];
        }

        $reversed = array_flip($reversedIds);
        foreach ($rows as $row) {
            $id = (int) $row['id'];
            if (isset($reversed[$id])) {
                continue;
            }
            $remaining = (int) $row['lessons'] - ($usedMap[$id] ?? 0) - ($bookedMap[$id] ?? 0);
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
     * 某会员在多个教练名下的课程剩余次数（批量版 remainingMap）
     *
     * @param int[] $coachIds
     * @return array<int,array<int,int>> coach_id => (course_id => remaining)
     */
    public static function remainingMapForCoaches(int $memberId, array $coachIds): array
    {
        $coachIds = array_values(array_unique(array_filter(array_map('intval', $coachIds))));
        if ($memberId <= 0 || !$coachIds) {
            return [];
        }

        $added = Db::name('fitness_performance')->alias('p')
            ->where('p.member_id', $memberId)
            ->whereIn('p.coach_id', $coachIds)
            ->where('p.course_id', '>', 0)
            ->field('p.coach_id, p.course_id, SUM(p.lessons) AS total')
            ->group('p.coach_id, p.course_id')
            ->select()->toArray();

        $used = Db::name('fitness_lesson_consume')->alias('lc')
            ->join('fitness_booking b', 'lc.booking_id = b.id')
            ->where('lc.member_id', $memberId)
            ->whereIn('b.coach_id', $coachIds)
            ->where('lc.course_id', '>', 0)
            ->field('b.coach_id, lc.course_id, SUM(lc.lessons) AS total')
            ->group('b.coach_id, lc.course_id')
            ->select()->toArray();

        $map = [];
        foreach ($added as $row) {
            $coach = (int) $row['coach_id'];
            $course = (int) $row['course_id'];
            $map[$coach][$course] = ($map[$coach][$course] ?? 0) + (int) $row['total'];
        }
        foreach ($used as $row) {
            $coach = (int) $row['coach_id'];
            $course = (int) $row['course_id'];
            $map[$coach][$course] = ($map[$coach][$course] ?? 0) - (int) $row['total'];
        }
        foreach ($map as $coach => $courses) {
            foreach ($courses as $course => $remaining) {
                $map[$coach][$course] = max(0, $remaining);
            }
        }
        return $map;
    }

    /** 某会员在多个教练名下的绩效总课时（含冲销负数），按教练 + 课程聚合 */
    private static function lessonTotalsForCoaches(int $memberId, array $coachIds): array
    {
        $coachIds = array_values(array_unique(array_filter(array_map('intval', $coachIds))));
        if ($memberId <= 0 || !$coachIds) {
            return [];
        }
        $rows = Db::name('fitness_performance')->alias('p')
            ->where('p.member_id', $memberId)
            ->whereIn('p.coach_id', $coachIds)
            ->where('p.course_id', '>', 0)
            ->field('p.coach_id, p.course_id, SUM(p.lessons) AS total')
            ->group('p.coach_id, p.course_id')
            ->select()->toArray();

        $map = [];
        foreach ($rows as $row) {
            $coach = (int) $row['coach_id'];
            $course = (int) $row['course_id'];
            $map[$coach][$course] = max(0, (int) $row['total']);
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

        // 课程类型名称只查一次；业务快照非空时优先用快照，空快照在此批量兜底
        $typeNames = self::courseNames(array_merge(array_column($used, 'course_id'), array_column($added, 'course_id')));

        $doneMap = [];
        foreach ($used as $row) {
            $courseId = (int) $row['course_id'];
            $snapshot = (string) ($row['course_name'] ?? '');
            $doneMap[$courseId] = [
                'course_id'   => $courseId,
                'course_name' => $snapshot !== '' ? $snapshot : ($typeNames[$courseId] ?? '未命名课程'),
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
            $snapshot = (string) ($row['course_name'] ?? '');
            $remainingMap[$courseId] = [
                'course_id'   => $courseId,
                'course_name' => $snapshot !== '' ? $snapshot : ($typeNames[$courseId] ?? '未命名课程'),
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

    /** 批量取课程类型名称：id => name，未找到的由调用方回退「未命名课程」 */
    private static function courseNames(array $courseIds): array
    {
        $ids = array_values(array_unique(array_filter(array_map('intval', $courseIds))));
        if (!$ids) {
            return [];
        }
        $rows = Db::name(self::TABLE)->whereIn('id', $ids)->field('id,name')->select()->toArray();
        $map = [];
        foreach ($rows as $row) {
            $map[(int) $row['id']] = (string) $row['name'];
        }
        return $map;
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
            ->join('fitness_store s', 'c.store_id = s.id', 'LEFT')
            ->where('mc.member_id', $memberId)
            ->field('c.id, c.name, c.store_id, s.name AS store_name')
            ->select()->toArray();

        $coachIds = array_map('intval', array_column($coaches, 'id'));
        // 一次聚合取全部「教练 + 课程」剩余与总课时，替代逐教练 remainingMap
        $remain  = self::remainingMapForCoaches($memberId, $coachIds);
        $totals  = self::lessonTotalsForCoaches($memberId, $coachIds);

        $courseIds = [];
        foreach ($remain as $courses) {
            foreach ($courses as $courseId => $remaining) {
                if ($remaining > 0) {
                    $courseIds[] = (int) $courseId;
                }
            }
        }
        $typeNames = self::courseNames($courseIds);

        // 业务快照一次取回（同一会员下按教练 + 课程取最新非空名称）
        $snapshotMap = [];
        if ($courseIds) {
            $snapshotRows = Db::name('fitness_performance')
                ->where('member_id', $memberId)
                ->whereIn('course_id', array_values(array_unique($courseIds)))
                ->where('course_name', '<>', '')
                ->field('coach_id, course_id, course_name')
                ->order('id', 'desc')
                ->select()->toArray();
            foreach ($snapshotRows as $snapshotRow) {
                $key = (int) $snapshotRow['coach_id'] . ':' . (int) $snapshotRow['course_id'];
                if (!isset($snapshotMap[$key])) {
                    $snapshotMap[$key] = (string) $snapshotRow['course_name'];
                }
            }
        }

        $rows = [];
        foreach ($coaches as $coach) {
            $coachId = (int) $coach['id'];
            foreach ($remain[$coachId] ?? [] as $courseId => $remaining) {
                if ($remaining <= 0) {
                    continue;
                }
                $courseId = (int) $courseId;
                $key = $coachId . ':' . $courseId;
                $rows[] = [
                    'coach_id'    => $coachId,
                    'coach_name'  => (string) ($coach['name'] ?? ''),
                    'store_id'    => (int) ($coach['store_id'] ?? 0),
                    'store_name'  => (string) ($coach['store_name'] ?? ''),
                    'course_id'   => $courseId,
                    'course_name' => $snapshotMap[$key] ?? ($typeNames[$courseId] ?? '未命名课程'),
                    'total'       => (int) ($totals[$coachId][$courseId] ?? 0),
                    'remaining'   => (int) $remaining,
                ];
            }
        }
        usort($rows, static function ($a, $b) {
            return [$a['store_name'], $a['coach_name'], $a['course_name'], $a['coach_id'], $a['course_id']]
                <=> [$b['store_name'], $b['coach_name'], $b['course_name'], $b['coach_id'], $b['course_id']];
        });

        return [
            'ok'      => true,
            'msg'     => '',
            'rows'    => $rows,
            'total'   => array_sum(array_column($rows, 'remaining')),
            'balance' => (int) $member['lesson_balance'],
        ];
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
