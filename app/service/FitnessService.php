<?php
declare (strict_types = 1);

namespace app\service;

use app\model\User;
use think\facade\Db;
use think\facade\Log;

/**
 * 全民健身模块公共业务逻辑
 *
 * 集中处理四类跨表规则：
 *   1. 档案 ↔ zsk_user 账号的创建与禁用；
 *   2. 业绩聚合（会员卡金额 + 绩效金额，按门店快照与日期归属）；
 *   3. 课时联动（绩效增加 / 消课减少 / 冲销回滚）；
 *   4. 删除与离职前置校验。
 *
 * 所有金额与课时变动都走这里的事务方法，避免控制器各写一份导致账实不一致。
 */
class FitnessService
{
    /** 教练状态 */
    public const COACH_ACTIVE = 1;
    public const COACH_LEFT   = 2;

    /** 业绩流水表名（只读，冲销只能新增负数记录） */
    public const TABLE_CARD = 'fitness_member_card';
    public const TABLE_PERF = 'fitness_performance';

    /**
     * 校验手机号能否用于新建档案账号
     *
     * 一个 zsk_user 只能对应一个会员或一个教练：创建时统一新开账号，
     * 因此只要 zsk_user 中已存在同 username / mobile 的账号就拒绝。
     *
     * @return array{ok:bool,msg:string}
     */
    public static function checkMobileAvailable(string $mobile): array
    {
        if (!preg_match('/^1\d{10}$/', $mobile)) {
            return ['ok' => false, 'msg' => '请输入 11 位手机号'];
        }
        $exists = Db::name('user')
            ->where('username', $mobile)
            ->whereOr('mobile', $mobile)
            ->find();
        if ($exists) {
            return ['ok' => false, 'msg' => '该手机号已关联前台账号，不能重复创建档案'];
        }
        return ['ok' => true, 'msg' => ''];
    }

    /**
     * 校验某个 zsk_user 是否尚未绑定任何档案（供绑定已有账号场景预留）
     */
    public static function checkUserIdAvailable(int $userId, string $excludeTable = '', int $excludeId = 0): bool
    {
        if ($userId <= 0) {
            return false;
        }
        foreach (['fitness_member', 'fitness_coach'] as $table) {
            $query = Db::name($table)->where('user_id', $userId)->whereNull('delete_time');
            if ($table === $excludeTable && $excludeId > 0) {
                $query->where('id', '<>', $excludeId);
            }
            if ($query->find()) {
                return false;
            }
        }
        return true;
    }

    /**
     * 用手机号创建前台账号（用户名=手机号，初始密码随机生成）
     *
     * User 模型的 setPasswordAttr 会自动 bcrypt 加密，这里传明文即可。
     * 随机密码只在本次创建响应中返回一次，不写日志、不按手机号推导。
     *
     * @return array{id:int,password:string}
     */
    public static function createFrontUser(string $mobile, string $name, string $avatar = ''): array
    {
        $alphabet = 'abcdefghjkmnpqrstuvwxyzABCDEFGHJKMNPQRSTUVWXYZ23456789';
        $password = '';
        for ($i = 0; $i < 10; $i++) {
            $password .= $alphabet[random_int(0, strlen($alphabet) - 1)];
        }
        $user = new User();
        $user->username = $mobile;
        $user->password = $password;
        $user->nickname = $name !== '' ? $name : $mobile;
        $user->avatar   = $avatar;
        $user->mobile   = $mobile;
        $user->status   = User::STATUS_NORMAL;
        $user->level    = 1;
        $user->save();

        return ['id' => (int) $user->getAttr('id'), 'password' => $password];
    }

    /**
     * 严格日期校验：格式不匹配或日历上不存在均返回 false
     *
     * createFromFormat 会「溢出」非法日期（如 2 月 30 日变成 3 月 2 日），
     * 因此必须再比对一次格式化结果，不能只看返回值是否为 false。
     */
    public static function isValidDate(string $value, string $format = 'Y-m-d'): bool
    {
        if ($value === '') {
            return false;
        }
        $date = \DateTime::createFromFormat($format, $value);
        return $date !== false && $date->format($format) === $value;
    }

    /** 是否为数据库唯一键冲突（并发下业务前置校验可能失效） */
    public static function isDuplicateKeyException(\Throwable $e): bool
    {
        if ($e instanceof \think\db\exception\DbException && (int) $e->getCode() === 1062) {
            return true;
        }
        return stripos($e->getMessage(), 'Duplicate entry') !== false;
    }

