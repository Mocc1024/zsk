<?php
declare (strict_types = 1);

namespace app\service;

use think\facade\Db;

/**
 * 异步导出任务的分片数据提供方
 *
 * 按 type 提供表头、总行数和指定 offset/limit 的已格式化 CSV 行；
 * 筛选条件、排序规则及单元格值均与原控制器导出保持一致。
 */
class ExportRowProvider
{
    /**
     * 任务级缓存：会员课时明细由服务一次性算好，按 member_id 缓存行数据。
     * 由 ExportTaskService 在每片处理前注入、处理完后取回持久化，provider 接口保持不变。
     *
     * @var array<int, array<int, array>>
     */
    private static $lessonDetailCache = [];

    public static function setLessonDetailCache(array $cache): void
    {
        self::$lessonDetailCache = $cache;
    }

    public static function lessonDetailCache(): array
    {
        return self::$lessonDetailCache;
    }

    public static function clearLessonDetailCache(): void
    {
        self::$lessonDetailCache = [];
    }

    /** 各导出类型对应的表头 */
    public static function headers(string $type): array
    {
        switch ($type) {
            case 'fitness_store_list':
                return [
                    '门店名称', '地址', '总业绩（会员卡）', '总业绩（绩效）',
                    '今年业绩（会员卡）', '今年业绩（绩效）',
                    '本月业绩（会员卡）', '本月业绩（绩效）',
                    '今日业绩（会员卡）', '今日业绩（绩效）',
                    '已上课时', '待上课时', '会员数', '教练数', '企业数', '状态',
                ];
            case 'fitness_store_performance':
                return ['记录ID', '教练', '学员', '门店', '课程类型', '绩效日期', '金额(元)', '课时(次)', '消课(次)', '状态', '录入时间'];
            case 'fitness_store_card':
                return ['记录ID', '会员', '门店', '办卡日期', '开始日期', '到期日期', '金额(元)', '状态', '录入时间'];
            case 'fitness_coach_list':
                return ['ID', '姓名', '手机号', '门店', '状态', '绑定学员', '出生日期', '创建时间'];
            case 'fitness_coach_performance':
                return ['记录ID', '会员', '门店', '课程类型', '绩效日期', '金额(元)', '课时(次)', '消课(次)', '状态', '录入时间'];
            case 'fitness_member_list':
                return ['ID', '姓名', '手机号', '门店', '教练', '企业', '课时余额', '最晚卡到期（按门店）', '状态', '创建时间'];
            case 'fitness_member_lesson_detail':
                return ['门店', '教练', '课程类型', '总课时(次)', '剩余课时(次)'];
            case 'fitness_member_consume':
                return ['记录ID', '消课时间', '教练', '课程类型', '门店', '课时(次)', '备注', '录入时间'];
            case 'fitness_member_card':
                return ['记录ID', '办卡门店', '办卡日期', '开始日期', '到期日期', '金额(元)', '状态', '录入时间'];
            case 'fitness_booking':
                return ['记录ID', '会员', '门店', '课程类型', '开始时间', '结束时间', '状态', '消课时间', '备注', '预约时间', '取消时间'];
            case 'fitness_enterprise_list':
                return ['ID', '企业名称', '公会名称', '门店', '学员数', '企业介绍', '公会介绍', '状态', '创建时间'];
            case 'pet_claim_list':
                return ['ID', '批次', '状态', '模板', '宠物默认名字', '激活码', '账号', '订单号', '备注', '可激活设备', '领取时间', '领取IP', '领取链接'];
            case 'pet_claim_links':
                return ['领取链接'];
            case 'pet_manage_list':
                return ['ID', '归属用户', '昵称', '宠物名', '类型', '模板标识', '等级', '经验', '饱食度', '心情', '宠物状态', '激活码', '激活码状态', '可激活设备', '已绑定设备', '创建时间'];
            case 'pet_word_list':
                return ['ID', '词条内容', '绑定类型', '排序', '状态', '创建时间'];
            case 'content_csv':
                return ContentImportExport::CSV_HEADERS;
            default:
                return [];
        }
    }

