-- =============================================================
--  桌宠领取链接（闲鱼发卡）
--
--  业务：
--    卖家在闲鱼卖桌宠，付款后要自动把「领取链接」发给买家。
--    闲鱼个人卖家没有订单 API，所以反过来做：
--    后台按模板批量生成一批一次性链接，导入闲鱼「自动发货 → 卡密」
--    （或阿奇索等工具的卡种库存），付款后由平台自动发一条给买家。
--
--    买家点开链接 → 自动建账号 + 建宠物 + 发激活码 + 绑定该模板。
--    链接一次性、有有效期、128 位随机 token，只有拿到链接的买家可用。
--
--  幂等：可重复执行，不会插入重复菜单/权限。
--  执行：php scripts/run_sql.php database/upgrade_pet_claim.sql
-- =============================================================
SET NAMES utf8mb4;

-- -------------------------------------------------------------
-- 1. 领取链接表
-- -------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `zsk_pet_claim` (
  `id`           int(10) unsigned NOT NULL AUTO_INCREMENT COMMENT '主键',
  `token`        char(32) NOT NULL DEFAULT '' COMMENT '领取令牌，32 位十六进制（128 位随机）',
  `view_key`     char(32) NOT NULL DEFAULT '' COMMENT '领取后复看凭证，只落在领取者浏览器',
  `batch_no`     varchar(32) NOT NULL DEFAULT '' COMMENT '批次号，便于整批导出/作废/对账',
  `template_id`  int(10) unsigned NOT NULL DEFAULT '0' COMMENT '领取时使用的桌宠模板ID',
  `template_key` varchar(120) NOT NULL DEFAULT '' COMMENT '生成时快照的模板标识，激活码按它绑定',
  `pet_name`     varchar(50) NOT NULL DEFAULT '圣诞树' COMMENT '领取后宠物的默认名字',
  `max_devices`  tinyint(3) unsigned NOT NULL DEFAULT '1' COMMENT '可激活设备数',
  `order_no`     varchar(64) NOT NULL DEFAULT '' COMMENT '闲鱼订单号（可选，对账用）',
  `remark`       varchar(100) NOT NULL DEFAULT '' COMMENT '备注，如买家昵称',
  `status`       tinyint(1) NOT NULL DEFAULT '0' COMMENT '0待领取 1已领取 2已作废',
  `expire_time`  datetime DEFAULT NULL COMMENT '领取截止时间',
  `claim_ip`     varchar(45) NOT NULL DEFAULT '' COMMENT '领取时IP',
  `claim_ua`     varchar(255) NOT NULL DEFAULT '' COMMENT '领取时浏览器标识',
  `claim_time`   datetime DEFAULT NULL COMMENT '领取时间',
  `user_id`      int(10) unsigned NOT NULL DEFAULT '0' COMMENT '领取后创建的账号ID',
  `pet_id`       int(10) unsigned NOT NULL DEFAULT '0' COMMENT '领取后创建的宠物ID',
  `license_id`   int(10) unsigned NOT NULL DEFAULT '0' COMMENT '领取后签发的激活码ID',
  `license_code` varchar(32) NOT NULL DEFAULT '' COMMENT '激活码明文，便于客服对账/补发',
  `password_plain` varchar(64) NOT NULL DEFAULT '' COMMENT '领取时生成的登录密码明文，供同浏览器复看',
  `admin_id`     int(10) unsigned NOT NULL DEFAULT '0' COMMENT '生成该链接的管理员ID',
  `create_time`  datetime DEFAULT NULL,
  `update_time`  datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_token` (`token`),
  KEY `idx_status` (`status`),
  KEY `idx_batch` (`batch_no`),
  KEY `idx_template` (`template_id`),
  KEY `idx_user` (`user_id`),
  KEY `idx_expire` (`expire_time`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='桌宠领取链接（闲鱼发卡）';

-- -------------------------------------------------------------
-- 2. 后台菜单：桌面宠物 → 领取链接
--    父级按 name='pet' 动态取，避免不同环境 id 不同。
-- -------------------------------------------------------------
SET @pet_pid := (SELECT `id` FROM `zsk_auth_rule` WHERE `name` = 'pet' AND `delete_time` IS NULL ORDER BY `id` LIMIT 1);

INSERT INTO `zsk_auth_rule` (`pid`, `type`, `title`, `name`, `path`, `icon`, `sort`, `status`, `create_time`, `update_time`)
SELECT @pet_pid, 1, '领取链接', 'pet.claim.page', '/pet/claim', 'GiftOutlined', 8, 1, NOW(), NOW()
FROM DUAL
WHERE @pet_pid > 0
  AND NOT EXISTS (SELECT 1 FROM `zsk_auth_rule` WHERE `name` = 'pet.claim.page');

SET @claim_pid := (SELECT `id` FROM `zsk_auth_rule` WHERE `name` = 'pet.claim.page' AND `delete_time` IS NULL ORDER BY `id` LIMIT 1);

-- 权限点：查看 / 生成 / 导出 / 作废
INSERT INTO `zsk_auth_rule` (`pid`, `type`, `title`, `name`, `path`, `icon`, `sort`, `status`, `create_time`, `update_time`)
SELECT @claim_pid, 2, t.title, t.name, '', '', t.sort, 1, NOW(), NOW()
FROM (
  SELECT '查看领取链接' AS title, 'pet.claim.list'   AS name, 10 AS sort
  UNION ALL SELECT '生成领取链接', 'pet.claim.create', 9
  UNION ALL SELECT '导出领取链接', 'pet.claim.export', 8
  UNION ALL SELECT '作废领取链接', 'pet.claim.void',   7
) t
WHERE @claim_pid > 0
  AND NOT EXISTS (SELECT 1 FROM `zsk_auth_rule` r WHERE r.`name` = t.name);

-- -------------------------------------------------------------
-- 3. 自查
-- -------------------------------------------------------------
SELECT `id`, `pid`, `type`, `title`, `name`, `path` FROM `zsk_auth_rule` WHERE `name` LIKE 'pet.claim%' ORDER BY `id`;
SELECT COUNT(*) AS claim_table_ok FROM information_schema.TABLES WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'zsk_pet_claim';
