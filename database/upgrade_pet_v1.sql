-- =============================================================
--  桌面宠物（Pet Companion）模块 v1：新增表 + 权限菜单 + 运营参数
--  适用对象：已完成第三阶段（存在 zsk_user）的数据库
--
--  特性：
--    · 全部使用 CREATE TABLE IF NOT EXISTS，可重复执行
--    · 不删除、不修改任何既有数据
--    · 宠物归属挂在 zsk_user（C 端用户）下，与后台管理员 zsk_admin 无关
--
--  业务模型：
--    zsk_pet          一个宠物实例（属于某个用户，记录成长数值）
--    zsk_pet_license  该宠物的激活码（明文随机码，一宠一码，可轮换/停用）
--    zsk_pet_device   激活码绑定过的设备（限制换机台数，可解绑）
--    zsk_pet_log      成长日志（每次互动/升级/改名都留痕，服务端为唯一真相源）
--
--  执行顺序：在 upgrade_front_v3.sql 之后执行
--  回滚语句见文件末尾（默认注释，需手工执行）
-- =============================================================

SET NAMES utf8mb4;

-- =========================================================
-- 1. 宠物实例
-- =========================================================
CREATE TABLE IF NOT EXISTS `zsk_pet` (
  `id`                 int(10) unsigned NOT NULL AUTO_INCREMENT COMMENT '主键',
  `user_id`            int(10) unsigned NOT NULL DEFAULT 0 COMMENT '归属用户ID（zsk_user.id）',
  `pet_type`           varchar(50)  NOT NULL DEFAULT '' COMMENT '宠物类型标识，如 xmas-tree',
  `name`               varchar(50)  NOT NULL DEFAULT '' COMMENT '宠物昵称',
  `level`              smallint(5) unsigned NOT NULL DEFAULT 1 COMMENT '等级',
  `exp`                int(10) unsigned NOT NULL DEFAULT 0 COMMENT '经验值',
  `hunger`             tinyint(3) unsigned NOT NULL DEFAULT 100 COMMENT '饱食度 0-100',
  `mood`               tinyint(3) unsigned NOT NULL DEFAULT 100 COMMENT '心情 0-100',
  `state`              text NULL COMMENT '扩展状态JSON（各宠物自定义，如圣诞树的笑脸/礼物）',
  `status`             tinyint(1)   NOT NULL DEFAULT 1 COMMENT '状态 1正常 0停用',
  `last_interact_time` datetime DEFAULT NULL COMMENT '最近一次真实互动时间（展示用）',
  `last_tick_time`     datetime DEFAULT NULL COMMENT '衰减结算检查点（防止轮询重置衰减）',
  `create_time`        datetime DEFAULT NULL,
  `update_time`        datetime DEFAULT NULL,
  `delete_time`        datetime DEFAULT NULL COMMENT '软删除时间',
  PRIMARY KEY (`id`),
  KEY `idx_user` (`user_id`),
  KEY `idx_user_type` (`user_id`, `pet_type`),
  KEY `idx_status` (`status`),
  KEY `idx_delete` (`delete_time`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='桌面宠物实例表';

-- =========================================================
-- 2. 激活码（一宠一码；轮换即换新码，旧码立即失效）
-- =========================================================
CREATE TABLE IF NOT EXISTS `zsk_pet_license` (
  `id`             int(10) unsigned NOT NULL AUTO_INCREMENT COMMENT '主键',
  `pet_id`         int(10) unsigned NOT NULL DEFAULT 0 COMMENT '宠物ID',
  `user_id`        int(10) unsigned NOT NULL DEFAULT 0 COMMENT '归属用户ID',
  `code`           varchar(64)  NOT NULL DEFAULT '' COMMENT '激活码（明文，随机生成）',
  `max_devices`    int(10) unsigned NOT NULL DEFAULT 3 COMMENT '允许同时绑定的设备数',
  `status`         tinyint(1)   NOT NULL DEFAULT 1 COMMENT '状态 1启用 0停用',
  `expire_time`    datetime DEFAULT NULL COMMENT '过期时间，NULL 表示长期有效',
  `last_used_time` datetime DEFAULT NULL COMMENT '最近一次激活时间',
  `create_time`    datetime DEFAULT NULL,
  `update_time`    datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_code` (`code`),
  UNIQUE KEY `uk_pet` (`pet_id`),
  KEY `idx_user` (`user_id`),
  KEY `idx_status` (`status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='宠物激活码表';

-- =========================================================
-- 3. 设备绑定（同一激活码下 device_id 唯一；解绑置 status=0）
-- =========================================================
CREATE TABLE IF NOT EXISTS `zsk_pet_device` (
  `id`             int(10) unsigned NOT NULL AUTO_INCREMENT COMMENT '主键',
  `license_id`     int(10) unsigned NOT NULL DEFAULT 0 COMMENT '激活码ID',
  `pet_id`         int(10) unsigned NOT NULL DEFAULT 0 COMMENT '宠物ID',
  `user_id`        int(10) unsigned NOT NULL DEFAULT 0 COMMENT '用户ID',
  `device_id`      varchar(120) NOT NULL DEFAULT '' COMMENT '客户端设备唯一标识',
  `device_name`    varchar(120) NOT NULL DEFAULT '' COMMENT '设备名称（用户可读）',
  `last_ip`        varchar(45)  NOT NULL DEFAULT '' COMMENT '最近激活/同步IP',
  `last_seen_time` datetime DEFAULT NULL COMMENT '最近在线时间',
  `status`         tinyint(1)   NOT NULL DEFAULT 1 COMMENT '状态 1正常 0已解绑',
  `create_time`    datetime DEFAULT NULL,
  `update_time`    datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_license_device` (`license_id`, `device_id`),
  KEY `idx_pet` (`pet_id`),
  KEY `idx_user` (`user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='宠物设备绑定表';

-- =========================================================
-- 4. 成长日志
-- =========================================================
CREATE TABLE IF NOT EXISTS `zsk_pet_log` (
  `id`          int(10) unsigned NOT NULL AUTO_INCREMENT COMMENT '主键',
  `pet_id`      int(10) unsigned NOT NULL DEFAULT 0 COMMENT '宠物ID',
  `user_id`     int(10) unsigned NOT NULL DEFAULT 0 COMMENT '用户ID',
  `action`      varchar(30)  NOT NULL DEFAULT '' COMMENT '动作 feed/water/pat/levelup/rename/system',
  `detail`      varchar(255) NOT NULL DEFAULT '' COMMENT '描述',
  `exp_delta`   int(11)      NOT NULL DEFAULT 0 COMMENT '本次经验变化',
  `level_after` smallint(5) unsigned NOT NULL DEFAULT 0 COMMENT '记录后的等级',
  `device_id`   varchar(120) NOT NULL DEFAULT '' COMMENT '来源设备',
  `create_time` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_pet_create` (`pet_id`, `create_time`),
  KEY `idx_user` (`user_id`),
  KEY `idx_action` (`action`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='宠物成长日志表';

-- =========================================================
-- 5. 后台权限菜单种子（幂等）
--    注意：只把权限点发给普通角色，不要把「菜单 300」发给只读角色，
--          授予带子节点的菜单会递归放大权限（与内容模块同理）。
-- =========================================================
INSERT INTO `zsk_auth_rule` (`id`, `pid`, `type`, `title`, `name`, `path`, `icon`, `sort`, `status`, `create_time`, `update_time`) VALUES
(300, 0,   1, '桌面宠物',     'pet',            '/pet', 'GiftOutlined',       55, 1, NOW(), NOW()),
(301, 300, 2, '查看列表',     'pet.list',       '',     '',                  10, 1, NOW(), NOW()),
(302, 300, 2, '新增宠物/发码', 'pet.create',    '',     '',                   9, 1, NOW(), NOW()),
(303, 300, 2, '启停宠物',     'pet.status',     '',     '',                   8, 1, NOW(), NOW()),
(304, 300, 2, '激活码管理',   'pet.license',    '',     '',                   7, 1, NOW(), NOW())
ON DUPLICATE KEY UPDATE
  `title`       = VALUES(`title`),
  `name`        = VALUES(`name`),
  `path`        = VALUES(`path`),
  `icon`        = VALUES(`icon`),
  `sort`        = VALUES(`sort`),
  `status`      = VALUES(`status`),
  `update_time` = NOW();

-- =========================================================
-- 6. 宠物运营参数种子（幂等；后台可按 group=pet 维护）
-- =========================================================
INSERT INTO `zsk_setting` (`group`, `key`, `value`, `name`, `remark`, `update_time`) VALUES
  ('pet', 'feed_cd',              '600',  '喂食冷却(秒)',   '两次喂食的最小间隔', NOW()),
  ('pet', 'water_cd',             '600',  '喝水冷却(秒)',   '两次喝水的最小间隔', NOW()),
  ('pet', 'pat_cd',               '60',   '抚摸冷却(秒)',   '两次抚摸的最小间隔', NOW()),
  ('pet', 'exp_feed',             '3',    '喂食经验',       '每次喂食获得的经验', NOW()),
  ('pet', 'exp_water',            '2',    '喝水经验',       '每次喝水获得的经验', NOW()),
  ('pet', 'exp_pat',              '1',    '抚摸经验',       '每次抚摸获得的经验', NOW()),
  ('pet', 'decay_sec',            '1200', '衰减间隔(秒)',   '每隔该秒数饱食度与心情各 -1', NOW()),
  ('pet', 'max_devices_default',  '3',    '默认激活设备数', '新建激活码时未指定则用该值', NOW()),
  ('pet', 'level_step',           '100',  '每级所需经验',   '等级 = 经验 / 该值 + 1', NOW()),
  ('pet', 'token_ttl',            '604800', '访问令牌有效期(秒)', '宠物客户端 Access Token 有效期，默认 7 天', NOW()),
  ('pet', 'refresh_ttl',          '31536000', '刷新令牌有效期(秒)', '宠物客户端 Refresh Token 有效期，默认 365 天', NOW())
ON DUPLICATE KEY UPDATE
  `name`        = VALUES(`name`),
  `remark`      = VALUES(`remark`),
  `update_time` = NOW();

-- =========================================================
-- 7. 执行结果校验（应为 4）
-- =========================================================
SELECT COUNT(*) AS created_tables
FROM information_schema.TABLES
WHERE TABLE_SCHEMA = DATABASE()
  AND TABLE_NAME IN (
    'zsk_pet','zsk_pet_license','zsk_pet_device','zsk_pet_log'
  );

-- =========================================================
-- 回滚（默认注释，确认后手工执行；会丢失全部宠物数据）
-- =========================================================
-- DROP TABLE IF EXISTS `zsk_pet_log`;
-- DROP TABLE IF EXISTS `zsk_pet_device`;
-- DROP TABLE IF EXISTS `zsk_pet_license`;
-- DROP TABLE IF EXISTS `zsk_pet`;
-- DELETE FROM `zsk_auth_rule` WHERE `id` IN (300,301,302,303,304);
-- DELETE FROM `zsk_setting` WHERE `group` = 'pet';