    /** 各列宽度（只对 xlsx 类型有意义，其它类型返回空数组） */
    public static function widths(string $type): array
    {
        switch ($type) {
            case 'pet_claim_list':
                return [8, 20, 12, 20, 14, 22, 12, 24, 20, 12, 20, 16, 52];
            case 'pet_manage_list':
                return [8, 16, 14, 18, 14, 24, 8, 10, 10, 10, 10, 22, 12, 12, 12, 20];
            case 'pet_word_list':
                return [8, 70, 18, 8, 8, 20];
            default:
                return [];
        }
    }

    /** 总行数：与 chunk 使用同一查询构建器 */
    public static function count(string $type, array $params): int
    {
        switch ($type) {
            case 'fitness_store_list':
                $query = self::storeListQuery($params);
                return (int) (clone $query)->count();
            case 'fitness_store_performance':
                $query = self::storePerformanceQuery($params);
                return (int) (clone $query)->count();
            case 'fitness_store_card':
                $query = self::storeCardQuery($params);
                return (int) (clone $query)->count();
            case 'fitness_coach_list':
                $query = self::coachListQuery($params);
                return (int) (clone $query)->count();
            case 'fitness_coach_performance':
                $query = self::coachPerformanceQuery($params);
                return (int) (clone $query)->count();
            case 'fitness_member_list':
                $query = self::memberListQuery($params);
                return (int) (clone $query)->count();
            case 'fitness_member_lesson_detail':
                return count(self::memberLessonDetailRows($params));
            case 'fitness_member_consume':
                $query = self::memberConsumeQuery($params);
                return (int) (clone $query)->count();
            case 'fitness_member_card':
                $query = self::memberCardQuery($params);
                return (int) (clone $query)->count();
            case 'fitness_booking':
                return (int) (clone self::bookingQuery($params))->count();
            case 'fitness_enterprise_list':
                $query = self::enterpriseListQuery($params);
                return (int) (clone $query)->count();
            case 'pet_claim_list':
                return (int) (clone PetClaimService::exportQuery($params, self::idsOf($params)))->count();
            case 'pet_claim_links':
                return (int) (clone PetClaimService::linksQuery($params, self::idsOf($params)))->count();
            case 'pet_manage_list':
                return (int) (clone self::petManageQuery($params))->count();
            case 'pet_word_list':
                return (int) (clone self::petWordQuery($params))->count();
            case 'content_csv':
                $query = self::contentQuery($params);
                return (int) (clone $query)->count();
            default:
                return 0;
        }
    }

    /** 分片读取并格式化为 CSV 行（二维标量数组） */
    public static function chunk(string $type, array $params, int $offset, int $limit): array
    {
        $offset = max(0, $offset);
        $limit  = max(1, $limit);

        switch ($type) {
            case 'fitness_store_list':
                return self::storeListChunk($params, $offset, $limit);
            case 'fitness_store_performance':
                return self::storePerformanceChunk($params, $offset, $limit);
            case 'fitness_store_card':
                return self::storeCardChunk($params, $offset, $limit);
            case 'fitness_coach_list':
                return self::coachListChunk($params, $offset, $limit);
            case 'fitness_coach_performance':
                return self::coachPerformanceChunk($params, $offset, $limit);
            case 'fitness_member_list':
                return self::memberListChunk($params, $offset, $limit);
            case 'fitness_member_lesson_detail':
                return self::memberLessonDetailChunk($params, $offset, $limit);
            case 'fitness_member_consume':
                return self::memberConsumeChunk($params, $offset, $limit);
            case 'fitness_member_card':
                return self::memberCardChunk($params, $offset, $limit);
            case 'fitness_booking':
                return self::bookingChunk($params, $offset, $limit);
            case 'fitness_enterprise_list':
                return self::enterpriseListChunk($params, $offset, $limit);
            case 'pet_claim_list':
                return self::petClaimChunk($params, $offset, $limit);
            case 'pet_claim_links':
                return self::petClaimLinkChunk($params, $offset, $limit);
            case 'pet_manage_list':
                return self::petManageChunk($params, $offset, $limit);
            case 'pet_word_list':
                return self::petWordChunk($params, $offset, $limit);
            case 'content_csv':
                return self::contentChunk($params, $offset, $limit);
            default:
                return [];
        }
    }

