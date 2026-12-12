<?php
declare(strict_types=1);

namespace app\service;

use think\facade\Db;

/**
 * 异步导出任务：轮询驱动分片生成，避免一次性加载全部数据到内存。
 *
 * 并发约定：每个任务用 processing_until 做租约（默认 60 秒）。
 * 只有 WAITING，或租约为空/已过期的 RUNNING 任务才能被再次领取；
 * 每一片处理结束都会立即释放租约，多个标签页轮询不会重复写同一分片。
 */
class ExportTaskService
{
    public const STATUS_WAITING = 0;
    public const STATUS_RUNNING = 1;
    public const STATUS_SUCCESS = 2;
    public const STATUS_FAILED  = 3;

    /** 每次轮询最多处理的行数 */
    private const CHUNK_SIZE = 500;
    private const TABLE = 'export_task';

    /** 分片处理租约时长（秒），超时后允许其它请求接管 */
    private const LEASE_SECONDS = 60;

    /** 下载票据有效期（秒）：30 分钟，过期需重新进入页面发起任务 */
    private const TOKEN_TTL_SECONDS = 1800;

    /** 同一管理员最多同时存在的未完成任务数 */
    private const MAX_PENDING_TASKS_PER_USER = 3;

    /** 同一管理员两次创建任务的最小间隔（秒） */
    private const MIN_CREATE_INTERVAL_SECONDS = 3;

    private const TYPE_LESSON_DETAIL = 'fitness_member_lesson_detail';

    /**
     * 非 CSV 交付类型
     *
     * xlsx：处理过程中把每行写成 JSONL 缓存（task_x.rows），完成时用 XlsxWriter 整本生成，
     *       这样既有真实进度，又能保留表头样式/列宽/文本单元格；
     * txt：直接按行写文本，完成后就是最终文件。
     * 未列出的类型仍走原来的 CSV 流式追加。
     */
    private const RICH_FORMATS = [
        'pet_claim_list'  => ['format' => 'xlsx', 'sheet' => '领取链接'],
        'pet_manage_list' => ['format' => 'xlsx', 'sheet' => '桌宠'],
        'pet_word_list'   => ['format' => 'xlsx', 'sheet' => '词库'],
        'pet_claim_links' => ['format' => 'txt'],
    ];

    /** 任务产物扩展名：csv / xlsx / txt */
    public static function extensionForType(string $type): string
    {
        return (string) (self::RICH_FORMATS[$type]['format'] ?? 'csv');
    }

    /** 创建前的限流校验；返回错误文案或 null */
    public static function createLimitError(int $userId): ?string
    {
        // 先清理过期任务，避免停滞任务占住未完成名额
        self::maybeCleanup();

        $pending = Db::name(self::TABLE)
            ->where('user_id', $userId)
            ->whereIn('status', [self::STATUS_WAITING, self::STATUS_RUNNING])
            ->count();
        if ($pending >= self::MAX_PENDING_TASKS_PER_USER) {
            return '未完成导出任务过多，请等待当前任务完成后再试';
        }

        $last = Db::name(self::TABLE)
            ->where('user_id', $userId)
            ->order('id', 'desc')
            ->find();
        if ($last && strtotime((string) $last['create_time']) + self::MIN_CREATE_INTERVAL_SECONDS > time()) {
            return '导出操作过于频繁，请稍后再试';
        }

        return null;
    }

    public static function create(int $userId, string $type, array $params, string $filename): int
    {
        // 低频清理：每小时最多触发一次，不额外引入 cron
        self::maybeCleanup();

        $now = date('Y-m-d H:i:s');
        return (int) Db::name(self::TABLE)->insertGetId([
            'user_id'    => $userId,
            'type'       => $type,
            'params'     => json_encode($params, JSON_UNESCAPED_UNICODE),
            'filename'   => $filename,
            'file_path'  => '',
            'status'     => self::STATUS_WAITING,
            'total'      => 0,
            'processed'  => 0,
            'percent'    => 0,
            'error'      => '',
            'processing_until'     => null,
            'download_token'       => '',
            'download_token_expire'=> null,
            'create_time' => $now,
            'update_time' => $now,
            'finish_time' => null,
        ]);
    }

