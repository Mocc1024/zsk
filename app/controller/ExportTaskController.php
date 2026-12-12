<?php
declare(strict_types=1);

namespace app\controller;

use app\BaseController;
use app\service\Context;
use app\service\ExportTaskService;
use think\facade\Db;

/**
 * 异步导出任务接口：创建任务、查询真实进度、流式下载文件。
 */
class ExportTaskController extends BaseController
{
    /** 导出类型 → 所需权限点 */
    private const PERMISSION_MAP = [
        'fitness_store_list'          => 'fitness.store.list',
        'fitness_store_performance'   => 'fitness.store.list',
        'fitness_store_card'          => 'fitness.store.list',
        'fitness_coach_list'          => 'fitness.coach.list',
        'fitness_coach_performance'   => 'fitness.coach.performance',
        'fitness_member_list'         => 'fitness.member.list',
        'fitness_member_lesson_detail'=> 'fitness.member.list',
        'fitness_member_consume'      => 'fitness.member.consume',
        'fitness_member_card'         => 'fitness.member.card',
        'fitness_booking'             => 'fitness.booking.list',
        'fitness_enterprise_list'     => 'fitness.enterprise.list',
        'content_csv'                 => 'content.export',
        'pet_claim_list'              => 'pet.claim.export',
        'pet_claim_links'             => 'pet.claim.export',
        'pet_manage_list'             => 'pet.list',
        'pet_word_list'               => 'pet.word.list',
    ];

    /**
     * 必须存在且未删除的资源：参数名 => 表名。
     * 这些是「按单个资源导出」的入口；列表类导出只校验可选筛选参数。
     */
    private const REQUIRED_RESOURCES = [
        'fitness_store_performance'   => ['id', 'fitness_store'],
        'fitness_store_card'          => ['id', 'fitness_store'],
        'fitness_coach_performance'   => ['id', 'fitness_coach'],
        'fitness_booking'             => ['coach_id', 'fitness_coach'],
        'fitness_member_lesson_detail'=> ['id', 'fitness_member'],
        'fitness_member_consume'      => ['id', 'fitness_member'],
        'fitness_member_card'         => ['id', 'fitness_member'],
    ];

    /** 可选筛选资源：传了就校验存在且未删除，不传则跳过 */
    private const OPTIONAL_RESOURCES = [
        ['store_id', 'fitness_store'],
        ['coach_id', 'fitness_coach'],
        ['member_id', 'fitness_member'],
    ];

    /** 创建导出任务 */
    public function create()
    {
        $data = $this->params();
        $type = trim((string) ($data['type'] ?? ''));
        if (!isset(self::PERMISSION_MAP[$type])) {
            return $this->fail('未知的导出类型');
        }
        $this->checkPermission(self::PERMISSION_MAP[$type]);

        $params = $data['params'] ?? [];
        if (!is_array($params)) {
            $params = [];
        }
        // 领取链接需要拼完整域名；前端不该关心部署域名，由服务端补
        if (in_array($type, ['pet_claim_list', 'pet_claim_links'], true)) {
            $params['base_url'] = $this->request->domain();
        }

        $filename = trim((string) ($data['filename'] ?? '导出文件.csv'));
        if ($filename === '') {
            $filename = '导出文件';
        }
        // 扩展名由导出类型决定，前端传什么后缀都纠正成正确的那种
        $filename = basename($filename);
        $filename = (string) preg_replace('/\.[A-Za-z0-9]{1,8}$/', '', $filename);
        $filename .= '.' . ExportTaskService::extensionForType($type);

        $resourceError = $this->validateResources($type, $params);
        if ($resourceError !== null) {
            return $this->fail($resourceError);
        }

        $userId = Context::adminId();
        $limitError = ExportTaskService::createLimitError($userId);
        if ($limitError !== null) {
            return $this->fail($limitError);
        }

        $taskId = ExportTaskService::create($userId, $type, $params, $filename);
        $status = ExportTaskService::status($taskId, $userId);

        $this->log('export', 'create', '创建导出任务 #' . $taskId . '：' . $type);
        return $this->success($status, '导出任务已创建');
    }

    /** 查询进度；未完成任务会在此处处理下一片 */
    public function status($id = 0)
    {
        $taskId = (int) ($id ?: $this->input('task_id', 0));
        if (!$this->loadTaskForPermission($taskId)) {
            return $this->fail('导出任务不存在或已失效', 1, null, 404);
        }
        $status = ExportTaskService::status($taskId, Context::adminId());
        if (!$status) {
            return $this->fail('导出任务不存在或已失效', 1, null, 404);
        }
        return $this->success($status);
    }