    /** 门店列表筛选条件 */
    private static function storeListQuery(array $params)
    {
        $keyword = trim((string) ($params['keyword'] ?? ''));
        $deleted = (int) ($params['deleted'] ?? 0);

        $query = Db::name('fitness_store');
        if ($deleted === 1) {
            $query->whereNotNull('delete_time');
        } else {
            $query->whereNull('delete_time');
        }
        if ($keyword !== '') {
            $query->where('name|address', 'like', '%' . $keyword . '%');
        }
        return $query;
    }

    /** 门店列表分片（实时指标只统计当前分片门店） */
    private static function storeListChunk(array $params, int $offset, int $limit): array
    {
        $rows = self::storeListQuery($params)
            ->order('sort', 'desc')->order('id', 'asc')
            ->limit($offset, $limit)->select()->toArray();

        $ids   = array_map('intval', array_column($rows, 'id'));
        $stats = $ids ? FitnessService::storeStats(null, $ids) : [];
        $statMap = [];
        foreach ($stats as $stat) {
            $statMap[(int) $stat['store_id']] = $stat;
        }

        $data = [];
        foreach ($rows as $row) {
            $m     = $statMap[(int) $row['id']] ?? [];
            $perf  = $m['performance'] ?? [];
            $card  = $perf['card'] ?? [];
            $coach = $perf['coach'] ?? [];
            $data[] = [
                $row['name'] ?? '',
                $row['address'] ?? '',
                $card['total'] ?? 0,
                $coach['total'] ?? 0,
                $card['year'] ?? 0,
                $coach['year'] ?? 0,
                $card['month'] ?? 0,
                $coach['month'] ?? 0,
                $card['today'] ?? 0,
                $coach['today'] ?? 0,
                $m['lesson_done'] ?? 0,
                $m['lesson_pending'] ?? 0,
                $m['member_count'] ?? 0,
                $m['coach_count'] ?? 0,
                $m['enterprise_count'] ?? 0,
                !empty($row['delete_time']) ? '禁用' : '启用',
            ];
        }
        return $data;
    }

    /** 门店绩效业绩筛选条件 */
    private static function storePerformanceQuery(array $params)
    {
        return Db::name('fitness_performance')->alias('p')
            ->field('p.*, m.name AS member_name, c.name AS coach_name, s.name AS store_name')
            ->join('fitness_member m', 'p.member_id = m.id', 'LEFT')
            ->join('fitness_coach c', 'p.coach_id = c.id', 'LEFT')
            ->join('fitness_store s', 'p.store_id = s.id', 'LEFT')
            ->where('p.store_id', (int) ($params['id'] ?? 0));
    }

