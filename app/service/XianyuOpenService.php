<?php
declare(strict_types=1);

namespace app\service;

use think\facade\Db;
use think\Request;

/**
 * 闲管家「虚拟货源」协议（货源方 = 本站）
 *
 * 方向：闲管家（闲鱼侧）→ 本站，POST JSON，Query 带 mch_id / timestamp / sign。
 * 我们只做同步卡密：买家付款后闲管家调「创建卡密订单」，本站实时生成领取链接并返回，
 * 不需要再回调闲管家（因此不处理 notify_url）。
 *
 * 签名（两步 MD5，全部小写十六进制）：
 *   bodyMd5 = md5(原始请求体字符串)          // 无 body 时 md5('') 或 md5('{}')
 *   sign    = md5(app_id + ',' + app_secret + ',' + bodyMd5 + ',' + timestamp + ','
 *                 + mch_id + ',' + mch_secret)
 * 其中 app_id/app_secret 取闲管家「应用概况」，mch_id/mch_secret 取「货源授权信息」。
 *
 * 商品：一个启用的桌宠模板 = 一个卡密商品，goods_no 用 template_key。
 * 下单：buy_quantity 条 → 生成同批次 buy_quantity 条领取链接，
 *       每条链接以 card_pwd 返回给闲管家，闲鱼自动发给买家；
 *       领取记录里的 order_no 直接落闲鱼订单号（biz_order_no），后台可一一对账。
 */
class XianyuOpenService
{
    /** 商品类型：本货源只提供卡密商品 */
    private const GOODS_TYPE_CARD = 2;

    /** 卡密形态：1 链接（买家点开即领） */
    private const CARD_TYPE_LINK = 1;

    /** 时间戳允许的偏差（秒） */
    private const TIMESTAMP_WINDOW = 300;

    /** 同一订单并发下单时的等待轮询次数 */
    private const WAIT_TIMES = 10;
    private const WAIT_INTERVAL_US = 200000;

    /** 读取配置并归一化类型 */
    private static function cfg(): array
    {
        $cfg = (array) config('xianyu');

        $text = ['app_id', 'app_secret', 'mch_id', 'mch_secret', 'pet_name'];
        foreach ($text as $key) {
            $cfg[$key] = trim((string) ($cfg[$key] ?? ''));
        }
        $numbers = ['price', 'stock', 'balance', 'claim_hours', 'max_devices'];
        foreach ($numbers as $key) {
            $cfg[$key] = (int) ($cfg[$key] ?? 0);
        }

        return $cfg;
    }

    public static function configured(): bool
    {
        $cfg = self::cfg();
        return $cfg['app_id'] !== '' && $cfg['app_secret'] !== ''
            && $cfg['mch_id'] !== '' && $cfg['mch_secret'] !== '';
    }

    /**
     * 按官方规则生成签名
     *
     * @param array  $cfg       含 app_id / app_secret / mch_id / mch_secret
     * @param string $body      与实际发送完全一致的请求体（压缩 JSON）
     * @param int    $timestamp 秒级时间戳
     */
    public static function makeSign(array $cfg, string $body, int $timestamp): string
    {
        $bodyMd5 = md5($body);
        $plain   = implode(',', [
            (string) $cfg['app_id'],
            (string) $cfg['app_secret'],
            $bodyMd5,
            (string) $timestamp,
            (string) $cfg['mch_id'],
            (string) $cfg['mch_secret'],
        ]);

        return md5($plain);
    }