    /** 前端轮询超时后主动把任务标记为失败（仅发起人可操作） */
    public static function markFailed(int $taskId, int $userId, string $message): bool
    {
        $task = self::findForUser($taskId, $userId);
        if (!$task || !in_array((int) $task['status'], [self::STATUS_WAITING, self::STATUS_RUNNING], true)) {
            return false;
        }
        self::fail($taskId, $message);
        return true;
    }

    /**
     * 清理过期任务及文件。
     * 已完成/失败任务按完成时间清理；停滞的 WAITING/RUNNING 任务按最后更新时间清理，
     * 避免进程异常退出后 CSV 与课时缓存永久残留。
     */
    public static function cleanup(int $olderThanHours = 24): int
    {
        $hours = max(1, $olderThanHours);
        $threshold = date('Y-m-d H:i:s', time() - $hours * 3600);

        $finished = Db::name(self::TABLE)
            ->whereIn('status', [self::STATUS_SUCCESS, self::STATUS_FAILED])
            ->where(function ($query) use ($threshold) {
                $query->where('finish_time', '<', $threshold)
                    ->whereOr(function ($nested) use ($threshold) {
                        $nested->whereNull('finish_time')->where('update_time', '<', $threshold);
                    });
            })
            ->field('id, file_path')
            ->select()->toArray();

        $stalled = Db::name(self::TABLE)
            ->whereIn('status', [self::STATUS_WAITING, self::STATUS_RUNNING])
            ->where('update_time', '<', $threshold)
            ->field('id, file_path')
            ->select()->toArray();

        $rows = array_merge($finished, $stalled);
        foreach ($rows as $row) {
            $id = (int) $row['id'];
            $path = (string) ($row['file_path'] ?? '');
            if ($path !== '' && is_file($path)) {
                @unlink($path);
            }
            self::deleteLessonCache($id);
            Db::name(self::TABLE)->where('id', $id)->delete();
        }
        return count($rows);
    }

    /** 查询任务状态；未完成任务在拿到租约后顺带处理一片 */
    public static function status(int $taskId, int $userId): ?array
    {
        $task = self::findForUser($taskId, $userId);
        if (!$task) {
            return null;
        }

        $status = (int) $task['status'];
        if ($status === self::STATUS_WAITING || $status === self::STATUS_RUNNING) {
            self::processOnce($task);
            $task = self::findForUser($taskId, $userId);
        }

        return self::publicStatus($task);
    }

    public static function publicStatus(array $task): array
    {
        return [
            'task_id'   => (int) $task['id'],
            'status'    => (int) $task['status'],
            'percent'   => (int) $task['percent'],
            'total'     => (int) $task['total'],
            'processed' => (int) $task['processed'],
            'filename'  => (string) $task['filename'],
            'error'     => (string) ($task['error'] ?? ''),
            'download_token' => self::validToken($task),
        ];
    }

    /**
     * 成功任务的文件信息，供下载接口使用。
     * $ticket 为任务成功时签发的 download_token，不接受 JWT 直接作为文件票据。
     */
    public static function fileForUser(int $taskId, int $userId, string $ticket): ?array
    {
        $task = self::findForUser($taskId, $userId);
        if (!$task || (int) $task['status'] !== self::STATUS_SUCCESS) {
            return null;
        }
        $token = self::validToken($task);
        if ($token === '' || $ticket === '' || !hash_equals($token, $ticket)) {
            return null;
        }
        $path = (string) ($task['file_path'] ?? '');
        if ($path === '' || !is_file($path)) {
            return null;
        }
        return ['path' => $path, 'filename' => (string) $task['filename']];
    }

    private static function validToken(array $task): string
    {
        if ((int) ($task['status'] ?? -1) !== self::STATUS_SUCCESS) {
            return '';
        }
        $token = (string) ($task['download_token'] ?? '');
        if ($token === '') {
            return '';
        }
        $expire = (string) ($task['download_token_expire'] ?? '');
        if ($expire !== '' && strtotime($expire) < time()) {
            return '';
        }
        return $token;
    }

