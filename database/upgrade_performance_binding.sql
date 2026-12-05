-- ============================================================
--  绩效唯一ID绑定：预约 / 消课记录新增 performance_id
--  依赖：upgrade_fitness_course_type.sql
--  特性：幂等加列 + 历史回填（按会员+教练+课程匹配最早有效绩效）
--  执行：php scripts/run_sql.php database/upgrade_performance_binding.sql
-- ============================================================

SET NAMES utf8mb4;

-- ---------------- 预约记录：绑定绩效ID ----------------
SET @c = (SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'zsk_fitness_booking' AND COLUMN_NAME = 'performance_id');
SET @s = IF(@c = 0, 'ALTER TABLE `zsk_fitness_booking` ADD COLUMN `performance_id` int(10) unsigned NOT NULL DEFAULT 0 COMMENT ''绑定绩效记录ID（冲销占用判断）'' AFTER `course_id`', 'SELECT 1');
PREPARE stmt FROM @s;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

-- ---------------- 消课记录：继承预约的绩效ID ----------------
SET @c = (SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'zsk_fitness_lesson_consume' AND COLUMN_NAME = 'performance_id');
SET @s = IF(@c = 0, 'ALTER TABLE `zsk_fitness_lesson_consume` ADD COLUMN `performance_id` int(10) unsigned NOT NULL DEFAULT 0 COMMENT ''绑定绩效记录ID（来自预约）'' AFTER `course_id`', 'SELECT 1');
PREPARE stmt FROM @s;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

-- ---------------- 历史预约回填：同会员+教练+课程的最早有效绩效 ----------------
UPDATE `zsk_fitness_booking` b
JOIN `zsk_fitness_performance` p
  ON p.member_id = b.member_id AND p.coach_id = b.coach_id AND p.course_id = b.course_id
LEFT JOIN `zsk_fitness_performance` earlier
  ON earlier.member_id = p.member_id AND earlier.coach_id = p.coach_id AND earlier.course_id = p.course_id
 AND earlier.reverse_of = 0 AND earlier.amount >= 0 AND earlier.id < p.id
SET b.performance_id = p.id
WHERE b.performance_id = 0 AND b.course_id > 0
  AND p.reverse_of = 0 AND p.amount >= 0
  AND earlier.id IS NULL;

-- ---------------- 历史消课回填：优先继承预约的绩效ID ----------------
UPDATE `zsk_fitness_lesson_consume` c
JOIN `zsk_fitness_booking` b ON c.booking_id = b.id
SET c.performance_id = b.performance_id
WHERE c.performance_id = 0 AND b.performance_id > 0;

-- ---------------- 历史消课回填：兜底按同会员+教练+课程匹配最早绩效 ----------------
UPDATE `zsk_fitness_lesson_consume` c
JOIN `zsk_fitness_booking` b ON c.booking_id = b.id
JOIN `zsk_fitness_performance` p
  ON p.member_id = c.member_id AND p.coach_id = b.coach_id AND p.course_id = c.course_id
LEFT JOIN `zsk_fitness_performance` earlier
  ON earlier.member_id = p.member_id AND earlier.coach_id = p.coach_id AND earlier.course_id = p.course_id
 AND earlier.reverse_of = 0 AND earlier.amount >= 0 AND earlier.id < p.id
SET c.performance_id = p.id
WHERE c.performance_id = 0 AND c.course_id > 0
  AND p.reverse_of = 0 AND p.amount >= 0
  AND earlier.id IS NULL;

-- ============================================================
--  回滚（默认注释，按需手工执行；执行前请备份）
-- ALTER TABLE `zsk_fitness_booking` DROP COLUMN `performance_id`;
-- ALTER TABLE `zsk_fitness_lesson_consume` DROP COLUMN `performance_id`;
-- ============================================================