    /** 门店绩效业绩分片 */
    private static function storePerformanceChunk(array $params, int $offset, int $limit): array
    {
        $rows = self::storePerformanceQuery($params)
            ->order('p.id', 'desc')->limit($offset, $limit)->select()->toArray();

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
            $recordId   = (int) $row['id'];
            $isReversal = (int) ($row['reverse_of'] ?? 0) > 0 || (float) ($row['amount'] ?? 0) < 0;
            $status     = $isReversal ? '冲销记录' : (isset($reversalMap[$recordId]) ? '已冲销' : '有效');
            $data[] = [
                $recordId,
                $row['coach_name'] ?? '',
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
        return $data;
    }

    /** 门店会员卡业绩筛选条件 */
    private static function storeCardQuery(array $params)
    {
        return Db::name('fitness_member_card')->alias('c')
            ->field('c.*, m.name AS member_name, s.name AS store_name')
            ->join('fitness_member m', 'c.member_id = m.id', 'LEFT')
            ->join('fitness_store s', 'c.store_id = s.id', 'LEFT')
            ->where('c.store_id', (int) ($params['id'] ?? 0));
    }

    /** 门店会员卡业绩分片 */
    private static function storeCardChunk(array $params, int $offset, int $limit): array
    {
        $rows = self::storeCardQuery($params)
            ->order('c.id', 'desc')->limit($offset, $limit)->select()->toArray();

        $ids = array_map('intval', array_column($rows, 'id'));
        $reversalMap = [];
        if ($ids) {
            $reversalRows = Db::name('fitness_member_card')
                ->whereIn('reverse_of', $ids)
                ->field('id, reverse_of')->select()->toArray();
            foreach ($reversalRows as $row) {
                $reversalMap[(int) $row['reverse_of']] = true;
            }
        }

        $data = [];
        foreach ($rows as $row) {
            $recordId = (int) $row['id'];
            $reversed = (int) ($row['reverse_of'] ?? 0) > 0
                || (float) ($row['amount'] ?? 0) < 0
                || isset($reversalMap[$recordId]);
            $data[] = [
                $recordId,
                $row['member_name'] ?? '',
                $row['store_name'] ?? '',
                $row['card_date'] ?? '',
                $row['start_date'] ?? '',
                $row['end_date'] ?? '',
                $row['amount'] ?? 0,
                $reversed ? '已冲销' : '有效',
                $row['create_time'] ?? '',
            ];
        }
        return $data;
    }

    /** 教练列表筛选条件 */
    private static function coachListQuery(array $params)
    {
        $keyword = trim((string) ($params['keyword'] ?? ''));
        $status  = (int) ($params['status'] ?? 1);
        $storeId = (int) ($params['store_id'] ?? 0);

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
        return $query;
    }

    /** 教练列表分片（绑定学员名只查当前分片教练） */
    private static function coachListChunk(array $params, int $offset, int $limit): array
    {
        $rows = self::coachListQuery($params)
            ->order('c.id', 'desc')->limit($offset, $limit)->select()->toArray();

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
        return $data;
    }

    /** 教练绩效记录筛选条件 */
    private static function coachPerformanceQuery(array $params)
    {
        return Db::name('fitness_performance')->alias('p')
            ->field('p.*, m.name AS member_name, s.name AS store_name')
            ->join('fitness_member m', 'p.member_id = m.id', 'LEFT')
            ->join('fitness_store s', 'p.store_id = s.id', 'LEFT')
            ->where('p.coach_id', (int) ($params['id'] ?? 0));
    }

    /** 教练绩效记录分片 */
    private static function coachPerformanceChunk(array $params, int $offset, int $limit): array
    {
        $rows = self::coachPerformanceQuery($params)
            ->order('p.id', 'desc')->limit($offset, $limit)->select()->toArray();

        // 消课次数按绩效记录（performance_id）汇总，与门店绩效导出口径一致
        $ids = array_map('intval', array_column($rows, 'id'));
        $consumedMap = [];
        if ($ids) {
            $consumeRows = Db::name('fitness_lesson_consume')
                ->whereIn('performance_id', $ids)
                ->field('performance_id, SUM(lessons) AS total')
                ->group('performance_id')->select()->toArray();
            foreach ($consumeRows as $row) {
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
            $recordId   = (int) $row['id'];
            $isReversal = (int) ($row['reverse_of'] ?? 0) > 0 || (float) ($row['amount'] ?? 0) < 0;
            $status     = $isReversal ? '冲销记录' : (isset($reversalMap[$recordId]) ? '已冲销' : '有效');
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
        return $data;
    }

    /** 会员列表筛选条件 */
    private static function memberListQuery(array $params)
    {
        $keyword = trim((string) ($params['keyword'] ?? ''));
        $storeId = (int) ($params['store_id'] ?? 0);
        $coachId = (int) ($params['coach_id'] ?? 0);
        $deleted = (int) ($params['deleted'] ?? 0);

        $query = Db::name('fitness_member')->alias('m')
            ->field('m.*, s.name AS store_name, e.name AS enterprise_name')
            ->join('fitness_store s', 'm.store_id = s.id', 'LEFT')
            ->join('fitness_enterprise e', 'm.enterprise_id = e.id', 'LEFT');
        if ($deleted === 1) {
            $query->whereNotNull('m.delete_time');
        } else {
            $query->whereNull('m.delete_time');
        }
        if ($keyword !== '') {
            $query->where('m.name|m.mobile', 'like', '%' . $keyword . '%');
        }
        if ($storeId > 0) {
            $query->where('m.store_id', $storeId);
        }
        if ($coachId > 0) {
            $memberIds = Db::name('fitness_member_coach')->where('coach_id', $coachId)->column('member_id');
            $query->whereIn('m.id', $memberIds ?: [0]);
        }
        return $query;
    }

    /** 会员列表分片（最晚卡到期日按门店分别展示，仅查当前分片） */
    private static function memberListChunk(array $params, int $offset, int $limit): array
    {
        $rows = self::memberListQuery($params)
            ->order('m.id', 'desc')->limit($offset, $limit)->select()->toArray();

        $memberIds = array_column($rows, 'id');
        $endMap = FitnessService::memberCardExpiryByStore($memberIds);
        $coachMap = FitnessService::coachesOfMembers($memberIds);

        $data = [];
        foreach ($rows as $row) {
            $mid = (int) $row['id'];
            $info = $coachMap[$mid] ?? ['ids' => [], 'names' => []];
            $data[] = [
                $row['id'],
                $row['name'] ?? '',
                $row['mobile'] ?? '',
                $row['store_name'] ?? '',
                implode('、', array_filter($info['names'])),
                $row['enterprise_name'] ?? '',
                $row['lesson_balance'] ?? 0,
                $endMap[$mid] ?? '',
                !empty($row['delete_time']) ? '禁用' : '启用',
                $row['create_time'] ?? '',
            ];
        }
        return $data;
    }

    /** 会员课时余额明细行：同一任务内复用缓存，避免每片重复调用服务 */
    private static function memberLessonDetailRows(array $params): array
    {
        $memberId = (int) ($params['id'] ?? 0);
        if (isset(self::$lessonDetailCache[$memberId])) {
            return self::$lessonDetailCache[$memberId];
        }
        $res = FitnessCourseService::memberLessonDetail($memberId);
        $rows = $res['ok'] ? $res['rows'] : [];
        self::$lessonDetailCache[$memberId] = $rows;
        return $rows;
    }

    /** 会员课时余额明细：数据由服务一次性算好，这里按 offset/limit 切片 */
    private static function memberLessonDetailChunk(array $params, int $offset, int $limit): array
    {
        $data = [];
        foreach (array_slice(self::memberLessonDetailRows($params), $offset, $limit) as $row) {
            $data[] = [$row['store_name'], $row['coach_name'], $row['course_name'], $row['total'], $row['remaining']];
        }
        return $data;
    }

    /** 会员消课记录筛选条件 */
    private static function memberConsumeQuery(array $params)
    {
        return Db::name('fitness_lesson_consume')->alias('c')
            ->field('c.*, s.name AS store_name, b.start_time, b.end_time, co.name AS coach_name')
            ->join('fitness_store s', 'c.store_id = s.id', 'LEFT')
            ->join('fitness_booking b', 'c.booking_id = b.id', 'LEFT')
            ->join('fitness_coach co', 'b.coach_id = co.id', 'LEFT')
            ->where('c.member_id', (int) ($params['id'] ?? 0));
    }

    /** 会员消课记录分片 */
    private static function memberConsumeChunk(array $params, int $offset, int $limit): array
    {
        $rows = self::memberConsumeQuery($params)
            ->order('b.start_time', 'desc')->order('c.id', 'desc')
            ->limit($offset, $limit)->select()->toArray();

        $data = [];
        foreach ($rows as $row) {
            $start  = !empty($row['start_time']) ? substr((string) $row['start_time'], 0, 16) : '';
            $end    = !empty($row['end_time']) ? substr((string) $row['end_time'], 0, 16) : '';
            $period = $start ? ($start . ' 至 ' . $end) : ($row['consume_date'] ?? '');
            $data[] = [
                $row['id'],
                $period,
                $row['coach_name'] ?? '',
                ($row['course_name'] ?? '') ?: '-',
                $row['store_name'] ?? '',
                $row['lessons'] ?? 0,
                $row['remark'] ?? '',
                $row['create_time'] ?? '',
            ];
        }
        return $data;
    }

    /** 会员办卡记录筛选条件 */
    private static function memberCardQuery(array $params)
    {
        return Db::name('fitness_member_card')->alias('c')
            ->field('c.*, s.name AS store_name')
            ->join('fitness_store s', 'c.store_id = s.id', 'LEFT')
            ->where('c.member_id', (int) ($params['id'] ?? 0));
    }

    /** 会员办卡记录分片 */
    private static function memberCardChunk(array $params, int $offset, int $limit): array
    {
        $rows = self::memberCardQuery($params)
            ->order('c.id', 'desc')->limit($offset, $limit)->select()->toArray();

        // 与门店会员卡导出口径一致：自身冲销、负数金额或被其它记录冲销都算已冲销
        $ids = array_map('intval', array_column($rows, 'id'));
        $reversalMap = [];
        if ($ids) {
            $reversalRows = Db::name('fitness_member_card')
                ->whereIn('reverse_of', $ids)
                ->field('id, reverse_of')->select()->toArray();
            foreach ($reversalRows as $row) {
                $reversalMap[(int) $row['reverse_of']] = true;
            }
        }

        $data = [];
        foreach ($rows as $row) {
            $recordId = (int) $row['id'];
            $reversed = (int) ($row['reverse_of'] ?? 0) > 0
                || (float) ($row['amount'] ?? 0) < 0
                || isset($reversalMap[$recordId]);
            $data[] = [
                $row['id'],
                $row['store_name'] ?? '',
                $row['card_date'] ?? '',
                $row['start_date'] ?? '',
                $row['end_date'] ?? '',
                $row['amount'] ?? 0,
                $reversed ? '已冲销' : '有效',
                $row['create_time'] ?? '',
            ];
        }
        return $data;
    }

    /**
     * 教练约课记录查询：与 FitnessBookingService::exportRows 同表、同关联、同排序。
     * 末尾追加 b.id 作为稳定次序，保证跨片 LIMIT/OFFSET 不因并列值漂移。
     */
    private static function bookingQuery(array $params)
    {
        return Db::name('fitness_booking')->alias('b')
            ->field('b.*, m.name AS member_name, c.name AS coach_name, lc.id AS consume_id, lc.consume_date AS consume_date, '
                . 'COALESCE(p.store_id, lc.store_id) AS store_id, COALESCE(s.name, cs.name) AS store_name')
            ->join('fitness_member m', 'b.member_id = m.id', 'LEFT')
            ->join('fitness_coach c', 'b.coach_id = c.id', 'LEFT')
            ->join('fitness_lesson_consume lc', 'lc.booking_id = b.id', 'LEFT')
            ->join('fitness_performance p', 'b.performance_id = p.id', 'LEFT')
            ->join('fitness_store s', 'p.store_id = s.id', 'LEFT')
            ->join('fitness_store cs', 'lc.store_id = cs.id', 'LEFT')
            ->where('b.coach_id', (int) ($params['coach_id'] ?? 0))
            ->orderRaw('IF(b.delete_time IS NULL, 0, 1) ASC')
            ->orderRaw('IF(b.delete_time IS NULL, UNIX_TIMESTAMP(b.start_time), -UNIX_TIMESTAMP(b.start_time)) ASC')
            ->order('b.id', 'asc');
    }

    /** 教练约课记录分片：SQL 层 LIMIT/OFFSET，不再每次全量读取 */
    private static function bookingChunk(array $params, int $offset, int $limit): array
    {
        $rows = self::bookingQuery($params)->limit($offset, $limit)->select()->toArray();

        $data = [];
        foreach ($rows as $row) {
            $cancelled = !empty($row['delete_time']);
            $consumed  = !empty($row['consume_id']);
            foreach (['start_time', 'end_time', 'consume_date'] as $field) {
                $row[$field] = !empty($row[$field]) ? substr((string) $row[$field], 0, 16) : '';
            }
            $deleteTime = !empty($row['delete_time']) ? substr((string) $row['delete_time'], 0, 19) : '';
            $data[] = [
                $row['id'],
                $row['member_name'] ?? '',
                ($row['store_name'] ?? '') ?: '-',
                ($row['course_name'] ?? '') ?: '-',
                $row['start_time'],
                $row['end_time'],
                $cancelled ? '已取消' : ($consumed ? '已消课' : '已预约'),
                $row['consume_date'],
                $row['remark'] ?? '',
                !empty($row['create_time']) ? substr((string) $row['create_time'], 0, 19) : '',
                $cancelled ? $deleteTime : '',
            ];
        }
        return $data;
    }

    /** 企业列表筛选条件 */
    private static function enterpriseListQuery(array $params)
    {
        $keyword = trim((string) ($params['keyword'] ?? ''));
        $deleted = (int) ($params['deleted'] ?? 0);
        $storeId = (int) ($params['store_id'] ?? 0);

        $query = Db::name('fitness_enterprise')->alias('e')
            ->field('e.*, s.name AS store_name')
            ->join('fitness_store s', 'e.store_id = s.id', 'LEFT');
        if ($deleted === 1) {
            $query->whereNotNull('e.delete_time');
        } else {
            $query->whereNull('e.delete_time');
        }
        if ($keyword !== '') {
            $query->where('e.name|e.guild_name', 'like', '%' . $keyword . '%');
        }
        if ($storeId > 0) {
            $query->where('e.store_id', $storeId);
        }
        return $query;
    }

    /** 企业列表分片（学员数仅统计当前分片企业） */
    private static function enterpriseListChunk(array $params, int $offset, int $limit): array
    {
        $rows = self::enterpriseListQuery($params)
            ->order('e.id', 'desc')->limit($offset, $limit)->select()->toArray();

        $ids = array_column($rows, 'id');
        $studentCounts = [];
        if ($ids) {
            $studentCounts = Db::name('fitness_member')
                ->whereIn('enterprise_id', $ids)->whereNull('delete_time')
                ->group('enterprise_id')->column('COUNT(*)', 'enterprise_id');
        }

        $data = [];
        foreach ($rows as $row) {
            $data[] = [
                $row['id'],
                $row['name'] ?? '',
                $row['guild_name'] ?? '',
                $row['store_name'] ?? '',
                (int) ($studentCounts[$row['id']] ?? 0),
                $row['intro'] ?? '',
                $row['guild_intro'] ?? '',
                !empty($row['delete_time']) ? '禁用' : '启用',
                $row['create_time'] ?? '',
            ];
        }
        return $data;
    }

    /** 内容 CSV 筛选条件（与 ContentController::idList 一致） */
    private static function contentQuery(array $params)
    {
        $ids = $params['ids'] ?? [];
        if (!is_array($ids)) {
            $ids = explode(',', (string) $ids);
        }
        $ids = array_values(array_filter(array_map('intval', $ids)));

        $query = Db::name('content')->alias('c')
            ->field('c.*, cat.name as category_name')
            ->join('category cat', 'c.category_id = cat.id', 'LEFT')
            ->whereNull('c.delete_time');
        if ($ids) {
            $query->whereIn('c.id', $ids);
        }
        return $query;
    }

    /** 内容 CSV 分片（标签仅查当前分片内容） */
    private static function contentChunk(array $params, int $offset, int $limit): array
    {
        $rows = self::contentQuery($params)
            ->order('c.id', 'desc')->limit($offset, $limit)->select()->toArray();

        $tagMap = TagService::namesForContents(array_column($rows, 'id'));

        $data = [];
        foreach ($rows as $row) {
            $data[] = [
                $row['id'] ?? '',
                $row['title'] ?? '',
                $row['category_name'] ?? '',
                $row['author'] ?? '',
                implode(',', $tagMap[(int) $row['id']] ?? []),
                $row['summary'] ?? '',
                $row['content'] ?? '',
                ($row['status'] ?? 0) == 1 ? '已发布' : '草稿',
                $row['views'] ?? 0,
                $row['create_time'] ?? '',
                $row['publish_time'] ?? '',
            ];
        }
        return $data;
    }

    /** ids 参数可能是数组，也可能是逗号分隔字符串 */
    private static function idsOf(array $params): array
    {
        $ids = $params['ids'] ?? [];
        if (!is_array($ids)) {
            $ids = explode(',', (string) $ids);
        }
        return array_values(array_filter(array_map('intval', $ids)));
    }

    /** 领取链接对账表分片（列顺序由 PetClaimService::exportRowCells 统一维护） */
    private static function petClaimChunk(array $params, int $offset, int $limit): array
    {
        $rows = PetClaimService::exportQuery($params, self::idsOf($params))
            ->order('c.id', 'desc')->limit($offset, $limit)->select()->toArray();

        $baseUrl = (string) ($params['base_url'] ?? '');
        $now     = time();
        $data    = [];
        foreach ($rows as $row) {
            $data[] = PetClaimService::exportRowCells($row, $baseUrl, $now);
        }
        return $data;
    }

    /** 待领取链接纯文本分片：一行一条链接 */
    private static function petClaimLinkChunk(array $params, int $offset, int $limit): array
    {
        $rows = PetClaimService::linksQuery($params, self::idsOf($params))
            ->order('id', 'asc')->limit($offset, $limit)->select()->toArray();

        $baseUrl = (string) ($params['base_url'] ?? '');
        $data    = [];
        foreach ($rows as $row) {
            $data[] = [PetClaimService::link($baseUrl, (string) $row['token'])];
        }
        return $data;
    }

    /** 桌宠管理筛选条件（与 PetManageController::filterQuery 一致） */
    private static function petManageQuery(array $params)
    {
        $query = Db::name('pet')->alias('p')
            ->field('p.*, u.username, u.nickname, l.code AS license_code, l.status AS license_status, l.max_devices')
            ->join('user u', 'p.user_id = u.id', 'LEFT')
            // 激活码 1 宠 1 码（pet_license.pet_id 唯一），join 不会让行数翻倍
            ->join('pet_license l', 'l.pet_id = p.id', 'LEFT')
            ->whereNull('p.delete_time');

        $keyword = trim((string) ($params['keyword'] ?? ''));
        if ($keyword !== '') {
            $query->where('u.username|u.nickname|p.name|l.code', 'like', '%' . $keyword . '%');
        }

        $petType = trim((string) ($params['pet_type'] ?? ''));
        if ($petType !== '') {
            $query->where('p.pet_type', $petType);
        }

        $status = $params['status'] ?? '';
        if ($status !== '' && $status !== null) {
            $query->where('p.status', (int) $status);
        }

        return $query;
    }

    /** 桌宠管理分片（已绑定设备数只统计当前分片） */
    private static function petManageChunk(array $params, int $offset, int $limit): array
    {
        $rows = self::petManageQuery($params)
            ->order('p.id', 'desc')->limit($offset, $limit)->select()->toArray();

        $petIds = array_map('intval', array_column($rows, 'id'));
        $deviceCounts = [];
        if ($petIds) {
            $countRows = Db::name('pet_device')
                ->field('pet_id, COUNT(*) AS device_count')
                ->whereIn('pet_id', $petIds)
                ->where('status', 1)
                ->group('pet_id')
                ->select()->toArray();
            foreach ($countRows as $countRow) {
                $deviceCounts[(int) $countRow['pet_id']] = (int) $countRow['device_count'];
            }
        }

        $data = [];
        foreach ($rows as $row) {
            $data[] = [
                (int) $row['id'],
                (string) ($row['username'] ?? ''),
                (string) ($row['nickname'] ?? ''),
                (string) $row['name'],
                (string) $row['pet_type'],
                (string) ($row['template_key'] ?? ''),
                (int) $row['level'],
                (int) $row['exp'],
                (int) $row['hunger'],
                (int) $row['mood'],
                (int) $row['status'] === PetService::STATUS_NORMAL ? '正常' : '停用',
                (string) ($row['license_code'] ?? ''),
                (int) ($row['license_status'] ?? 0) === 1 ? '启用' : '停用',
                (int) ($row['max_devices'] ?? 0),
                $deviceCounts[(int) $row['id']] ?? 0,
                (string) ($row['create_time'] ?? ''),
            ];
        }
        return $data;
    }

    /** 桌宠词库筛选条件（与 PetWordController::filterQuery 一致） */
    private static function petWordQuery(array $params)
    {
        $query = Db::name('pet_word')->whereNull('delete_time');

        $keyword = trim((string) ($params['keyword'] ?? ''));
        if ($keyword !== '') {
            $query->where('content', 'like', '%' . $keyword . '%');
        }

        $petType = trim((string) ($params['pet_type'] ?? ''));
        if ($petType === '__all__') {
            $query->where('pet_type', '');
        } elseif ($petType !== '') {
            $query->where('pet_type', $petType);
        }

        $status = $params['status'] ?? '';
        if ($status !== '' && $status !== null) {
            $query->where('status', (int) $status);
        }

        return $query;
    }

    /** 桌宠词库分片 */
    private static function petWordChunk(array $params, int $offset, int $limit): array
    {
        $rows = self::petWordQuery($params)
            ->order('sort', 'desc')
            ->order('id', 'desc')
            ->limit($offset, $limit)
            ->select()->toArray();

        $data = [];
        foreach ($rows as $row) {
            $petType = trim((string) $row['pet_type']);
            $data[] = [
                (int) $row['id'],
                (string) $row['content'],
                $petType === '' ? '全部模板通用' : $petType,
                (int) $row['sort'],
                (int) $row['status'] === 1 ? '启用' : '停用',
                (string) ($row['create_time'] ?? ''),
            ];
        }
        return $data;
    }
}
