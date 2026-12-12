<?php
declare(strict_types=1);

namespace app\controller;

use app\BaseController;
use app\service\XianyuOpenService;
use think\facade\Log;

/**
 * 闲管家「虚拟货源」协议入口（闲管家 → 本站）
 *
 * 这是给闲鱼/闲管家调用的公开接口，不用后台登录令牌，
 * 鉴权靠 Query 里的 mch_id / timestamp / sign（算法见 XianyuOpenService）。
 *
 * 闲管家后台「货源授权信息 → 接口网关」填：https://你的域名/api/xianyu
 * 之后闲管家会请求 /goofish/open/info、/goofish/order/purchase/create 等路径。
 *
 * 返回格式固定为 {"code":0,"msg":"OK","data":{...}}，code 必须是整数 0 才算成功。
 */
class XianyuOpenController extends BaseController
{
    /** 查询平台信息 */
    public function platformInfo()
    {
        return $this->run(static fn(): array => XianyuOpenService::platformInfo());
    }

    /** 查询商户信息 */
    public function merchantInfo()
    {
        return $this->run(static fn(): array => XianyuOpenService::merchantInfo());
    }

    /** 查询商品列表 */
    public function goodsList()
    {
        $body = $this->jsonBody();

        return $this->run(static fn(): array => XianyuOpenService::goodsList($body));
    }

    /** 查询商品详情 */
    public function goodsDetail()
    {
        $body = $this->jsonBody();

        return $this->run(static function () use ($body): array {
            $goods = XianyuOpenService::goodsDetail($body);
            if ($goods === null) {
                return ['code' => 1100, 'msg' => '商品不存在'];
            }
            return $goods;
        });
    }

    /** 创建卡密订单 */
    public function createOrder()
    {
        $body = $this->jsonBody();
        $base = $this->request->domain();

        return $this->run(static fn(): array => XianyuOpenService::createOrder($body, $base));
    }

    /** 查询订单详情 */
    public function orderDetail()
    {
        $body = $this->jsonBody();

        return $this->run(static fn(): array => XianyuOpenService::orderDetail($body));
    }

    /** 原始 JSON 体（签名校验用原始字符串，这里只取解析结果） */
    private function jsonBody(): array
    {
        $raw  = (string) $this->request->getContent();
        $data = json_decode($raw, true);

        return is_array($data) ? $data : [];
    }

    /**
     * 统一处理：验签 → 执行 → 输出统一报文
     *
     * 业务错误由服务层返回 ['code' => .., 'msg' => ..]，
     * 异常统一转 500，避免框架输出 HTML 错误页导致对方解析失败。
     */
    private function run(callable $handler)
    {
        $error = XianyuOpenService::verify($this->request);
        if ($error !== null) {
            // 记录失败现场：联调时对照闲管家「应用 → 日志」里的请求，能直接看出是
            // 路径没对上、URL 里多了空格，还是 body 与签名时用的字符串不一致。
            if ((int) $error['code'] !== 500) {
                Log::warning('xianyu open api verify failed: ' . json_encode([
                    'method'  => $this->request->method(),
                    'url'     => $this->request->url(true),
                    'query'   => $this->request->get(),
                    'body'    => (string) $this->request->getContent(),
                    'code'    => (int) $error['code'],
                ], JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES));
            }

            return json(['code' => (int) $error['code'], 'msg' => (string) $error['msg']]);
        }

        try {
            $result = $handler();
        } catch (\Throwable $e) {
            Log::error('xianyu open api error: ' . $e->getMessage());

            return json(['code' => 500, 'msg' => '系统异常，请重试']);
        }

        // 服务层返回的是完整报文
        if (isset($result['code'], $result['msg'])) {
            return json($result);
        }

        return json(['code' => 0, 'msg' => 'OK', 'data' => $result]);
    }
}
