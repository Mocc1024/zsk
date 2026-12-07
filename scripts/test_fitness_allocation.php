<?php
declare(strict_types=1);

/**
 * 绩效分配回归：多课时绩效应按次数占用，而不是一条预约锁整条绩效。
 * 所有测试数据都在事务内创建并回滚，不污染数据库。
 *
 * 用法：php scripts/test_fitness_allocation.php
 */
$root = dirname(__DIR__);
require $root . '/vendor/autoload.php';

$app = new \think\App();
$app->initialize();

use app\service\FitnessCourseService;
use think\facade\Db;

$failed = 0;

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

$memberId = 990001;
$coachId = 990001;
$courseId = 990001;
$storeId = 1;
$now = date('Y-m-d H:i:s');

Db::startTrans();
try {
    $performanceId = (int) Db::name('fitness_performance')->insertGetId([
        'coach_id'    => $coachId,
        'member_id'   => $memberId,
        'store_id'    => $storeId,
        'course_id'   => $courseId,
        'perf_date'   => $now,
        'amount'      => 100.00,
        'lessons'     => 10,
        'reverse_of'  => 0,
        'create_time' => $now,
    ]);

    $allocated = FitnessCourseService::allocatePerformance($memberId, $coachId, $courseId);
    check(
        $allocated && (int) $allocated['id'] === $performanceId && (int) $allocated['remaining'] === 10,
        '未预约时 10 次全部可用',
        json_encode($allocated, JSON_UNESCAPED_UNICODE)
    );

    $bookingIds = [];
    for ($i = 0; $i < 10; $i++) {
        $day = strtotime('+' . ($i + 1) . ' day');
        $bookingIds[] = (int) Db::name('fitness_booking')->insertGetId([
            'coach_id'       => $coachId,
            'member_id'      => $memberId,
            'course_id'      => $courseId,
            'performance_id' => $performanceId,
            'start_time'     => date('Y-m-d 10:00:00', $day),
            'end_time'       => date('Y-m-d 11:00:00', $day),
            'remark'         => '',
            'create_time'    => $now,
            'update_time'    => $now,
            'delete_time'    => null,
        ]);

        if ($i === 0) {
            $allocated = FitnessCourseService::allocatePerformance($memberId, $coachId, $courseId);
            check(
                $allocated && (int) $allocated['id'] === $performanceId && (int) $allocated['remaining'] === 9,
                '预约 1 次后仍剩 9 次可约',
                json_encode($allocated, JSON_UNESCAPED_UNICODE)
            );
        }
    }

    $allocated = FitnessCourseService::allocatePerformance($memberId, $coachId, $courseId);
    check($allocated === null, '预约 10 次后不可再约', json_encode($allocated, JSON_UNESCAPED_UNICODE));

    Db::name('fitness_booking')->where('id', $bookingIds[0])->update([
        'delete_time' => $now,
        'update_time' => $now,
    ]);
    $allocated = FitnessCourseService::allocatePerformance($memberId, $coachId, $courseId);
    check(
        $allocated && (int) $allocated['remaining'] === 1,
        '取消 1 次预约后释放 1 次',
        json_encode($allocated, JSON_UNESCAPED_UNICODE)
    );

    Db::name('fitness_booking')->where('id', $bookingIds[1])->update([
        'delete_time' => $now,
        'update_time' => $now,
    ]);
    Db::name('fitness_lesson_consume')->insert([
        'member_id'      => $memberId,
        'booking_id'     => $bookingIds[1],
        'store_id'       => $storeId,
        'course_id'      => $courseId,
        'performance_id' => $performanceId,
        'consume_date'   => $now,
        'lessons'        => 1,
        'remark'         => '',
        'create_time'    => $now,
    ]);
    $allocated = FitnessCourseService::allocatePerformance($memberId, $coachId, $courseId);
    check(
        $allocated && (int) $allocated['remaining'] === 1,
        '消课 1 次不与预约重复扣减',
        json_encode($allocated, JSON_UNESCAPED_UNICODE)
    );
} catch (Throwable $e) {
    check(false, '绩效分配回归执行', $e->getMessage());
} finally {
    Db::rollback();
}

echo PHP_EOL . ($failed === 0 ? '全部通过' : "失败 {$failed} 项") . PHP_EOL;
exit($failed === 0 ? 0 : 1);
