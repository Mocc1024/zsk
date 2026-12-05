-- ============================================================
--  全民健身模块：课程类型管理（按门店维护，业务记录存名称快照）
--  依赖：upgrade_fitness_v1.sql、upgrade_fitness_booking.sql、upgrade_fitness_menu.sql
--  特性：幂等建表 / 幂等加列 / 幂等权限点，InnoDB + utf8mb4
--  执行：php scripts/run_sql.php database/upgrade_fitness_course_type.sql
--  说明：历史绩效 / 预约 / 消课记录不回填，course_id=0、course_name=''，前端显示「-」
-- ============================================================

SET NAMES utf8mb4;

-- ---------------- 课程类型表（同一门店内按名称去重，软删除） ----------------
CREATE TABLE IF NOT EXISTS `zsk_fitness_course_type` (
  `id`          int(10) unsigned NOT NULL AUTO_INCREMENT COMMENT '主键',
  `store_id`    int(10) unsigned NOT NULL DEFAULT 0 COMMENT '所属门店ID',
  `name`        varchar(100) NOT NULL DEFAULT '' COMMENT '课程名称（课程类型）',
  `sort`        int(11) NOT NULL DEFAULT 0 COMMENT '排序，越大越靠前',
  `create_time` datetime DEFAULT NULL,
  `update_time` datetime DEFAULT NULL,
  `delete_time` datetime DEFAULT NULL COMMENT '软删除时间',
  PRIMARY KEY (`id`),
  KEY `idx_store` (`store_id`, `sort`),
  KEY `idx_delete` (`delete_time`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='全民健身-门店课程类型';

-- ---------------- 绩效记录：课程类型快照（冲销记录沿用原值） ----------------
SET @c = (SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'zsk_fitness_performance' AND COLUMN_NAME = 'course_id');
SET @s = IF(@c = 0, 'ALTER TABLE `zsk_fitness_performance` ADD COLUMN `course_id` int(10) unsigned NOT NULL DEFAULT 0 COMMENT ''课程类型ID（快照）'' AFTER `store_id`', 'SELECT 1');
PREPARE stmt FROM @s;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;
SET @c = (SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'zsk_fitness_performance' AND COLUMN_NAME = 'course_name');
SET @s = IF(@c = 0, 'ALTER TABLE `zsk_fitness_performance` ADD COLUMN `course_name` varchar(100) NOT NULL DEFAULT '''' COMMENT ''课程名称快照'' AFTER `course_id`', 'SELECT 1');
PREPARE stmt FROM @s;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

-- ---------------- 预约记录：课程类型快照（消课时自动继承） ----------------
SET @c = (SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'zsk_fitness_booking' AND COLUMN_NAME = 'course_id');
SET @s = IF(@c = 0, 'ALTER TABLE `zsk_fitness_booking` ADD COLUMN `course_id` int(10) unsigned NOT NULL DEFAULT 0 COMMENT ''课程类型ID（快照）'' AFTER `member_id`', 'SELECT 1');
PREPARE stmt FROM @s;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;
SET @c = (SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'zsk_fitness_booking' AND COLUMN_NAME = 'course_name');
SET @s = IF(@c = 0, 'ALTER TABLE `zsk_fitness_booking` ADD COLUMN `course_name` varchar(100) NOT NULL DEFAULT '''' COMMENT ''课程名称快照'' AFTER `course_id`', 'SELECT 1');
PREPARE stmt FROM @s;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

-- ---------------- 消课记录：课程类型快照（来自预约） ----------------
SET @c = (SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'zsk_fitness_lesson_consume' AND COLUMN_NAME = 'course_id');
SET @s = IF(@c = 0, 'ALTER TABLE `zsk_fitness_lesson_consume` ADD COLUMN `course_id` int(10) unsigned NOT NULL DEFAULT 0 COMMENT ''课程类型ID（来自预约快照）'' AFTER `booking_id`', 'SELECT 1');
PREPARE stmt FROM @s;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;
SET @c = (SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'zsk_fitness_lesson_consume' AND COLUMN_NAME = 'course_name');
SET @s = IF(@c = 0, 'ALTER TABLE `zsk_fitness_lesson_consume` ADD COLUMN `course_name` varchar(100) NOT NULL DEFAULT '''' COMMENT ''课程名称快照'' AFTER `course_id`', 'SELECT 1');
PREPARE stmt FROM @s;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

-- ---------------- 权限点（挂在门店管理 602 下，无新增菜单） ----------------
INSERT INTO `zsk_auth_rule` (`id`, `pid`, `type`, `title`, `name`, `path`, `icon`, `sort`, `status`, `create_time`, `update_time`) VALUES
(670, 602, 2, '课程类型管理', 'fitness.store.course', '', '', 6, 1, NOW(), NOW())
ON DUPLICATE KEY UPDATE
  `pid` = VALUES(`pid`), `type` = VALUES(`type`), `title` = VALUES(`title`),
  `name` = VALUES(`name`), `sort` = VALUES(`sort`), `status` = VALUES(`status`),
  `update_time` = NOW();

-- ---------------- 授权提示 ----------------
-- 超级管理员组 rules='*' 自动拥有。其他用户组请在后台「系统管理 → 用户组管理」
-- 勾选权限点 ID 670；仅使用绩效 / 预约 / 消课的管理员不需要此权限，
-- 课程下拉走 /fitness/course-type/options（只需登录）。

-- ============================================================
--  回滚（默认注释，按需手工执行；执行前请备份）
-- DROP TABLE IF EXISTS `zsk_fitness_course_type`;
-- ALTER TABLE `zsk_fitness_performance` DROP COLUMN `course_id`, DROP COLUMN `course_name`;
-- ALTER TABLE `zsk_fitness_booking` DROP COLUMN `course_id`, DROP COLUMN `course_name`;
-- ALTER TABLE `zsk_fitness_lesson_consume` DROP COLUMN `course_id`, DROP COLUMN `course_name`;
-- DELETE FROM `zsk_auth_rule` WHERE `id` = 670;
-- ============================================================
