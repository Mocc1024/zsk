<?php
declare (strict_types = 1);

/**
 * 全民健身导出回归探针（离线，无需启动 HTTP 服务）
 *
 * 校验：
 * 1. 12 种导出类型均有表头、count 不报错；
 * 2. 创建任务后轮询到成功，进度 100%，processed 与 total 一致；
 * 3. CSV 行数 = 表头 1 行 + 数据 total 行；
 * 4. 完成后重复查询状态不会重复写文件，也不轮换下载票据；
 * 5. 任务归属查询仅本人可见，创建限流生效；
 * 6. 停滞超过阈值的 WAITING 任务会被清理；
 * 7. 课程课时权限点已映射。
 *
 * 用法：php scripts/test_fitness_export.php
 * 退出码：全部通过 0，任一失败 1
 */

$root = dirname(__DIR__);
require $root . '/vendor/autoload.php';

$app = new \think\App();
$app->initialize();

use app\service\ExportRowProvider;
use app\service\ExportTaskService;
use think\facade\Db;

$failed = 0;
$taskId = 0;
$stalledId = 0;
$filePath = '';

function check(bool $ok, string $label, string $detail = ''): void
{
    global $failed;
    if ($ok) {
        echo "√ {$label}" . PHP_EOL;
        return;
    }
    $failed++;
    echo "× {$label}" . ($detail !== '' ? ' — ' . $detail : '') . PHP_EOL;
}

function csvRows(string $path): int
{
    if (!is_file($path)) {
        return -1;
    }
    $handle = fopen($path, 'rb');
    if (!$handle) {
        return -1;
    }
    $rows = 0;
    while (fgetcsv($handle) !== false) {
        $rows++;
    }
    fclose($handle);
    return $rows;
}

$types = [
    'fitness_store_list', 'fitness_store_performance', 'fitness_store_card',
    'fitness_coach_list', 'fitness_coach_performance',
    'fitness_member_list', 'fitness_member_lesson_detail', 'fitness_member_consume', 'fitness_member_card',
    'fitness_booking', 'fitness_enterprise_list', 'content_csv',
];

try {
    foreach ($types as $type) {
        $headers = ExportRowProvider::headers($type);
        $count = ExportRowProvider::count($type, []);
        check(count($headers) > 0 && $count >= 0, " provider: {$type}", 'headers=' . count($headers) . ', count=' . $count);
    }
} catch (Throwable $e) {
    check(false, 'provider count 全部类型', $e->getMessage());
}

try {
    $taskId = ExportTaskService::create(1, 'content_csv', [], 'regression.csv');
    check(ExportTaskService::createLimitError(1) !== null, '创建限流生效');
    check(ExportTaskService::taskForUser($taskId, 1) !== null, '任务归属：本人可见');
    check(ExportTaskService::taskForUser($taskId, 2) === null, '任务归属：他人不可见');
    for ($i = 0; $i < 120; $i++) {
        $status = ExportTaskService::status($taskId, 1);
        if ($status['status'] === ExportTaskService::STATUS_SUCCESS || $status['status'] === ExportTaskService::STATUS_FAILED) {
            break;
        }
    }
    check($status['status'] === ExportTaskService::STATUS_SUCCESS, '任务执行成功', json_encode($status, JSON_UNESCAPED_UNICODE));
    check((int) $status['percent'] === 100, '进度为 100%');
    check((int) $status['processed'] === (int) $status['total'], 'processed 与 total 一致');

    $task = Db::name('export_task')->where('id', $taskId)->find();
    $filePath = (string) ($task['file_path'] ?? '');
    $tokenBefore = (string) ($task['download_token'] ?? '');
    check(is_file($filePath), '导出文件存在');

    $expected = (int) $status['total'] + 1;
    check(csvRows($filePath) === $expected, 'CSV 行数正确', 'expected=' . $expected . ', actual=' . csvRows($filePath));

    ExportTaskService::status($taskId, 1);
    check(csvRows($filePath) === $expected, '重复查询不重复写文件');
    $taskAfter = Db::name('export_task')->where('id', $taskId)->find();
    check($tokenBefore !== '' && (string) $taskAfter['download_token'] === $tokenBefore, '重复查询不轮换下载票据');

    $stalledId = Db::name('export_task')->insertGetId([
        'user_id'    => 999999,
        'type'       => 'content_csv',
        'params'     => '[]',
        'filename'   => 'stalled.csv',
        'file_path'  => '',
        'status'     => ExportTaskService::STATUS_WAITING,
        'total'      => 0,
        'processed'  => 0,
        'percent'    => 0,
        'error'      => '',
        'processing_until'      => null,
        'download_token'        => '',
        'download_token_expire' => null,
        'create_time' => date('Y-m-d H:i:s', time() - 2 * 86400),
        'update_time' => date('Y-m-d H:i:s', time() - 2 * 86400),
        'finish_time' => null,
    ]);
    ExportTaskService::cleanup(24);
    check(Db::name('export_task')->where('id', $stalledId)->find() === null, '停滞任务被清理');
} catch (Throwable $e) {
    check(false, '导出任务端到端', $e->getMessage());
}

$routes = include $root . '/config/auth_route.php';
$hasCourseView = false;
foreach ($routes as $rule) {
    if (($rule[0] ?? '') === 'GET' && ($rule[1] ?? '') === 'api/fitness/course-type/options' && ($rule[2] ?? '') === 'fitness.course.view') {
        $hasCourseView = true;
        break;
    }
}
check($hasCourseView, '课程课时权限点已映射');

// 清理探针数据
if ($taskId > 0) {
    Db::name('export_task')->where('id', $taskId)->delete();
}
if ($stalledId > 0) {
    Db::name('export_task')->where('id', $stalledId)->delete();
}
if ($filePath !== '' && is_file($filePath)) {
    @unlink($filePath);
}

echo PHP_EOL . ($failed === 0 ? '全部通过' : "失败 {$failed} 项") . PHP_EOL;
exit($failed === 0 ? 0 : 1);
