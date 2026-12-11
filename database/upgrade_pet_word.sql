-- =============================================================
--  桌宠词库管理（后台「桌面宠物 → 词库管理」）
--
--  功能：
--    1) 新建 zsk_pet_word 词库表
--    2) 后台菜单 + 权限点（按 name 幂等，父级动态取「桌面宠物」）
--    3) 成长规则新增「自动说话间隔」配置项（默认 0 = 关闭）
--
--  幂等：可重复执行，不会插入重复菜单/配置。
--  执行：php scripts/run_sql.php database/upgrade_pet_word.sql
--
--  绑定规则：pet_type 为空 = 全部模板通用；填了 pet_type 则只对同类桌宠生效。
-- =============================================================
SET NAMES utf8mb4;

-- -------------------------------------------------------------
-- 1. 词库表
-- -------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `zsk_pet_word` (
  `id`          int(10) unsigned NOT NULL AUTO_INCREMENT COMMENT '主键',
  `content`     varchar(255) NOT NULL DEFAULT '' COMMENT '词条内容（桌宠说出的一句话）',
  `pet_type`    varchar(50)  NOT NULL DEFAULT '' COMMENT '绑定宠物类型，空=全部模板通用',
  `sort`        smallint(5) unsigned NOT NULL DEFAULT '0' COMMENT '排序，越大越靠前',
  `status`      tinyint(1) NOT NULL DEFAULT '1' COMMENT '状态：1启用 0停用',
  `admin_id`    int(10) unsigned NOT NULL DEFAULT '0' COMMENT '创建管理员ID',
  `create_time` datetime DEFAULT NULL,
  `update_time` datetime DEFAULT NULL,
  `delete_time` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_pet_type` (`pet_type`),
  KEY `idx_status_sort` (`status`, `sort`),
  KEY `idx_delete` (`delete_time`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='桌宠词库表';

-- -------------------------------------------------------------
-- 2. 后台菜单：桌面宠物 → 词库管理
--    父级按 name='pet' 动态取，避免不同环境 id 不同。
-- -------------------------------------------------------------
SET @pet_pid := (SELECT `id` FROM `zsk_auth_rule` WHERE `name` = 'pet' AND `delete_time` IS NULL ORDER BY `id` LIMIT 1);

INSERT INTO `zsk_auth_rule` (`pid`, `type`, `title`, `name`, `path`, `icon`, `sort`, `status`, `create_time`, `update_time`)
SELECT @pet_pid, 1, '词库管理', 'pet.word.page', '/pet/word', 'SoundOutlined', 7, 1, NOW(), NOW()
FROM DUAL
WHERE @pet_pid > 0
  AND NOT EXISTS (SELECT 1 FROM `zsk_auth_rule` WHERE `name` = 'pet.word.page');

SET @word_pid := (SELECT `id` FROM `zsk_auth_rule` WHERE `name` = 'pet.word.page' AND `delete_time` IS NULL ORDER BY `id` LIMIT 1);

-- 权限点：查看 / 新增 / 编辑 / 启停 / 删除
INSERT INTO `zsk_auth_rule` (`pid`, `type`, `title`, `name`, `path`, `icon`, `sort`, `status`, `create_time`, `update_time`)
SELECT @word_pid, 2, t.title, t.name, '', '', t.sort, 1, NOW(), NOW()
FROM (
  SELECT '查看词库' AS title, 'pet.word.list'   AS name, 10 AS sort
  UNION ALL SELECT '新增词条', 'pet.word.create', 9
  UNION ALL SELECT '编辑词条', 'pet.word.update', 8
  UNION ALL SELECT '启停词条', 'pet.word.status', 7
  UNION ALL SELECT '删除词条', 'pet.word.delete', 6
) t
WHERE @word_pid > 0
  AND NOT EXISTS (SELECT 1 FROM `zsk_auth_rule` r WHERE r.`name` = t.name);

-- -------------------------------------------------------------
-- 3. 成长规则：自动说话间隔（秒，0 = 关闭）
--    早期版本这里写的是 auto_say_min（分钟），已由
--    upgrade_pet_word_sec.sql 迁移为 auto_say_sec，此处同步改秒，
--    避免重跑本脚本时把废弃的分钟键又插回来。
-- -------------------------------------------------------------
INSERT INTO `zsk_setting` (`group`, `key`, `value`, `name`, `remark`, `update_time`)
VALUES ('pet', 'auto_say_sec', '0', '自动说话间隔(秒)', '桌宠每隔多少秒自己说一句词库内容，0 表示关闭；86400 秒 = 1 天', NOW())
ON DUPLICATE KEY UPDATE `name` = VALUES(`name`), `remark` = VALUES(`remark`);

-- -------------------------------------------------------------
-- 4. 自查
-- -------------------------------------------------------------
SELECT `id`, `pid`, `type`, `title`, `name`, `path` FROM `zsk_auth_rule` WHERE `name` LIKE 'pet.word%' ORDER BY `id`;
SELECT `group`, `key`, `value`, `name` FROM `zsk_setting` WHERE `group` = 'pet' AND `key` = 'auto_say_sec';
SELECT COUNT(*) AS word_table_ok FROM information_schema.TABLES WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'zsk_pet_word';