    /**
     * 校验闲管家请求：配置、商户号、时间戳、签名。
     * 通过返回 null；失败返回 ['code' => 错误码, 'msg' => 文案]。
     */
    public static function verify(Request $request): ?array
    {
        $cfg = self::cfg();
        if (!self::configured()) {
            return ['code' => 500, 'msg' => '货源接口未配置：请先设置 XIANYU_* 环境变量'];
        }

        $mchId     = trim((string) $request->get('mch_id', ''));
        $timestamp = (int) $request->get('timestamp', 0);
        $sign      = strtolower(trim((string) $request->get('sign', '')));

        if ($mchId === '' || $timestamp <= 0 || $sign === '') {
            return ['code' => 401, 'msg' => '缺少 mch_id / timestamp / sign'];
        }
        if (!hash_equals($cfg['mch_id'], $mchId)) {
            return ['code' => 1000, 'msg' => '商户不存在'];
        }
        if (abs(time() - $timestamp) > self::TIMESTAMP_WINDOW) {
            return ['code' => 408, 'msg' => '时间戳已超过有效期'];
        }

        // 无 body 的接口，官方允许按 md5('') 或 md5('{}') 签，两种都接受
        $raw        = (string) $request->getContent();
        $candidates = [md5($raw)];
        if (trim($raw) === '') {
            $candidates[] = md5('{}');
        }
        foreach ($candidates as $bodyMd5) {
            $expect = md5(implode(',', [
                $cfg['app_id'],
                $cfg['app_secret'],
                $bodyMd5,
                (string) $timestamp,
                $mchId,
                $cfg['mch_secret'],
            ]));
            if (hash_equals($expect, $sign)) {
                return null;
            }
        }

        return ['code' => 401, 'msg' => '签名错误'];
    }

    /** 查询平台信息：app_id 必须与闲管家「应用概况」的 AppKey 一致 */
    public static function platformInfo(): array
    {
        $cfg = self::cfg();

        return [
            'app_id'   => (int) $cfg['app_id'],
            'features' => [
                // 未对接退款/调价；下单不强制传 max_amount，所以低采价标记为支持
                'is_support_order_refund'  => false,
                'is_support_goods_notify'  => false,
                'is_support_loss_purchase' => true,
            ],
        ];
    }

    /** 查询商户信息：balance 必须是大于 0 的整数（分） */
    public static function merchantInfo(): array
    {
        $cfg = self::cfg();

        return ['balance' => max(1, $cfg['balance'])];
    }

    /** 查询商品列表：启用的桌宠模板即货源商品 */
    public static function goodsList(array $body): array
    {
        $type    = (int) ($body['goods_type'] ?? 0);
        $keyword = trim((string) ($body['keyword'] ?? ''));
        $page    = max(1, (int) ($body['page_no'] ?? 1));
        $size    = min(100, max(1, (int) ($body['page_size'] ?? 50)));

        // 只提供卡密商品；其它类型直接空列表
        if ($type !== 0 && $type !== self::GOODS_TYPE_CARD) {
            return ['list' => [], 'count' => 0];
        }

        $query = self::templateQuery();
        if ($keyword !== '') {
            $query->where('name|template_key', 'like', '%' . $keyword . '%');
        }

        $count = (int) (clone $query)->count();
        $rows  = $query->order('id', 'desc')->page($page, $size)->select()->toArray();

        $list = [];
        foreach ($rows as $row) {
            $list[] = self::goodsOf($row);
        }

        return ['list' => $list, 'count' => $count];
    }

    /** 查询商品详情；找不到返回 null（控制器转成 1100） */
    public static function goodsDetail(array $body): ?array
    {
        $type    = (int) ($body['goods_type'] ?? 0);
        $goodsNo = trim((string) ($body['goods_no'] ?? ''));

        if ($goodsNo === '' || ($type !== 0 && $type !== self::GOODS_TYPE_CARD)) {
            return null;
        }

        $row = self::templateQuery()->where('template_key', $goodsNo)->order('id', 'desc')->find();
        if (!$row) {
            return null;
        }

        return self::goodsOf(is_array($row) ? $row : $row->toArray());
    }

