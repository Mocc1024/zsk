-- ============================================================
--  全民健身模块：业务一致性与并发加固（幂等，可重复执行）
--  依赖：upgrade_fitness_v1.sql / upgrade_fitness_booking.sql /
--        upgrade_fitness_course_type.sql / upgrade_performance_binding.sql
--  执行：php scripts/run_sql.php database/upgrade_fitness_hardening.sql
--  要求：MySQL 5.7+（使用 STORED 生成列）；执行前请备份。
--
--  本脚本做四件事：
--   1. 冲销关系唯一化：reverse_key 生成列 + 唯一索引；
--   2. 课程类型 / 办卡档案、教练档案等业务唯一键；
--   3. 绩效与消课 / 预约的关联索引；
--   4. 历史重复数据清理（只清理明确可判定的重复项，见各处注释）。
--
--  幂等实现：所有 DDL 先查 information_schema，用 PREPARE 动态执行；
--  所有清理 UPDATE 以「保留 id 最小的一条」为条件，重复执行不再改动数据。
-- ============================================================

SET NAMES utf8mb4;

-- ------------------------------------------------------------
-- 1a. 历史重复冲销关系清理
--     同一原记录存在多条冲销行时，只保留最早一条（MIN(id)）作为有效冲销，
--     其余重复行把 reverse_of 置 0（生成列随之变为 NULL）。
--     注意：这些行仍保留负数 amount/lessons，业务上依旧识别为「冲销记录」，
--     只是不再占据 reverse_of 的唯一槽位，避免误删业绩流水。
-- ------------------------------------------------------------
UPDATE `zsk_fitness_performance` dup
INNER JOIN (
    SELECT `reverse_of`, MIN(`id`) AS `keep_id`
    FROM `zsk_fitness_performance`
    WHERE `reverse_of` > 0
    GROUP BY `reverse_of`
    HAVING COUNT(*) > 1
) k ON k.`reverse_of` = dup.`reverse_of`
SET dup.`reverse_of` = 0
WHERE dup.`reverse_of` > 0 AND dup.`id` <> k.`keep_id`;

UPDATE `zsk_fitness_member_card` dup
INNER JOIN (
    SELECT `reverse_of`, MIN(`id`) AS `keep_id`
    FROM `zsk_fitness_member_card`
    WHERE `reverse_of` > 0
    GROUP BY `reverse_of`
    HAVING COUNT(*) > 1
) k ON k.`reverse_of` = dup.`reverse_of`
SET dup.`reverse_of` = 0
WHERE dup.`reverse_of` > 0 AND dup.`id` <> k.`keep_id`;

-- ------------------------------------------------------------
-- 1b. reverse_key 生成列 + 唯一索引
--     不能直接 UNIQUE(reverse_of)：正常记录 reverse_of 全为 0 会互相冲突。
--     生成列只在 reverse_of > 0 时取原记录 ID，否则为 NULL（MySQL 唯一索引
--     允许多个 NULL），从而既防重复冲销又不影响正常记录。
-- ------------------------------------------------------------
SET @c = (SELECT COUNT(*) FROM information_schema.COLUMNS
          WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'zsk_fitness_performance'
            AND COLUMN_NAME = 'reverse_key');
SET @s = IF(@c = 0,
    'ALTER TABLE `zsk_fitness_performance` ADD COLUMN `reverse_key` int(10) unsigned GENERATED ALWAYS AS (IF(`reverse_of` > 0, `reverse_of`, NULL)) STORED COMMENT ''冲销关系唯一键（重复冲销为NULL）''',
    'SELECT 1');
PREPARE stmt FROM @s;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

SET @i = (SELECT COUNT(*) FROM information_schema.STATISTICS
          WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'zsk_fitness_performance'
            AND INDEX_NAME = 'uk_reverse_key');
SET @s = IF(@i = 0,
    'ALTER TABLE `zsk_fitness_performance` ADD UNIQUE KEY `uk_reverse_key` (`reverse_key`)',
    'SELECT 1');
PREPARE stmt FROM @s;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

SET @c = (SELECT COUNT(*) FROM information_schema.COLUMNS
          WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'zsk_fitness_member_card'
            AND COLUMN_NAME = 'reverse_key');
