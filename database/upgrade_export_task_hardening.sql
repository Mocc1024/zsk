-- =============================================================
--  异步导出任务加固：租约 / 下载票据 / 课程下拉权限点
--  依赖：database/upgrade_export_task.sql、database/upgrade_fitness_course_type.sql 已执行
--
--  特性：
--    · 用 information_schema.COLUMNS + PREPARE 判重，脚本可重复执行
--    · 权限点用固定 ID + ON DUPLICATE KEY UPDATE，重复执行不重复插入
--    · 只加字段 / 权限点，不改动已有数据
--
--  执行：php scripts/run_sql.php database/upgrade_export_task_hardening.sql
--  回滚语句见文件末尾（默认注释，需手工执行）
-- =============================================================

SET NAMES utf8mb4;

-- =========================================================
-- 1. 分片处理租约：只有 WAITING 或租约为空/过期的 RUNNING 可领取
-- =========================================================
SET @exist := (
    SELECT COUNT(*) FROM information_schema.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE()
      AND TABLE_NAME = 'zsk_export_task'
      AND COLUMN_NAME = 'processing_until'
);
SET @sql := IF(@exist = 0,
    'ALTER TABLE `zsk_export_task` ADD COLUMN `processing_until` datetime DEFAULT NULL COMMENT ''分片处理租约到期时间，NULL 表示未占用'' AFTER `error`',
    'SELECT ''字段 zsk_export_task.processing_until 已存在，跳过'''
);
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

-- =========================================================
-- 2. 下载票据：任务成功时签发，JWT 不再出现在下载 URL
--    有效期 30 分钟（应用层校验 download_token_expire）
-- =========================================================
SET @exist := (
    SELECT COUNT(*) FROM information_schema.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE()
      AND TABLE_NAME = 'zsk_export_task'
      AND COLUMN_NAME = 'download_token'
);
SET @sql := IF(@exist = 0,
    'ALTER TABLE `zsk_export_task` ADD COLUMN `download_token` varchar(64) NOT NULL DEFAULT '''' COMMENT ''短 TTL 下载票据（bin2hex random_bytes）'' AFTER `processing_until`',
    'SELECT ''字段 zsk_export_task.download_token 已存在，跳过'''
);
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @exist := (
    SELECT COUNT(*) FROM information_schema.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE()
      AND TABLE_NAME = 'zsk_export_task'
      AND COLUMN_NAME = 'download_token_expire'
);
SET @sql := IF(@exist = 0,
    'ALTER TABLE `zsk_export_task` ADD COLUMN `download_token_expire` datetime DEFAULT NULL COMMENT ''下载票据过期时间'' AFTER `download_token`',
    'SELECT ''字段 zsk_export_task.download_token_expire 已存在，跳过'''
);
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

-- =========================================================
-- 3. 课程下拉查看权限点（id 670 已被 fitness.store.course 占用）
--    不覆盖 status，管理员手工启停不会被重复执行重置
-- =========================================================
INSERT INTO `zsk_auth_rule`
    (`id`, `pid`, `type`, `title`, `name`, `path`, `icon`, `sort`, `status`, `create_time`, `update_time`)
VALUES
    (671, 602, 2, '查看课程课时', 'fitness.course.view', '', '', 5, 1, NOW(), NOW())
ON DUPLICATE KEY UPDATE
    `pid` = VALUES(`pid`), `type` = VALUES(`type`), `title` = VALUES(`title`),
    `name` = VALUES(`name`), `sort` = VALUES(`sort`), `update_time` = NOW();

-- =========================================================
-- 4. 执行结果校验（三个字段均应为 1）
-- =========================================================
SELECT COUNT(*) AS hardening_columns
FROM information_schema.COLUMNS
WHERE TABLE_SCHEMA = DATABASE()
  AND TABLE_NAME = 'zsk_export_task'
  AND COLUMN_NAME IN ('processing_until', 'download_token', 'download_token_expire');

-- =========================================================
-- 回滚（默认注释，按需手工执行；执行前请备份）
-- ALTER TABLE `zsk_export_task` DROP COLUMN `download_token_expire`;
-- ALTER TABLE `zsk_export_task` DROP COLUMN `download_token`;
-- ALTER TABLE `zsk_export_task` DROP COLUMN `processing_until`;
-- DELETE FROM `zsk_auth_rule` WHERE `id` = 671;
-- =========================================================