    /** 领取租约，然后只处理一片；任一步骤失败都释放租约 */
    private static function processOnce(array $task): void
    {
        $taskId = (int) $task['id'];
        $now = date('Y-m-d H:i:s');
        $leaseUntil = date('Y-m-d H:i:s', time() + self::LEASE_SECONDS);

        $claimed = Db::name(self::TABLE)
            ->where('id', $taskId)
            ->whereIn('status', [self::STATUS_WAITING, self::STATUS_RUNNING])
            ->where(function ($query) {
                $query->whereNull('processing_until')
                    ->whereOr('processing_until', '<=', date('Y-m-d H:i:s'));
            })
            ->update([
                'status'           => self::STATUS_RUNNING,
                'processing_until' => $leaseUntil,
                'update_time'      => $now,
            ]);
        if (!$claimed) {
            // 其它标签页已领取租约或任务已结束，本轮只返回当前进度
            return;
        }

        $task = self::findById($taskId);
        if (!$task) {
            return;
        }

        try {
            // 课时明细由服务一次性算好，按任务缓存，避免每片重复 N+1 查询
            ExportRowProvider::setLessonDetailCache(self::loadLessonCache($taskId));

            $params = self::paramsOf($task);
            $format = self::extensionForType((string) $task['type']);

            if ((string) ($task['file_path'] ?? '') === '') {
                $total = ExportRowProvider::count((string) $task['type'], $params);
                $ext = $format === 'csv' ? 'csv' : ($format === 'txt' ? 'txt' : 'rows');
                $path = self::dir() . DIRECTORY_SEPARATOR . 'task_' . $taskId . '.' . $ext;
                if (is_file($path)) {
                    @unlink($path);
                }
                $handle = fopen($path, 'wb');
                if (!$handle) {
                    throw new \RuntimeException('导出文件创建失败');
                }
                if ($format === 'csv') {
                    fwrite($handle, "\xEF\xBB\xBF");
                    fputcsv($handle, array_map([self::class, 'csvCell'], ExportRowProvider::headers((string) $task['type'])));
                }
                fclose($handle);

                Db::name(self::TABLE)->where('id', $taskId)->update([
                    'total'      => $total,
                    'file_path'  => $path,
                    'update_time' => $now,
                ]);

                $task = self::findById($taskId);
                if (!$task) {
                    return;
                }
                if ((int) $task['total'] <= 0) {
                    // CSV 允许导出空表（只有表头）；xlsx/txt 空文件没有意义，直接失败
                    if ($format === 'csv') {
                        self::finish($taskId);
                    } else {
                        self::fail($taskId, '当前筛选条件下没有可导出的记录');
                    }
                    return;
                }
            }

            $total = (int) $task['total'];
            $offset = (int) $task['processed'];
            $path = (string) ($task['file_path'] ?? '');

            if ($path === '' || !is_file($path)) {
                self::fail($taskId, '导出文件不存在');
                return;
            }

            $rows = ExportRowProvider::chunk((string) $task['type'], $params, $offset, self::CHUNK_SIZE);
            if (!$rows) {
                self::finish($taskId);
                return;
            }

            $handle = fopen($path, 'ab');
            if (!$handle) {
                throw new \RuntimeException('导出文件打开失败');
            }
            foreach ($rows as $row) {
                if ($format === 'csv') {
                    fputcsv($handle, array_map([self::class, 'csvCell'], $row));
                } elseif ($format === 'txt') {
                    fwrite($handle, (string) ($row[0] ?? '') . "\n");
                } else {
                    // xlsx：先落 JSONL，完成时整本生成，避免边写边改压缩包
                    fwrite($handle, json_encode(array_values($row), JSON_UNESCAPED_UNICODE | JSON_INVALID_UTF8_SUBSTITUTE) . "\n");
                }
            }
            fclose($handle);

            $processed = $offset + count($rows);
            $percent = $total > 0 ? (int) floor($processed * 100 / $total) : 100;
            if ($percent > 100) {
                $percent = 100;
            }

            $done = $processed >= $total;
            Db::name(self::TABLE)->where('id', $taskId)->update([
                'processed'   => $processed,
                'percent'     => $done ? 100 : $percent,
                // 一片写完立刻释放租约；下一片由下一次轮询重新领取
                'processing_until' => null,
                'update_time' => date('Y-m-d H:i:s'),
            ]);
            if ($done) {
                self::finish($taskId);
            }
        } catch (\Throwable $e) {
            self::fail($taskId, $e->getMessage());
        } finally {
            try {
                self::persistLessonCache($taskId, ExportRowProvider::lessonDetailCache());
            } catch (\Throwable $ignore) {
                // 缓存持久化失败不影响任务本身
            }
            ExportRowProvider::clearLessonDetailCache();
        }
    }