SET @s = IF(@c = 0,
    'ALTER TABLE `zsk_fitness_member_card` ADD COLUMN `reverse_key` int(10) unsigned GENERATED ALWAYS AS (IF(`reverse_of` > 0, `reverse_of`, NULL)) STORED COMMENT ''冲销关系唯一键（重复冲销为NULL）''',
    'SELECT 1');
PREPARE stmt FROM @s;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

SET @i = (SELECT COUNT(*) FROM information_schema.STATISTICS
          WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'zsk_fitness_member_card'
            AND INDEX_NAME = 'uk_reverse_key');
SET @s = IF(@i = 0,
    'ALTER TABLE `zsk_fitness_member_card` ADD UNIQUE KEY `uk_reverse_key` (`reverse_key`)',
    'SELECT 1');
PREPARE stmt FROM @s;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

-- ------------------------------------------------------------
-- 2a. 课程类型唯一：同一门店下启用状态的名称唯一。
--     历史重复（同门店同名且均未删除）保留最早一条，其余写 delete_time 软删除；
--     已软删除的记录生成列为 NULL，不参与唯一约束。
-- ------------------------------------------------------------
UPDATE `zsk_fitness_course_type` dup
INNER JOIN (
    SELECT `store_id`, `name`, MIN(`id`) AS `keep_id`
    FROM `zsk_fitness_course_type`
    WHERE `delete_time` IS NULL
    GROUP BY `store_id`, `name`
    HAVING COUNT(*) > 1
) k ON k.`store_id` = dup.`store_id` AND k.`name` = dup.`name`
SET dup.`delete_time` = NOW()
WHERE dup.`delete_time` IS NULL AND dup.`id` <> k.`keep_id`;

SET @c = (SELECT COUNT(*) FROM information_schema.COLUMNS
          WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'zsk_fitness_course_type'
            AND COLUMN_NAME = 'active_name_key');
SET @s = IF(@c = 0,
    'ALTER TABLE `zsk_fitness_course_type` ADD COLUMN `active_name_key` varchar(150) GENERATED ALWAYS AS (IF(`delete_time` IS NULL, CONCAT(CAST(`store_id` AS CHAR), CAST(0x3A AS CHAR), `name`), NULL)) STORED COMMENT ''启用课程唯一键''',
    'SELECT 1');
PREPARE stmt FROM @s;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

SET @i = (SELECT COUNT(*) FROM information_schema.STATISTICS
          WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'zsk_fitness_course_type'
            AND INDEX_NAME = 'uk_active_name');
SET @s = IF(@i = 0,
    'ALTER TABLE `zsk_fitness_course_type` ADD UNIQUE KEY `uk_active_name` (`active_name_key`)',
    'SELECT 1');
PREPARE stmt FROM @s;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

-- ------------------------------------------------------------
-- 2b. 档案手机号唯一（会员 / 教练）
--     历史重复手机号保留最早一条，其余清空档案手机号（zsk_user 账号不受影响），
--     空字符串通过生成列转成 NULL，允许多个未填手机号的档案共存。
--     跨表（会员 vs 教练）唯一仍由控制器前置校验保证。
-- ------------------------------------------------------------
UPDATE `zsk_fitness_member` dup
INNER JOIN (
    SELECT `mobile`, MIN(`id`) AS `keep_id`
    FROM `zsk_fitness_member`
    WHERE `mobile` <> ''
    GROUP BY `mobile`
    HAVING COUNT(*) > 1
) k ON k.`mobile` = dup.`mobile`
SET dup.`mobile` = ''
WHERE dup.`mobile` <> '' AND dup.`id` <> k.`keep_id`;

SET @c = (SELECT COUNT(*) FROM information_schema.COLUMNS
          WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'zsk_fitness_member'
            AND COLUMN_NAME = 'mobile_key');
SET @s = IF(@c = 0,
    'ALTER TABLE `zsk_fitness_member` ADD COLUMN `mobile_key` varchar(20) GENERATED ALWAYS AS (IF(`mobile` <> '''', `mobile`, NULL)) STORED COMMENT ''档案手机号唯一键''',
    'SELECT 1');
PREPARE stmt FROM @s;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

SET @i = (SELECT COUNT(*) FROM information_schema.STATISTICS
          WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'zsk_fitness_member'
            AND INDEX_NAME = 'uk_mobile_key');
SET @s = IF(@i = 0,
    'ALTER TABLE `zsk_fitness_member` ADD UNIQUE KEY `uk_mobile_key` (`mobile_key`)',
    'SELECT 1');
PREPARE stmt FROM @s;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

