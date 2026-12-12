<?php
declare(strict_types=1);

/**
 * 闲管家「虚拟货源」自研接入配置
 *
 * 闲管家后台 → 应用 → 应用详情页上有两组参数，不能混用：
 *
 * 1) 应用概况（本文件 app_id / app_secret）
 *    用于校验「闲管家请求我们」时的签名；app_id 就是应用概况里的 AppKey（一串数字）。
 *
 * 2) 货源授权信息（在闲管家页面里填）
 *      接口网关  → https://你的域名/api/xianyu
 *      AppKey    → 本文件 mch_id
 *      AppSecret → 本文件 mch_secret
 *    mch_id / mch_secret 由我们自己定，闲管家原样回传，用于验签。
 *
 * 四个值都写在 .env 里（XIANYU_*），不要提交到代码库。
 * 签名规则见 app/service/XianyuOpenService 类注释。
 */
return [
    'app_id'     => trim((string) env('XIANYU_APP_ID', '')),
    'app_secret' => trim((string) env('XIANYU_APP_SECRET', '')),
    'mch_id'     => trim((string) env('XIANYU_MCH_ID', '')),
    'mch_secret' => trim((string) env('XIANYU_MCH_SECRET', '')),

    // 展示给闲管家的货源商品：一件 = 一条领取链接（卡密商品）
    // price 为成本价（分），0 表示不做安全价校验；库存按需生成，给个大值即可
    'price'   => (int) env('XIANYU_PRICE', 0),
    'stock'   => (int) env('XIANYU_STOCK', 999999),
    'balance' => (int) env('XIANYU_BALANCE', 99999900),

    // 自动生成的领取链接参数（小时；0 = 长期有效）
    'claim_hours' => (int) env('XIANYU_CLAIM_HOURS', 168),
    'max_devices' => (int) env('XIANYU_MAX_DEVICES', 1),
    'pet_name'    => trim((string) env('XIANYU_PET_NAME', '')),
];