    /**
     * 禁用前台账号（会员/企业删除、教练离职时调用）
     */
    public static function disableFrontUser(int $userId): void
    {
        if ($userId <= 0) {
            return;
        }
        Db::name('user')->where('id', $userId)->update([
            'status'      => User::STATUS_DISABLE,
            'update_time' => date('Y-m-d H:i:s'),
        ]);
    }

    /**
     * 启用前台账号（教练复职时调用）
     */
    public static function enableFrontUser(int $userId): void
    {
        if ($userId <= 0) {
            return;
        }
        Db::name('user')->where('id', $userId)->update([
            'status'      => User::STATUS_NORMAL,
            'update_time' => date('Y-m-d H:i:s'),
        ]);
    }

    /**
     * 门店统计（一次聚合，避免逐门店 N+1 查询）
     *
     * 返回以门店ID为键的指标数组；未传 storeId 时返回全部门店。
     *
     * @return array<int,array<string,mixed>>
     */
    public static function storeStats(?int $storeId = null, ?array $storeIds = null): array
    {
        $now    = date('Y-m-d H:i:s');
        $year   = date('Y-01-01 00:00:00');
        $month  = date('Y-m-01 00:00:00');
        $today  = date('Y-m-d 00:00:00');
        $bounds = ['year' => $year, 'month' => $month, 'today' => $today, 'now' => $now];

        $stores = Db::name('fitness_store')->field('id,name,address');
        if ($storeIds !== null) {
            $stores->whereIn('id', $storeIds);
        } else {
            $stores->whereNull('delete_time')->where('status', 1);
            if ($storeId !== null && $storeId > 0) {
                $stores->where('id', $storeId);
            }
        }
        $stores = $stores->order('sort', 'desc')->order('id', 'asc')->select()->toArray();

        $ids = array_column($stores, 'id');
        if (!$ids) {
            return [];
        }

        // 业绩：会员卡（学员门店快照）+ 绩效（教练门店快照），按日期切分
        $revenue = self::revenueAgg($ids, $bounds);

        // 待上课时 / 会员数
        $memberAgg = Db::name('fitness_member')
            ->whereNull('delete_time')
            ->whereIn('store_id', $ids)
            ->field('store_id, COUNT(*) AS member_count, SUM(lesson_balance) AS balance')
            ->group('store_id')
            ->select()->toArray();
        $memberMap = [];
        foreach ($memberAgg as $row) {
            $memberMap[(int) $row['store_id']] = [
                'member_count'     => (int) $row['member_count'],
                'lesson_pending'   => (int) $row['balance'],
            ];
        }

        // 已上课时（消课累计）
        // 注意：column() 会重置 field()，若用别名 total 作为 column 字段会生成
        // SELECT total ... 导致 1054；这里用 select() 保留 SUM 别名后手工建映射。
        $consumeRows = Db::name('fitness_lesson_consume')
            ->whereIn('store_id', $ids)
            ->field('store_id, SUM(lessons) AS lessons_total')
            ->group('store_id')
            ->select()->toArray();
        $consumeMap = [];
        foreach ($consumeRows as $row) {
            $consumeMap[(int) $row['store_id']] = (int) $row['lessons_total'];
        }

        // 教练数（仅在职）
        $coachMap = Db::name('fitness_coach')
            ->whereNull('delete_time')
            ->where('status', self::COACH_ACTIVE)
            ->whereIn('store_id', $ids)
            ->group('store_id')
            ->column('COUNT(*)', 'store_id');

        // 企业数
        $enterpriseMap = Db::name('fitness_enterprise')
            ->whereNull('delete_time')
            ->whereIn('store_id', $ids)
            ->group('store_id')
            ->column('COUNT(*)', 'store_id');

        $result = [];
        foreach ($stores as $store) {
            $sid = (int) $store['id'];
            $rev = array_replace_recursive(self::emptyRevenue(), $revenue[$sid] ?? []);
            $mem = $memberMap[$sid] ?? ['member_count' => 0, 'lesson_pending' => 0];
            $result[] = [
                'store_id'        => $sid,
                'store_name'      => $store['name'],
                'address'         => $store['address'],
                'performance'     => $rev,
                'lesson_done'     => (int) ($consumeMap[$sid] ?? 0),
                'lesson_pending'  => $mem['lesson_pending'],
                'member_count'    => $mem['member_count'],
                'coach_count'     => (int) ($coachMap[$sid] ?? 0),
                'enterprise_count' => (int) ($enterpriseMap[$sid] ?? 0),
            ];
        }
        return $result;
    }

