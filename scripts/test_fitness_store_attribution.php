<?php
declare(strict_types=1);

/**
 * 跨门店归属回归：教练/企业/会员分别属于不同门店时允许绑定；
 * 消课记录归教练门店，企业改门店不回写会员门店；
 * 会员卡可按门店办理，“最晚卡到期”按门店分别展示。
 * 所有数据都在事务内创建并回滚，不污染数据库。
 *
 * 用法：php scripts/test_fitness_store_attribution.php
 */
$root = dirname(__DIR__);
require $root . '/vendor/autoload.php';

$app = new \think\App();
$app->initialize();

use app\service\FitnessService;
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

class TestMemberController extends \app\controller\FitnessMemberController
{
    protected function checkPermission(string $key): void
    {
    }

    protected function log(string $module, string $action, string $description): void
    {
    }

    public function withParams(array $data): void
    {
        $this->request->setRoute($data);
    }
}

class TestEnterpriseController extends \app\controller\FitnessEnterpriseController
{
    protected function checkPermission(string $key): void
    {
    }

    protected function log(string $module, string $action, string $description): void
    {
    }

    public function withParams(array $data): void
    {
        $this->request->setRoute($data);
    }
}

function responseData($response): array
{
    $data = $response->getData();
    return is_array($data) ? $data : [];
}

$coachStoreId = 990001;
$memberStoreId = 990002;
$thirdStoreId = 990003;
$now = date('Y-m-d H:i:s');

