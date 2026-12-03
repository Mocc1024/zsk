-- ============================================================
--  全民健身模块：预约课程由「单个时间点」改为「起止时间段」
--  适用：已执行过中间版 upgrade_fitness_booking_time.sql 的库（含 book_time 字段）
--  线上新装：只需执行 upgrade_fitness_booking.sql，不需要本脚本
--  执行：php scripts/run_sql.php database/upgrade_fitness_booking_range.sql
--  注意：本脚本非幂等，只需执行一次；执行前请备份
-- ============================================================

SET NAMES utf8mb4;

ALTER TABLE `zsk_fitness_booking`
  DROP INDEX `uk_coach_time`,
  DROP COLUMN `book_time`,
  ADD COLUMN `start_time` datetime NOT NULL DEFAULT '2026-01-01 00:00:00' COMMENT '预约开始时间（年月日 时分，秒固定为00）' AFTER `member_id`,
  ADD COLUMN `end_time` datetime NOT NULL DEFAULT '2026-01-01 01:00:00' COMMENT '预约结束时间（年月日 时分，秒固定为00）' AFTER `start_time`,
  ADD KEY `idx_coach_time` (`coach_id`, `start_time`, `end_time`),
  ADD KEY `idx_time` (`start_time`);