    /**
     * 创建卡密订单：生成 buy_quantity 条领取链接，并落库管家订单号 / 闲鱼订单号
     *
     * 幂等：同一 order_no 重复请求返回同一批卡密，不会重复发码。
     * 返回统一报文（含 code/msg），控制器直接输出。
     */
    public static function createOrder(array $body, string $baseUrl): array
    {
        $orderNo    = trim((string) ($body['order_no'] ?? ''));
        $bizOrderNo = trim((string) ($body['biz_order_no'] ?? ''));
        $goodsNo    = trim((string) ($body['goods_no'] ?? ''));
        $quantity   = (int) ($body['buy_quantity'] ?? 0);
        $notifyUrl  = trim((string) ($body['notify_url'] ?? ''));

        if ($orderNo === '' || $goodsNo === '' || $bizOrderNo === '') {
            return ['code' => 1201, 'msg' => '下单参数错误：缺少 order_no / goods_no / biz_order_no'];
        }
        if ($quantity < 1 || $quantity > PetClaimService::MAX_BATCH) {
            return ['code' => 1201, 'msg' => '下单参数错误：购买数量需在 1~' . PetClaimService::MAX_BATCH . ' 之间'];
        }

        $existing = self::findOrder($orderNo);
        if ($existing !== null) {
            return self::existingResult($existing);
        }

        $row = self::templateQuery()->where('template_key', $goodsNo)->order('id', 'desc')->find();
        if (!$row) {
            return ['code' => 1100, 'msg' => '商品不存在'];
        }
        $template = is_array($row) ? $row : $row->toArray();
        if ((int) $template['status'] !== 1) {
            return ['code' => 1101, 'msg' => '商品不可用'];
        }

        $cfg        = self::cfg();
        $now        = date('Y-m-d H:i:s');
        $outOrderNo = 'ZSK' . date('YmdHis') . strtoupper(bin2hex(random_bytes(2)));

        // 先占住 order_no（唯一键），并发重复请求由数据库兜底
        try {
            Db::name('xianyu_order')->insert([
                'order_no'     => $orderNo,
                'out_order_no' => $outOrderNo,
                'biz_order_no' => mb_substr($bizOrderNo, 0, 64),
                'goods_no'     => mb_substr($goodsNo, 0, 120),
                'goods_name'   => mb_substr((string) $template['name'], 0, 120),
                'buy_quantity' => $quantity,
                'order_amount' => 0,
                'notify_url'   => mb_substr($notifyUrl, 0, 500),
                'batch_no'     => '',
                'card_items'   => '',
                'order_status' => 10,
                'remark'       => '',
                'create_time'  => $now,
                'update_time'  => $now,
            ]);
        } catch (\Throwable $e) {
            return self::waitExisting($orderNo);
        }

        $result = PetClaimService::createBatch(0, [
            'template_id'  => (int) $template['id'],
            'count'        => $quantity,
            'pet_name'     => $cfg['pet_name'],
            'max_devices'  => max(1, $cfg['max_devices']),
            'expire_hours' => max(0, $cfg['claim_hours']),
            // 闲鱼订单号写进每条领取记录，后台按订单号就能查到对应的链接/激活码
            'order_no'     => $bizOrderNo,
            'remark'       => '闲鱼自动发卡',
        ]);

        if (empty($result['ok'])) {
            Db::name('xianyu_order')->where('order_no', $orderNo)->update([
                'order_status' => 30,
                'remark'       => mb_substr((string) ($result['msg'] ?? '生成卡密失败'), 0, 200),
                'update_time'  => date('Y-m-d H:i:s'),
            ]);

            return ['code' => 500, 'msg' => (string) ($result['msg'] ?? '生成卡密失败')];
        }

        $cards  = self::cardsOfBatch((string) $result['batch_no'], $baseUrl);
        $amount = (int) ($body['max_amount'] ?? 0);
        if ($amount <= 0) {
            $amount = $cfg['price'] * $quantity;
        }

        Db::name('xianyu_order')->where('order_no', $orderNo)->update([
            'batch_no'     => (string) $result['batch_no'],
            'card_items'   => json_encode($cards, JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES),
            'order_amount' => $amount,
            'order_status' => 20,
            'update_time'  => date('Y-m-d H:i:s'),
        ]);

        $saved = self::findOrder($orderNo);

        return ['code' => 0, 'msg' => 'OK', 'data' => self::orderPayload($saved ?? [], false)];
    }

    /** 查询订单详情：支持管家订单号或本站订单号 */
    public static function orderDetail(array $body): array
    {
        $type       = (int) ($body['order_type'] ?? 0);
        $orderNo    = trim((string) ($body['order_no'] ?? ''));
        $outOrderNo = trim((string) ($body['out_order_no'] ?? ''));

        if ($type !== self::GOODS_TYPE_CARD) {
            // 本货源只有卡密订单（order_type=2）
            return ['code' => 1200, 'msg' => '订单不存在'];
        }
        if ($orderNo === '' && $outOrderNo === '') {
            return ['code' => 1201, 'msg' => '参数错误：order_no 与 out_order_no 需传其一'];
        }

        $row = null;
        if ($orderNo !== '') {
            $row = self::findOrder($orderNo);
        } elseif ($outOrderNo !== '') {
            $found = Db::name('xianyu_order')->where('out_order_no', $outOrderNo)->find();
            $row   = $found ? (is_array($found) ? $found : $found->toArray()) : null;
        }

        if ($row === null) {
            return ['code' => 1200, 'msg' => '订单不存在'];
        }

        return ['code' => 0, 'msg' => 'OK', 'data' => self::orderPayload($row, true)];
    }