    /** 前端轮询超时：主动失败并释放文件/租约 */
    public function markFailed($id = 0)
    {
        $taskId = (int) ($id ?: $this->input('task_id', 0));
        if (!$this->loadTaskForPermission($taskId)) {
            return $this->fail('导出任务不存在或已失效', 1, null, 404);
        }
        ExportTaskService::markFailed($taskId, Context::adminId(), '导出轮询超时，任务已取消');
        return $this->success(['task_id' => $taskId]);
    }

    /**
     * 流式下载已完成的文件，不把文件整段读入内存。
     * URL 里只带短 TTL 的 download_token；JWT 仍由 Authorization 头传入，
     * 中间件识别登录用户后再由服务校验「票据 + 当前用户 + 任务成功」。
     */
    public function download($id = 0)
    {
        $taskId = (int) ($id ?: $this->input('task_id', 0));
        if (!$this->loadTaskForPermission($taskId)) {
            return $this->fail('导出任务不存在或已失效', 1, null, 404);
        }
        $ticket = trim((string) ($this->input('download_token', '') ?: $this->input('download', '')));
        if ($ticket === '') {
            return $this->fail('下载凭证缺失或已过期', 1, null, 403);
        }
        $file = ExportTaskService::fileForUser($taskId, Context::adminId(), $ticket);
        if (!$file) {
            return $this->fail('下载凭证无效或导出文件不存在', 1, null, 404);
        }

        $path = $file['path'];
        $filename = str_replace(["\r", "\n", '"'], '', basename($file['filename']));
        $encoded = rawurlencode($filename);

        // 按产物后缀给正确的 MIME，浏览器才不会把 xlsx 当成 csv
        $ext = strtolower((string) pathinfo($filename, PATHINFO_EXTENSION));
        $mimeMap = [
            'xlsx' => 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
            'txt'  => 'text/plain; charset=utf-8',
        ];
        $mime = $mimeMap[$ext] ?? 'text/csv; charset=utf-8';
        $fallback = 'export.' . ($ext !== '' ? $ext : 'csv');

        while (ob_get_level() > 0) {
            ob_end_clean();
        }

        header('Content-Type: ' . $mime);
        header('Content-Disposition: attachment; filename="' . $fallback . '"; filename*=UTF-8\'\'' . $encoded);
        header('Content-Length: ' . filesize($path));
        header('Cache-Control: no-store, no-cache, must-revalidate');
        header('Pragma: public');

        $handle = fopen($path, 'rb');
        if (!$handle) {
            return $this->fail('导出文件打开失败', 1, null, 500);
        }
        fpassthru($handle);
        fclose($handle);
        exit;
    }

    /** 按任务归属和导出类型复核权限；无权限时由 checkPermission 抛出 403 */
    private function loadTaskForPermission(int $taskId): ?array
    {
        $task = ExportTaskService::taskForUser($taskId, Context::adminId());
        if (!$task) {
            return null;
        }
        $type = (string) ($task['type'] ?? '');
        if (!isset(self::PERMISSION_MAP[$type])) {
            return null;
        }
        $this->checkPermission(self::PERMISSION_MAP[$type]);
        return $task;
    }

    /** 校验 id/coach_id 等指向的资源存在且未删除；返回错误文案或 null */
    private function validateResources(string $type, array $params): ?string
    {
        $checks = [];
        if (isset(self::REQUIRED_RESOURCES[$type])) {
            $checks[] = self::REQUIRED_RESOURCES[$type];
        }
        foreach (self::OPTIONAL_RESOURCES as $check) {
            // 必填项已经校验过，避免重复查询
            if (isset(self::REQUIRED_RESOURCES[$type])
                && self::REQUIRED_RESOURCES[$type][0] === $check[0]) {
                continue;
            }
            $checks[] = $check;
        }

        $labels = [
            'fitness_store'  => '门店',
            'fitness_coach'  => '教练',
            'fitness_member' => '会员',
        ];
        foreach ($checks as [$key, $table]) {
            $value = (int) ($params[$key] ?? 0);
            $required = isset(self::REQUIRED_RESOURCES[$type])
                && self::REQUIRED_RESOURCES[$type][0] === $key;
            if ($value <= 0) {
                if ($required) {
                    return '请选择要导出的' . ($labels[$table] ?? '资源');
                }
                continue;
            }
            $query = Db::name($table)->where('id', $value);
            if (in_array($table, ['fitness_store', 'fitness_coach', 'fitness_member'], true)) {
                $query->whereNull('delete_time');
            }
            if (!$query->find()) {
                return '要导出的' . ($labels[$table] ?? '资源') . '不存在或已删除';
            }
        }
        return null;
    }
}