    /** 空业绩结构：合计 + 会员卡/教练绩效分项 */
    private static function emptyRevenue(): array
    {
        $zero = ['total' => 0.0, 'year' => 0.0, 'month' => 0.0, 'today' => 0.0];
        return $zero + ['card' => $zero, 'coach' => $zero];
    }

    /**
     * 业绩聚合：按门店汇总各时间范围的金额，并区分会员卡业绩与教练绩效业绩
     */
    private static function revenueAgg(array $storeIds, array $bounds): array
    {
        $in     = implode(',', array_map('intval', $storeIds));
        $prefix = (string) (config('database.connections.mysql.prefix') ?: 'zsk_');
        $rows   = [];
        $sources = [
            ['type' => 'card',  'table' => self::TABLE_CARD, 'date' => 'card_date'],
            ['type' => 'coach', 'table' => self::TABLE_PERF, 'date' => 'perf_date'],
        ];

        foreach ($sources as $source) {
            $dateField = $source['date'];
            $cases = [];
            foreach (['yr' => 'year', 'mo' => 'month', 'td' => 'today'] as $alias => $boundKey) {
                $from    = $bounds[$boundKey];
                $to      = $bounds['now'];
                $cases[] = "SUM(CASE WHEN {$dateField} >= '{$from}' AND {$dateField} <= '{$to}' THEN amount ELSE 0 END) AS {$alias}";
            }
            $sql = 'SELECT store_id, SUM(amount) AS total, ' . implode(', ', $cases)
                . ' FROM ' . $prefix . $source['table']
                . ' WHERE store_id IN (' . $in . ')'
                . ' AND ' . $dateField . ' IS NOT NULL'
                . ' GROUP BY store_id';

            foreach (Db::query($sql) as $row) {
                $sid  = (int) $row['store_id'];
                $type = $source['type'];
                if (!isset($rows[$sid])) {
                    $rows[$sid] = self::emptyRevenue();
                }
                foreach (['total' => 'total', 'year' => 'yr', 'month' => 'mo', 'today' => 'td'] as $key => $field) {
                    $value = (float) $row[$field];
                    $rows[$sid][$key] += $value;
                    $rows[$sid][$type][$key] += $value;
                }
            }
        }

        foreach ($rows as &$row) {
            foreach (['total', 'year', 'month', 'today'] as $key) {
                $row[$key] = round($row[$key], 2);
                foreach (['card', 'coach'] as $type) {
                    $row[$type][$key] = round($row[$type][$key], 2);
                }
            }
        }
        unset($row);
        return $rows;
    }

    /**
     * 创建绩效记录：写流水 + 给学员加课时（事务）
     *
     * @return array{ok:bool,msg:string,id:int}
     */
    public static function createPerformance(array $data): array
    {
        $coachId  = (int) $data['coach_id'];
        $memberId = (int) $data['member_id'];
        $lessons  = (int) $data['lessons'];
        $amount   = (float) $data['amount'];
        $perfDate = (string) $data['perf_date'];
        $storeId  = (int) $data['store_id'];
        $course   = FitnessCourseService::snapshot((int) ($data['course_id'] ?? 0), $storeId);
        if (!$course) {
            return ['ok' => false, 'msg' => '请选择该教练绑定门店的课程类型', 'id' => 0];
        }

        if (!self::isMemberBoundToCoach($memberId, $coachId)) {
            return ['ok' => false, 'msg' => '该学员不是此教练名下绑定的学员', 'id' => 0];
        }
        if ($lessons <= 0) {
            return ['ok' => false, 'msg' => '课时次数必须为正整数', 'id' => 0];
        }
        if ($amount <= 0) {
            return ['ok' => false, 'msg' => '金额必须大于 0', 'id' => 0];
        }
        if ($perfDate === '') {
            return ['ok' => false, 'msg' => '请选择日期时间', 'id' => 0];
        }
        if (!self::isValidDate($perfDate, 'Y-m-d H:i:s')) {
            return ['ok' => false, 'msg' => '日期时间格式不正确', 'id' => 0];
        }

        Db::startTrans();
        try {
            $id = Db::name(self::TABLE_PERF)->insertGetId([
                'coach_id'    => $coachId,
                'member_id'   => $memberId,
                'store_id'    => $storeId,
                'course_id'   => $course['course_id'],
                'course_name' => $course['course_name'],
                'perf_date'   => $perfDate,
                'amount'      => $amount,
                'lessons'     => $lessons,
                'reverse_of'  => 0,
                'create_time' => date('Y-m-d H:i:s'),
            ]);
            self::changeLessons($memberId, $lessons);
            Db::commit();
            return ['ok' => true, 'msg' => '绩效记录已保存', 'id' => (int) $id];
        } catch (\Throwable $e) {
            Db::rollback();
            Log::error('创建绩效失败：' . $e->getMessage());
            return ['ok' => false, 'msg' => '保存失败，请稍后重试', 'id' => 0];
        }
    }