    /**
     * CSV 公式注入防护。
     * 只对「字符串」且首字符为 = + - @ Tab CR 的值加单引号；
     * -12 / -12.50 这类纯数字负数（数据库金额常以字符串返回）保持原样，避免破坏合法业务数据。
     */
    private static function csvCell($value): string
    {
        if (!is_string($value)) {
            return is_scalar($value) ? (string) $value : '';
        }
        if ($value === '') {
            return '';
        }
        $first = $value[0];
        if (!in_array($first, ['=', '+', '-', '@', "\t", "\r"], true)) {
            return $value;
        }
        if (preg_match('/^-\d+(?:\.\d+)?$/', $value) === 1) {
            return $value;
        }
        return "'" . $value;
    }

    private static function finish(int $taskId): void
    {
        $task = self::findById($taskId);
        if (!$task) {
            return;
        }
        $status = (int) $task['status'];
        if ($status === self::STATUS_SUCCESS || $status === self::STATUS_FAILED) {
            // 并发轮询下另一个请求已完成/失败，不能覆盖已签发的票据
            return;
        }
        $path = (string) ($task['file_path'] ?? '');
        if ($path === '' || !is_file($path)) {
            self::fail($taskId, '导出文件生成失败');
            return;
        }

        // xlsx 类型此时 file_path 还是 .rows 行缓存，先合成真正的表格
        $rowsPath = '';
        if (self::extensionForType((string) $task['type']) === 'xlsx') {
            $xlsxPath = self::buildXlsx($task, $path);
            if ($xlsxPath === null) {
                self::fail($taskId, '导出文件生成失败');
                return;
            }
            $rowsPath = $path;
            $path     = $xlsxPath;
        }

        $token = bin2hex(random_bytes(24));
        $now = date('Y-m-d H:i:s');
        // 条件更新保证多个并发 finish 只有一个能签发票据
        $updated = Db::name(self::TABLE)
            ->where('id', $taskId)
            ->whereIn('status', [self::STATUS_WAITING, self::STATUS_RUNNING])
            ->update([
                'status'      => self::STATUS_SUCCESS,
                'percent'     => 100,
                'processed'   => (int) $task['total'],
                'file_path'   => $path,
                'error'       => '',
                'processing_until'      => null,
                'download_token'        => $token,
                'download_token_expire' => date('Y-m-d H:i:s', time() + self::TOKEN_TTL_SECONDS),
                'update_time' => $now,
                'finish_time' => $now,
            ]);
        if (!$updated) {
            // 另一请求已先完成，保留其票据
            return;
        }
        if ($rowsPath !== '' && is_file($rowsPath)) {
            @unlink($rowsPath);
        }
    }

    /**
     * 把 JSONL 行缓存合成 .xlsx
     *
     * 只读一次行缓存、一次生成，返回最终文件路径；失败返回 null，由调用方置失败。
     */
    private static function buildXlsx(array $task, string $rowsPath): ?string
    {
        $type = (string) $task['type'];

        $handle = fopen($rowsPath, 'rb');
        if (!$handle) {
            return null;
        }
        $rows = [];
        while (($line = fgets($handle)) !== false) {
            $line = trim($line);
            if ($line === '') {
                continue;
            }
            $cells = json_decode($line, true);
            if (is_array($cells)) {
                $rows[] = $cells;
            }
        }
        fclose($handle);

        $sheet = (string) (self::RICH_FORMATS[$type]['sheet'] ?? 'Sheet1');
        $final = substr($rowsPath, -5) === '.rows'
            ? substr($rowsPath, 0, -5) . '.xlsx'
            : $rowsPath . '.xlsx';

        try {
            $binary = XlsxWriter::build(
                ExportRowProvider::headers($type),
                $rows,
                $sheet,
                ExportRowProvider::widths($type)
            );
        } catch (\Throwable $e) {
            return null;
        }

        if (file_put_contents($final, $binary) === false) {
            return null;
        }
        return $final;
    }