UPDATE `zsk_fitness_coach` dup
INNER JOIN (
    SELECT `mobile`, MIN(`id`) AS `keep_id`
    FROM `zsk_fitness_coach`
    WHERE `mobile` <> ''
    GROUP BY `mobile`
    HAVING COUNT(*) > 1
) k ON k.`mobile` = dup.`mobile`
SET dup.`mobile` = ''
WHERE dup.`mobile` <> '' AND dup.`id` <> k.`keep_id`;

SET @c = (SELECT COUNT(*) FROM information_schema.COLUMNS
          WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'zsk_fitness_coach'
            AND COLUMN_NAME = 'mobile_key');
SET @s = IF(@c = 0,
    'ALTER TABLE `zsk_fitness_coach` ADD COLUMN `mobile_key` varchar(20) GENERATED ALWAYS AS (IF(`mobile` <> '''', `mobile`, NULL)) STORED COMMENT ''档案手机号唯一键''',
    'SELECT 1');
PREPARE stmt FROM @s;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

SET @i = (SELECT COUNT(*) FROM information_schema.STATISTICS
          WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'zsk_fitness_coach'
            AND INDEX_NAME = 'uk_mobile_key');
SET @s = IF(@i = 0,
    'ALTER TABLE `zsk_fitness_coach` ADD UNIQUE KEY `uk_mobile_key` (`mobile_key`)',
    'SELECT 1');
PREPARE stmt FROM @s;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

-- ------------------------------------------------------------
-- 3. 关联查询索引：预约 / 消课按绩效 ID 反查，绩效按会员+教练+课程聚合
-- ------------------------------------------------------------
SET @c = (SELECT COUNT(*) FROM information_schema.COLUMNS
          WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'zsk_fitness_booking'
            AND COLUMN_NAME = 'performance_id');
SET @i = (SELECT COUNT(*) FROM information_schema.STATISTICS
          WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'zsk_fitness_booking'
            AND INDEX_NAME = 'idx_performance_id');
SET @s = IF(@c > 0 AND @i = 0,
    'ALTER TABLE `zsk_fitness_booking` ADD KEY `idx_performance_id` (`performance_id`)',
    'SELECT 1');
PREPARE stmt FROM @s;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

SET @c = (SELECT COUNT(*) FROM information_schema.COLUMNS
          WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'zsk_fitness_lesson_consume'
            AND COLUMN_NAME = 'performance_id');
SET @i = (SELECT COUNT(*) FROM information_schema.STATISTICS
          WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'zsk_fitness_lesson_consume'
            AND INDEX_NAME = 'idx_performance_id');
SET @s = IF(@c > 0 AND @i = 0,
    'ALTER TABLE `zsk_fitness_lesson_consume` ADD KEY `idx_performance_id` (`performance_id`)',
    'SELECT 1');
PREPARE stmt FROM @s;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

SET @i = (SELECT COUNT(*) FROM information_schema.STATISTICS
          WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'zsk_fitness_performance'
            AND INDEX_NAME = 'idx_member_coach_course');
SET @s = IF(@i = 0,
    'ALTER TABLE `zsk_fitness_performance` ADD KEY `idx_member_coach_course` (`member_id`, `coach_id`, `course_id`, `id`)',
    'SELECT 1');
PREPARE stmt FROM @s;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

-- ============================================================
--  回滚（默认注释，按需手工执行；执行前请备份）
-- ALTER TABLE `zsk_fitness_performance` DROP INDEX `uk_reverse_key`, DROP COLUMN `reverse_key`, DROP INDEX `idx_member_coach_course`;
-- ALTER TABLE `zsk_fitness_member_card` DROP INDEX `uk_reverse_key`, DROP COLUMN `reverse_key`;
-- ALTER TABLE `zsk_fitness_course_type` DROP INDEX `uk_active_name`, DROP COLUMN `active_name_key`;
-- ALTER TABLE `zsk_fitness_member` DROP INDEX `uk_mobile_key`, DROP COLUMN `mobile_key`;
-- ALTER TABLE `zsk_fitness_coach` DROP INDEX `uk_mobile_key`, DROP COLUMN `mobile_key`;
-- ALTER TABLE `zsk_fitness_booking` DROP INDEX `idx_performance_id`;
-- ALTER TABLE `zsk_fitness_lesson_consume` DROP INDEX `idx_performance_id`;
-- ============================================================