    /**
     * 创建会员卡记录（流水，只写金额不动课时）
     */
    public static function createCard(array $data): array
    {
        $amount = (float) $data['amount'];
        if ($amount <= 0) {
            return ['ok' => false, 'msg' => '金额必须大于 0'];
        }
        if (empty($data['card_date'])) {
            return ['ok' => false, 'msg' => '请选择日期时间'];
        }
        if (empty($data['start_date']) || empty($data['end_date'])) {
            return ['ok' => false, 'msg' => '请选择有效期起止日期'];
        }
        if (!self::isValidDate((string) $data['card_date'], 'Y-m-d H:i:s')
            || !self::isValidDate((string) $data['start_date'], 'Y-m-d')
            || !self::isValidDate((string) $data['end_date'], 'Y-m-d')) {
            return ['ok' => false, 'msg' => '日期格式不正确，请重新选择'];
        }
        if (strtotime($data['end_date']) < strtotime($data['start_date'])) {
            return ['ok' => false, 'msg' => '有效期结束日期不能早于开始日期'];
        }

        Db::name(self::TABLE_CARD)->insert([
            'member_id'   => (int) $data['member_id'],
            'store_id'    => (int) $data['store_id'],
            'card_date'   => $data['card_date'],
            'start_date'  => $data['start_date'],
            'end_date'    => $data['end_date'],
            'amount'      => $amount,
            'reverse_of'  => 0,
            'create_time' => date('Y-m-d H:i:s'),
        ]);
        return ['ok' => true, 'msg' => '会员卡记录已保存'];
    }

    /**
     * 会员最晚卡到期日（按门店分别展示，排除已冲销/负数记录）
     *
     * 会员可在多个门店办卡，业绩归办理门店；这里返回 member_id => "门店A 2027-01-01；门店B 2026-10-01"。
     */
    public static function memberCardExpiryByStore(array $memberIds): array
    {
        $memberIds = array_values(array_unique(array_filter(array_map('intval', $memberIds))));
        if (!$memberIds) {
            return [];
        }

        $cards = Db::name(self::TABLE_CARD)
            ->whereIn('member_id', $memberIds)
            ->field('id,member_id,store_id,end_date,amount,reverse_of')
            ->select()->toArray();

        $reversedIds = [];
        foreach ($cards as $card) {
            if ((int) $card['reverse_of'] > 0) {
                $reversedIds[(int) $card['reverse_of']] = true;
            }
        }

        $storeIds = array_values(array_unique(array_filter(array_map('intval', array_column($cards, 'store_id')))));
        $storeNames = $storeIds
            ? Db::name('fitness_store')->whereIn('id', $storeIds)->column('name', 'id')
            : [];

        $byStore = [];
        foreach ($cards as $card) {
            $cardId = (int) $card['id'];
            if ((int) $card['reverse_of'] > 0 || (float) $card['amount'] <= 0 || isset($reversedIds[$cardId])) {
                continue;
            }
            $end = substr((string) $card['end_date'], 0, 10);
            if ($end === '') {
                continue;
            }
            $memberId = (int) $card['member_id'];
            $storeId = (int) $card['store_id'];
            if (!isset($byStore[$memberId][$storeId]) || strcmp($end, $byStore[$memberId][$storeId]) > 0) {
                $byStore[$memberId][$storeId] = $end;
            }
        }

        $result = [];
        foreach ($byStore as $memberId => $stores) {
            ksort($stores, SORT_NUMERIC);
            $parts = [];
            foreach ($stores as $storeId => $end) {
                $parts[] = ($storeNames[$storeId] ?? ('门店#' . $storeId)) . ' ' . $end;
            }
            $result[$memberId] = implode('；', $parts);
        }
        return $result;
    }