    /** 同批次领取记录 → 卡密列表（card_type=1 链接） */
    private static function cardsOfBatch(string $batchNo, string $baseUrl): array
    {
        $rows = Db::name('pet_claim')
            ->where('batch_no', $batchNo)
            ->field('token')
            ->order('id', 'asc')
            ->select()
            ->toArray();

        $cards = [];
        foreach ($rows as $row) {
            $cards[] = [
                'card_type' => self::CARD_TYPE_LINK,
                'card_pwd'  => PetClaimService::link($baseUrl, (string) $row['token']),
            ];
        }

        return $cards;
    }

    /** 已存在订单的返回：成功给卡密，处理中让闲管家稍后查单 */
    private static function existingResult(array $row): array
    {
        if ((int) $row['order_status'] === 20) {
            return ['code' => 0, 'msg' => 'OK', 'data' => self::orderPayload($row, false)];
        }

        return self::waitExisting((string) $row['order_no']);
    }

    /** 并发/重试场景：等另一请求把订单处理完 */
    private static function waitExisting(string $orderNo): array
    {
        for ($i = 0; $i < self::WAIT_TIMES; $i++) {
            usleep(self::WAIT_INTERVAL_US);
            $row = self::findOrder($orderNo);
            if ($row !== null && (int) $row['order_status'] === 20) {
                return ['code' => 0, 'msg' => 'OK', 'data' => self::orderPayload($row, false)];
            }
            if ($row !== null && (int) $row['order_status'] === 30) {
                return ['code' => 500, 'msg' => (string) ($row['remark'] ?? '下单失败')];
            }
        }

        return ['code' => 1209, 'msg' => '订单处理中，请稍后查询订单详情'];
    }

    private static function findOrder(string $orderNo): ?array
    {
        if ($orderNo === '') {
            return null;
        }
        $row = Db::name('xianyu_order')->where('order_no', $orderNo)->find();

        return $row ? (is_array($row) ? $row : $row->toArray()) : null;
    }

    /**
     * 订单报文
     *
     * @param bool $withGoods 订单详情需要额外带商品信息
     */
    private static function orderPayload(array $row, bool $withGoods): array
    {
        if (!$row) {
            return [];
        }

        $status = (int) $row['order_status'];
        $cards  = json_decode((string) ($row['card_items'] ?? ''), true);

        $data = [
            'order_type'   => self::GOODS_TYPE_CARD,
            'order_no'     => (string) $row['order_no'],
            'out_order_no' => (string) $row['out_order_no'],
            'order_status' => $status,
            'order_amount' => (int) $row['order_amount'],
            'order_time'   => strtotime((string) $row['create_time']) ?: time(),
            'card_items'   => is_array($cards) ? $cards : [],
            'remark'       => (string) ($row['remark'] ?? ''),
        ];

        // 处理中不能带完结时间；成功/失败必须带
        if ($status !== 10) {
            $data['end_time'] = strtotime((string) $row['update_time']) ?: time();
        } elseif ($data['card_items'] === []) {
            unset($data['card_items']);
        }

        if ($withGoods) {
            $data['goods_no']     = (string) $row['goods_no'];
            $data['goods_name']   = (string) $row['goods_name'];
            $data['buy_quantity'] = (int) $row['buy_quantity'];
        }

        return $data;
    }

    /** 货源商品 = 未删除的桌宠模板 */
    private static function templateQuery()
    {
        return Db::name('pet_template')->whereNull('delete_time');
    }

    /** 模板 → 商品结构（goods_no 用 template_key，激活码按它绑定） */
    private static function goodsOf(array $row): array
    {
        $cfg = self::cfg();

        return [
            'goods_no'    => (string) $row['template_key'],
            'goods_type'  => self::GOODS_TYPE_CARD,
            'goods_name'  => (string) $row['name'],
            'price'       => $cfg['price'],
            'stock'       => $cfg['stock'],
            'status'      => (int) $row['status'] === 1 ? 1 : 2,
            'update_time' => strtotime((string) ($row['update_time'] ?? '')) ?: time(),
        ];
    }
}