Db::startTrans();
try {
    foreach ([$coachStoreId, $memberStoreId, $thirdStoreId] as $storeId) {
        Db::name('fitness_store')->insert([
            'id' => $storeId,
            'name' => '回归门店 ' . $storeId,
            'address' => '',
            'status' => 1,
            'sort' => 0,
            'create_time' => $now,
            'update_time' => $now,
        ]);
    }

    $coachId = (int) Db::name('fitness_coach')->insertGetId([
        'user_id' => 990001,
        'name' => '回归教练',
        'mobile' => '13900000001',
        'store_id' => $coachStoreId,
        'status' => 1,
        'create_time' => $now,
        'update_time' => $now,
    ]);
    $memberId = (int) Db::name('fitness_member')->insertGetId([
        'user_id' => 990002,
        'name' => '回归会员',
        'mobile' => '13900000002',
        'store_id' => $memberStoreId,
        'lesson_balance' => 1,
        'create_time' => $now,
        'update_time' => $now,
    ]);

    Db::name('fitness_member_coach')->insert([
        'member_id' => $memberId,
        'coach_id' => $coachId,
        'create_time' => $now,
    ]);
    $bound = Db::name('fitness_member_coach')
        ->where('member_id', $memberId)->where('coach_id', $coachId)->find();
    check($bound !== null, '教练与会员允许跨门店绑定');

    $bookingId = (int) Db::name('fitness_booking')->insertGetId([
        'coach_id' => $coachId,
        'member_id' => $memberId,
        'course_id' => 0,
        'performance_id' => 0,
        'start_time' => $now,
        'end_time' => date('Y-m-d H:i:s', time() + 3600),
        'remark' => '',
        'create_time' => $now,
        'update_time' => $now,
        'delete_time' => null,
    ]);

    $result = FitnessService::createConsumeByBooking($memberId, $bookingId, '回归消课');
    check($result['ok'], '跨门店预约可以消课', json_encode($result, JSON_UNESCAPED_UNICODE));

    $consume = Db::name('fitness_lesson_consume')->where('booking_id', $bookingId)->find();
    check(
        $consume && (int) $consume['store_id'] === $coachStoreId,
        '消课记录归教练门店',
        json_encode($consume, JSON_UNESCAPED_UNICODE)
    );
    $memberStore = (int) Db::name('fitness_member')->where('id', $memberId)->value('store_id');
    check($memberStore === $memberStoreId, '会员绑定门店未被消课改写');

    $enterpriseId = (int) Db::name('fitness_enterprise')->insertGetId([
        'name' => '回归企业',
        'intro' => '',
        'guild_name' => '',
        'guild_intro' => '',
        'store_id' => $coachStoreId,
        'create_time' => $now,
        'update_time' => $now,
    ]);

    $enterpriseController = new TestEnterpriseController($app);
    $enterpriseController->withParams(['member_ids' => [$memberId]]);
    $data = responseData($enterpriseController->bindStudents($enterpriseId));
    check((int) ($data['code'] ?? -1) === 0, '企业可绑定不同门店学员', json_encode($data, JSON_UNESCAPED_UNICODE));
    check(
        (int) Db::name('fitness_member')->where('id', $memberId)->value('enterprise_id') === $enterpriseId,
        '跨门店企业绑定关系已写入'
    );

    $memberController = new TestMemberController($app);
    $memberController->withParams(['enterprise_id' => $enterpriseId]);
    $data = responseData($memberController->update($memberId));
    check((int) ($data['code'] ?? -1) === 0, '会员仅改企业时不再校验同门店', json_encode($data, JSON_UNESCAPED_UNICODE));

    $memberController->withParams(['store_id' => $thirdStoreId]);
    $data = responseData($memberController->update($memberId));
    check((int) ($data['code'] ?? -1) === 0, '会员改门店时不再校验企业门店', json_encode($data, JSON_UNESCAPED_UNICODE));
    check(
        (int) Db::name('fitness_member')->where('id', $memberId)->value('store_id') === $thirdStoreId,
        '会员门店已独立变更'
    );

    $enterpriseController->withParams(['name' => '回归企业', 'store_id' => $memberStoreId]);
    $data = responseData($enterpriseController->update($enterpriseId));
    check((int) ($data['code'] ?? -1) === 0, '企业改门店成功', json_encode($data, JSON_UNESCAPED_UNICODE));
    check(
        (int) Db::name('fitness_member')->where('id', $memberId)->value('store_id') === $thirdStoreId,
        '企业改门店不回写会员门店'
    );

    $memberController->withParams(['enterprise_id' => 999999]);
    $data = responseData($memberController->update($memberId));
    check(
        (int) ($data['code'] ?? -1) === 1 && str_contains((string) ($data['msg'] ?? ''), '企业不存在'),
        '不存在企业仍被拒绝',
        json_encode($data, JSON_UNESCAPED_UNICODE)
    );

    $today = date('Y-m-d');
    $cardEndA = date('Y-m-d', strtotime('+30 days'));
    $cardEndB = date('Y-m-d', strtotime('+60 days'));
    foreach ([[$coachStoreId, $cardEndA], [$thirdStoreId, $cardEndB]] as [$cardStoreId, $cardEnd]) {
        $memberController->withParams([
            'store_id' => $cardStoreId,
            'card_date' => $now,
            'start_date' => $today,
            'end_date' => $cardEnd,
            'amount' => 100,
        ]);
        $data = responseData($memberController->cardCreate($memberId));
        check((int) ($data['code'] ?? -1) === 0, '办卡可指定办理门店 ' . $cardStoreId, json_encode($data, JSON_UNESCAPED_UNICODE));
        check(
            Db::name('fitness_member_card')->where('member_id', $memberId)->where('store_id', $cardStoreId)->find() !== null,
            '会员卡业绩归属办理门店 ' . $cardStoreId
        );
    }

    $expiry = FitnessService::memberCardExpiryByStore([$memberId])[$memberId] ?? '';
    check(
        str_contains($expiry, '回归门店 ' . $coachStoreId . ' ' . $cardEndA)
        && str_contains($expiry, '回归门店 ' . $thirdStoreId . ' ' . $cardEndB),
        '最晚卡到期按门店分别展示',
        $expiry
    );
} catch (Throwable $e) {
    check(false, '跨门店归属回归执行', $e->getMessage());
} finally {
    Db::rollback();
}

echo PHP_EOL . ($failed === 0 ? '全部通过' : "失败 {$failed} 项") . PHP_EOL;
exit($failed === 0 ? 0 : 1);