    /**
     * 冲销流水记录（新增一条金额为负、课时为负的记录）
     *
     * 绩效冲销会扣回学员课时；若学员已消课导致余额不足则拒绝冲销。
     * 存在性 / 状态 / 重复 / 余额校验全部放进事务，先锁会员行再锁流水行，
     * 与「按预约消课」保持相同锁顺序，避免并发互相等待。重复冲销最终由
     * reverse_key 生成列的唯一索引兜底（见 upgrade_fitness_hardening.sql）。
     */
    public static function reverseRecord(string $table, int $recordId): array
    {
        if (!in_array($table, [self::TABLE_CARD, self::TABLE_PERF], true)) {
            return ['ok' => false, 'msg' => '不支持冲销该记录'];
        }
        if ($recordId <= 0) {
            return ['ok' => false, 'msg' => '记录不存在'];
        }
        $brief = Db::name($table)->where('id', $recordId)->field('id,member_id')->find();
        if (!$brief) {
            return ['ok' => false, 'msg' => '记录不存在'];
        }

        Db::startTrans();
        try {
            $memberId = (int) $brief['member_id'];
            // 会员行 → 流水行：与 createConsumeByBooking / deleteConsume 的锁顺序一致
            $member = Db::name('fitness_member')->where('id', $memberId)->lock(true)->find();
            if (!$member) {
                Db::rollback();
                return ['ok' => false, 'msg' => '关联学员不存在或已删除'];
            }
            $row = Db::name($table)->where('id', $recordId)->lock(true)->find();
            if (!$row) {
                Db::rollback();
                return ['ok' => false, 'msg' => '记录不存在'];
            }
            if ((int) $row['reverse_of'] > 0 || (float) $row['amount'] < 0) {
                Db::rollback();
                return ['ok' => false, 'msg' => '冲销记录不能再被冲销'];
            }
            if (Db::name($table)->where('reverse_of', $recordId)->find()) {
                Db::rollback();
                return ['ok' => false, 'msg' => '该记录已冲销过，请勿重复操作'];
            }

            $lessons = 0;
            if ($table === self::TABLE_PERF) {
                // 按绩效唯一ID判断：已有未取消预约或消课记录的绩效不允许冲销
                if (Db::name('fitness_booking')->where('performance_id', $recordId)->whereNull('delete_time')->find()) {
                    Db::rollback();
                    return ['ok' => false, 'msg' => '该绩效已有预约课程，不能冲销'];
                }
                if (Db::name('fitness_lesson_consume')->where('performance_id', $recordId)->find()) {
                    Db::rollback();
                    return ['ok' => false, 'msg' => '该绩效已有消课记录，不能冲销'];
                }

                $lessons = (int) $row['lessons'];
                $balance = (int) $member['lesson_balance'];
                if ($lessons > 0 && $balance < $lessons) {
                    Db::rollback();
                    return ['ok' => false, 'msg' => '该学员当前课时余额不足 ' . $lessons . ' 次，无法冲销此绩效'];
                }
            }

            $payload = [
                'member_id'   => $memberId,
                'store_id'    => (int) $row['store_id'],
                'amount'      => -abs((float) $row['amount']),
                'lessons'     => -abs($lessons),
                'reverse_of'  => $recordId,
                'create_time' => date('Y-m-d H:i:s'),
            ];
            if ($table === self::TABLE_CARD) {
                $payload['card_date']  = $row['card_date'];
                $payload['start_date'] = $row['start_date'];
                $payload['end_date']   = $row['end_date'];
                unset($payload['lessons']);
            } else {
                $payload['coach_id']   = (int) $row['coach_id'];
                $payload['course_id']  = (int) ($row['course_id'] ?? 0);
                $payload['course_name'] = (string) ($row['course_name'] ?? '');
                $payload['perf_date']  = $row['perf_date'];
            }
            Db::name($table)->insert($payload);
            if ($table === self::TABLE_PERF && $lessons > 0) {
                self::changeLessons($memberId, -$lessons);
            }
            Db::commit();
            return ['ok' => true, 'msg' => '已冲销'];
        } catch (\Throwable $e) {
            Db::rollback();
            Log::error('冲销记录失败：' . $e->getMessage());
            $msg = self::isDuplicateKeyException($e)
                ? '该记录已冲销过，请勿重复操作'
                : '冲销失败，请稍后重试';
            return ['ok' => false, 'msg' => $msg];
        }
    }

