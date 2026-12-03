-- ============================================================
--  全民健身模块：消课改为关联预约记录
--  依赖：upgrade_fitness_v1.sql、upgrade_fitness_booking*.sql
--  执行：php scripts/run_sql.php database/upgrade_fitness_consume_booking.sql
--  特性：booking_id 允许 NULL（兼容旧手工消课记录），同一预约只能消课一次
-- ============================================================

SET NAMES utf8mb4;

ALTER TABLE `zsk_fitness_lesson_consume`
  ADD COLUMN `booking_id` int(10) unsigned DEFAULT NULL COMMENT '关联预约ID，NULL=旧手工消课记录' AFTER `member_id`,
  ADD UNIQUE KEY `uk_booking` (`booking_id`);