    private static function fail(int $taskId, string $message): void
    {
        $task = self::findById($taskId);
        if ($task && !empty($task['file_path']) && is_file($task['file_path'])) {
            @unlink($task['file_path']);
        }
        try {
            self::deleteLessonCache($taskId);
        } catch (\Throwable $ignore) {
            // 缓存清理失败不影响失败状态落库
        }
        Db::name(self::TABLE)->where('id', $taskId)->update([
            'status'      => self::STATUS_FAILED,
            'error'       => mb_substr($message, 0, 200),
            'processing_until'      => null,
            'download_token'        => '',
            'download_token_expire' => null,
            'update_time' => date('Y-m-d H:i:s'),
            'finish_time' => date('Y-m-d H:i:s'),
        ]);
    }

    private static function paramsOf(array $task): array
    {
        $params = json_decode((string) ($task['params'] ?? ''), true);
        return is_array($params) ? $params : [];
    }

    /** 供控制器复核任务类型权限；仅返回发起人自己的任务 */
    public static function taskForUser(int $taskId, int $userId): ?array
    {
        return self::findForUser($taskId, $userId);
    }

    private static function findForUser(int $taskId, int $userId): ?array
    {
        $row = Db::name(self::TABLE)->where('id', $taskId)->where('user_id', $userId)->find();
        return self::toArray($row);
    }

    private static function findById(int $taskId): ?array
    {
        $row = Db::name(self::TABLE)->where('id', $taskId)->find();
        return self::toArray($row);
    }

    private static function toArray($row): ?array
    {
        if (!$row) {
            return null;
        }
        return is_array($row) ? $row : $row->toArray();
    }

    private static function dir(): string
    {
        $dir = app()->getRuntimePath() . 'export';
        if (!is_dir($dir) && !mkdir($dir, 0755, true) && !is_dir($dir)) {
            throw new \RuntimeException('导出目录创建失败');
        }
        return $dir;
    }

    private static function lessonCachePath(int $taskId): string
    {
        return self::dir() . DIRECTORY_SEPARATOR . 'task_' . $taskId . '.lesson.json';
    }

    private static function loadLessonCache(int $taskId): array
    {
        $path = self::lessonCachePath($taskId);
        if (!is_file($path)) {
            return [];
        }
        $data = json_decode((string) file_get_contents($path), true);
        return is_array($data) ? $data : [];
    }

    private static function persistLessonCache(int $taskId, array $cache): void
    {
        $task = self::findById($taskId);
        if (!$task || (string) $task['type'] !== self::TYPE_LESSON_DETAIL) {
            return;
        }
        if ((int) $task['status'] !== self::STATUS_RUNNING) {
            // 成功/失败后不再需要缓存
            self::deleteLessonCache($taskId);
            return;
        }
        if (!$cache) {
            return;
        }
        @file_put_contents(
            self::lessonCachePath($taskId),
            json_encode($cache, JSON_UNESCAPED_UNICODE),
            LOCK_EX
        );
    }

    private static function deleteLessonCache(int $taskId): void
    {
        $path = self::lessonCachePath($taskId);
        if (is_file($path)) {
            @unlink($path);
        }
    }

    /** 每小时最多触发一次过期任务清理 */
    private static function maybeCleanup(): void
    {
        try {
            $marker = self::dir() . DIRECTORY_SEPARATOR . '.last_cleanup';
            if (is_file($marker) && time() - (int) filemtime($marker) < 3600) {
                return;
            }
            @file_put_contents($marker, date('Y-m-d H:i:s'), LOCK_EX);
            self::cleanup(24);
        } catch (\Throwable $e) {
            // 清理失败不影响创建任务
        }
    }
}