    /**
     * 按预约记录消课：消课时间取当前时间，固定扣 1 次，同一预约只能消课一次（事务）。
     * 消课门店取预约对应教练的门店；会员门店只影响会员卡业绩归属。
     */
    public static function createConsumeByBooking(int $memberId, int $bookingId, string $remark): array
    {
        if ($bookingId <= 0) {
            return ['ok' => false, 'msg' => '所选预约记录不存在或不属于该会员'];
        }
        Db::startTrans();
        try {
            // 先锁会员行（与冲销同序），再锁预约行，保证余额与重复校验读到最新值
            $member = Db::name('fitness_member')->where('id', $memberId)->whereNull('delete_time')->lock(true)->find();
            if (!$member) {
                Db::rollback();
                return ['ok' => false, 'msg' => '会员不存在或已删除'];
            }
            $booking = Db::name('fitness_booking')->where('id', $bookingId)->lock(true)->find();
            if (!$booking || !empty($booking['delete_time']) || (int) $booking['member_id'] !== $memberId) {
                Db::rollback();
                return ['ok' => false, 'msg' => '所选预约记录不存在或不属于该会员'];
            }
            if (Db::name('fitness_lesson_consume')->where('booking_id', $bookingId)->find()) {
                Db::rollback();
                return ['ok' => false, 'msg' => '该预约已消课，请勿重复操作'];
            }
            if ((int) $member['lesson_balance'] < 1) {
                Db::rollback();
                return ['ok' => false, 'msg' => '课时余额不足，当前剩余 ' . $member['lesson_balance'] . ' 次'];
            }
            $courseId = (int) ($booking['course_id'] ?? 0);
            if ($courseId > 0 && FitnessCourseService::remaining($memberId, (int) $booking['coach_id'], $courseId) <= 0) {
                Db::rollback();
                return ['ok' => false, 'msg' => '该会员在该教练名下已无此课程剩余次数，无法消课，请先新增对应课程绩效'];
            }

            // 消课归属教练门店：优先取当前教练门店，教练档案缺失时回退到绩效快照门店
            $coachStoreId = (int) Db::name('fitness_coach')->where('id', (int) $booking['coach_id'])->value('store_id');
            if ($coachStoreId <= 0 && (int) ($booking['performance_id'] ?? 0) > 0) {
                $coachStoreId = (int) Db::name('fitness_performance')
                    ->where('id', (int) $booking['performance_id'])->value('store_id');
            }
            if ($coachStoreId <= 0) {
                Db::rollback();
                return ['ok' => false, 'msg' => '教练门店不存在，无法消课'];
            }

            Db::name('fitness_lesson_consume')->insert([
                'member_id'    => $memberId,
                'booking_id'   => $bookingId,
                'course_id'      => $courseId,
                'course_name'    => (string) ($booking['course_name'] ?? ''),
                'performance_id' => (int) ($booking['performance_id'] ?? 0),
                'store_id'     => $coachStoreId,
                'consume_date' => date('Y-m-d H:i:s'),
                'lessons'      => 1,
                'remark'       => mb_substr(trim($remark), 0, 200),
                'create_time'  => date('Y-m-d H:i:s'),
            ]);
            self::changeLessons($memberId, -1);
            Db::commit();
            return ['ok' => true, 'msg' => '消课成功，已扣减 1 次课时'];
        } catch (\Throwable $e) {
            Db::rollback();
            Log::error('按预约消课失败：' . $e->getMessage());
            $msg = self::isDuplicateKeyException($e)
                ? '该预约已消课，请勿重复操作'
                : '消课失败，请稍后重试';
            return ['ok' => false, 'msg' => $msg];
        }
    }

    /**
     * 删除消课记录并回滚课时（事务）
     */
    public static function deleteConsume(int $recordId): array
    {
        if ($recordId <= 0) {
            return ['ok' => false, 'msg' => '消课记录不存在'];
        }
        $brief = Db::name('fitness_lesson_consume')->where('id', $recordId)->field('id,member_id')->find();
        if (!$brief) {
            return ['ok' => false, 'msg' => '消课记录不存在'];
        }
        Db::startTrans();
        try {
            $memberId = (int) $brief['member_id'];
            $member = Db::name('fitness_member')->where('id', $memberId)->whereNull('delete_time')->lock(true)->find();
            if (!$member) {
                Db::rollback();
                return ['ok' => false, 'msg' => '会员不存在或已禁用，无法撤销'];
            }
            $row = Db::name('fitness_lesson_consume')->where('id', $recordId)->lock(true)->find();
            if (!$row || (int) $row['lessons'] <= 0) {
                Db::rollback();
                return ['ok' => false, 'msg' => '消课记录不存在或状态不允许撤销'];
            }
            // 消课记录归属教练：优先取预约教练，历史手工消课回退到绩效教练
            $coachId = 0;
            if ((int) ($row['booking_id'] ?? 0) > 0) {
                $coachId = (int) Db::name('fitness_booking')->where('id', (int) $row['booking_id'])->value('coach_id');
            }
            if ($coachId <= 0 && (int) ($row['performance_id'] ?? 0) > 0) {
                $coachId = (int) Db::name('fitness_performance')->where('id', (int) $row['performance_id'])->value('coach_id');
            }
            if ($coachId <= 0) {
                Db::rollback();
                return ['ok' => false, 'msg' => '无法确定消课记录所属教练，无法撤销'];
            }
            $coach = Db::name('fitness_coach')->where('id', $coachId)->whereNull('delete_time')->lock(true)->find();
            if (!$coach) {
                Db::rollback();
                return ['ok' => false, 'msg' => '教练档案不存在，无法撤销'];
            }
            if ((int) ($row['store_id'] ?? 0) !== (int) $coach['store_id']) {
                Db::rollback();
                return ['ok' => false, 'msg' => '消课记录门店与教练当前门店不一致，不允许撤销'];
            }
            Db::name('fitness_lesson_consume')->where('id', $recordId)->delete();
            self::changeLessons($memberId, (int) $row['lessons']);
            Db::commit();
            return ['ok' => true, 'msg' => '已撤销并返还课时'];
        } catch (\Throwable $e) {
            Db::rollback();
            Log::error('撤销消课失败：' . $e->getMessage());
            return ['ok' => false, 'msg' => '撤销失败，请稍后重试'];
        }
    }

