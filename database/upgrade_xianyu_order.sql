-- =============================================================
--  闲管家「虚拟货源」订单表
--
--  业务：
--    闲鱼买家付款后，闲管家调本站「创建卡密订单」，
--    本站生成 N 条领取链接当卡密返回，闲鱼自动发给买家。
--    这张表保存「管家订单号 ↔ 闲鱼订单号 ↔ 领取链接批次」的对应关系，
--    用于幂等（同一订单不重复发码）和查询订单详情。
--
--  幂等：可重复执行，表存在时不再创建。
--  执行：php scripts/run_sql.php database/upgrade_xianyu_order.sql
-- =============================================================
SET NAMES utf8mb4;

CREATE TABLE IF NOT EXISTS `zsk_xianyu_order` (
  `id`           int(10) unsigned NOT NULL AUTO_INCREMENT COMMENT '主键',
  `order_no`     varchar(64)  NOT NULL DEFAULT '' COMMENT '闲管家订单号（幂等唯一键）',
  `out_order_no` varchar(64)  NOT NULL DEFAULT '' COMMENT '本站订单号',
  `biz_order_no` varchar(64)  NOT NULL DEFAULT '' COMMENT '闲鱼订单号（biz_order_no）',
  `goods_no`     varchar(120) NOT NULL DEFAULT '' COMMENT '货源商品编码（模板标识）',
  `goods_name`   varchar(120) NOT NULL DEFAULT '' COMMENT '下单时的商品名称快照',
  `buy_quantity` int(10) unsigned NOT NULL DEFAULT '1' COMMENT '购买数量（= 领取链接条数）',
  `order_amount` int(10) unsigned NOT NULL DEFAULT '0' COMMENT '订单金额（分）',
  `notify_url`   varchar(500) NOT NULL DEFAULT '' COMMENT '闲管家回调地址（同步模式仅留档）',
  `batch_no`     varchar(32)  NOT NULL DEFAULT '' COMMENT '生成的领取链接批次号',
  `card_items`   text COMMENT '返回给闲管家的卡密列表 JSON',
  `order_status` tinyint(3) unsigned NOT NULL DEFAULT '10' COMMENT '10处理中 20已成功 30已失败',
  `remark`       varchar(255) NOT NULL DEFAULT '' COMMENT '失败原因等备注',
  `create_time`  datetime DEFAULT NULL,
  `update_time`  datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_order_no` (`order_no`),
  KEY `idx_biz_order_no` (`biz_order_no`),
  KEY `idx_batch` (`batch_no`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='闲管家虚拟货源订单';

SELECT COUNT(*) AS xianyu_order_table_ok FROM information_schema.TABLES
WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'zsk_xianyu_order';