    /**
     * 课时余额增减（统一入口）
     */
    private static function changeLessons(int $memberId, int $delta): void
    {
        if ($delta === 0) {
            return;
        }
        Db::name('fitness_member')->where('id', $memberId)
            ->inc('lesson_balance', $delta)
            ->update();
    }

    /** 教练名下存在未取消且未消课预约的学员ID（含 course_id=0 的历史绩效场景） */
    public static function activeBookingMemberIds(int $coachId, array $memberIds = []): array
    {
        if ($coachId <= 0) {
            return [];
        }
        $query = Db::name('fitness_booking')->alias('b')
            ->join('fitness_lesson_consume lc', 'lc.booking_id = b.id', 'LEFT')
            ->where('b.coach_id', $coachId)
            ->whereNull('b.delete_time')
            ->whereNull('lc.id');
        $ids = array_values(array_unique(array_filter(array_map('intval', $memberIds))));
        if ($ids) {
            $query->whereIn('b.member_id', $ids);
        }
        $rows = $query->field('b.member_id')->select()->toArray();
        return array_values(array_unique(array_map(static function ($row) {
            return (int) $row['member_id'];
        }, $rows)));
    }

    /** 教练在指定门店的绩效剩余课时（仅扣已消课，不含有效预约） */
    public static function storePerformanceRemaining(int $coachId, int $storeId): int
    {
        if ($storeId <= 0) {
            return 0;
        }
        return self::performanceRemaining($coachId, $storeId);
    }

    /** 教练名下全部绩效剩余课时（不限门店，仅扣已消课，不含有效预约） */
    public static function coachPerformanceRemaining(int $coachId): int
    {
        return self::performanceRemaining($coachId, 0);
    }

    /** $storeId 为 0 时不限门店 */
    private static function performanceRemaining(int $coachId, int $storeId): int
    {
        if ($coachId <= 0) {
            return 0;
        }
        $query = Db::name('fitness_performance')->alias('p')
            ->where('p.coach_id', $coachId);
        if ($storeId > 0) {
            $query->where('p.store_id', $storeId);
        }
        $rows = $query->field('p.id, p.lessons, p.reverse_of')->select()->toArray();
        if (!$rows) {
            return 0;
        }

        $net = 0;
        $originalIds = [];
        foreach ($rows as $row) {
            $net += (int) $row['lessons'];
            if ((int) $row['reverse_of'] === 0 && (int) $row['lessons'] > 0) {
                $originalIds[] = (int) $row['id'];
            }
        }
        if (!$originalIds) {
            return max(0, $net);
        }

        $used = (int) Db::name('fitness_lesson_consume')
            ->whereIn('performance_id', $originalIds)->sum('lessons');

        return max(0, $net - $used);
    }

    /**
     * 教练离职前置校验：拦截仍有课程剩余次数或未消课预约的学员
     * 无剩余课时且无有效预约的学员随离职自动解绑，无需管理员逐个解绑。
     *
     * @return array{ok:bool,msg:string,students:int}
     */
    public static function checkResign(int $coachId): array
    {
        $rows = Db::name('fitness_member_coach')->alias('mc')
            ->join('fitness_member m', 'mc.member_id = m.id', 'LEFT')
            ->where('mc.coach_id', $coachId)
            ->whereNull('m.delete_time')
            ->field('mc.member_id, m.name')
            ->select()->toArray();

        // 一次批量聚合代替逐学员 remainingTotal（原实现每名学员 2 次查询 + 1 次取姓名）
        $pairs = [];
        $nameMap = [];
        foreach ($rows as $row) {
            $memberId = (int) $row['member_id'];
            $pairs[] = ['member_id' => $memberId, 'coach_id' => $coachId];
            $nameMap[$memberId] = (string) $row['name'];
        }
        $totals = FitnessCourseService::remainingTotals($pairs);
        $bookedIds = self::activeBookingMemberIds($coachId, array_column($rows, 'member_id'));

        $blockedIds = [];
        $blockedNames = [];
        foreach ($rows as $row) {
            $memberId = (int) $row['member_id'];
            if (($totals[$memberId . ':' . $coachId] ?? 0) <= 0 || in_array($memberId, $blockedIds, true)) {
                continue;
            }
            $blockedIds[] = $memberId;
            $blockedNames[] = $nameMap[$memberId] ?: ('学员 #' . $memberId);
        }
        foreach ($bookedIds as $memberId) {
            if (in_array($memberId, $blockedIds, true)) {
                continue;
            }
            $blockedIds[] = $memberId;
            $name = $nameMap[$memberId] ?? Db::name('fitness_member')->where('id', $memberId)->value('name');
            $blockedNames[] = $name ?: ('学员 #' . $memberId);
        }

        if ($blockedNames) {
            return [
                'ok' => false,
                'msg' => '该教练名下还有 ' . count($blockedNames) . ' 名学员存在未上完的课程或未消课预约，请先处理后再离职：' . implode('、', $blockedNames),
                'students' => count($blockedNames),
            ];
        }
        return ['ok' => true, 'msg' => '', 'students' => 0];
    }

    /**
     * 门店占用检查（删除前调用）
     *
     * @return array<string,int>
     */
    public static function storeUsage(int $storeId): array
    {
        return [
            'member'    => (int) Db::name('fitness_member')->where('store_id', $storeId)->whereNull('delete_time')->count(),
            'coach'     => (int) Db::name('fitness_coach')->where('store_id', $storeId)->whereNull('delete_time')->count(),
            'enterprise' => (int) Db::name('fitness_enterprise')->where('store_id', $storeId)->whereNull('delete_time')->count(),
        ];
    }

    /** 学员绑定的教练ID列表（多对多关系表为准） */
    public static function coachIdsOfMember(int $memberId): array
    {
        return array_map('intval', Db::name('fitness_member_coach')
            ->where('member_id', $memberId)->order('id', 'asc')->column('coach_id'));
    }

    /** 学员是否已绑定指定教练 */
    public static function isMemberBoundToCoach(int $memberId, int $coachId): bool
    {
        return (bool) Db::name('fitness_member_coach')
            ->where('member_id', $memberId)->where('coach_id', $coachId)->find();
    }

    /**
     * 批量取学员的教练ID与名称
     *
     * @return array<int,array{ids:int[],names:string[]}>
     */
    public static function coachesOfMembers(array $memberIds): array
    {
        $map = [];
        if (!$memberIds) {
            return $map;
        }
        $rows = Db::name('fitness_member_coach')->alias('mc')
            ->join('fitness_coach c', 'mc.coach_id = c.id', 'LEFT')
            ->whereIn('mc.member_id', $memberIds)
            ->field('mc.member_id, mc.coach_id, c.name AS coach_name')
            ->order('mc.id', 'asc')->select()->toArray();
        foreach ($rows as $row) {
            $mid = (int) $row['member_id'];
            if (!isset($map[$mid])) {
                $map[$mid] = ['ids' => [], 'names' => []];
            }
            $map[$mid]['ids'][]   = (int) $row['coach_id'];
            $map[$mid]['names'][] = (string) ($row['coach_name'] ?? '');
        }
        return $map;
    }

    /** 重建某教练名下的学员绑定（调用方需自行开启事务） */
    public static function replaceCoachMembers(int $coachId, array $memberIds): void
    {
        Db::name('fitness_member_coach')->where('coach_id', $coachId)->delete();
        if (!$memberIds) {
            return;
        }
        $now  = date('Y-m-d H:i:s');
        $data = [];
        foreach (array_unique($memberIds) as $memberId) {
            $data[] = [
                'member_id'  => (int) $memberId,
                'coach_id'   => $coachId,
                'create_time'=> $now,
            ];
        }
        Db::name('fitness_member_coach')->insertAll($data);
    }
}
