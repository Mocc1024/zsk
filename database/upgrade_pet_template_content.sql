-- =============================================================
--  桌宠模板绑定内容：前台「桌宠集合」里点击桌宠，打开后台选的内容详情页
--  执行顺序：在 upgrade_pet_template.sql 之后
--     php scripts/run_sql.php database/upgrade_pet_template_content.sql
--
--  content_id = 0 表示历史模板还没绑定，后台编辑时必须补选一篇内容。
--  后台下拉只给「已发布且未删除」的内容，和前台 /api/front/content/:id 同口径，
--  否则前台点进去会是 404。
-- =============================================================
SET NAMES utf8mb4;
SET @db := DATABASE();

-- 1. 模板表加绑定内容字段（重复执行自动跳过）
SET @exists := (SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = @db AND TABLE_NAME = 'zsk_pet_template' AND COLUMN_NAME = 'content_id');
SET @sql := IF(@exists = 0, 'ALTER TABLE `zsk_pet_template` ADD COLUMN `content_id` int(10) unsigned NOT NULL DEFAULT 0 COMMENT ''绑定的内容ID，前台桌宠详情页指向该内容'' AFTER `version`', 'SELECT 1');
PREPARE s1 FROM @sql; EXECUTE s1; DEALLOCATE PREPARE s1;

-- 2. 索引：按内容反查模板
SET @exists := (SELECT COUNT(*) FROM information_schema.STATISTICS WHERE TABLE_SCHEMA = @db AND TABLE_NAME = 'zsk_pet_template' AND INDEX_NAME = 'idx_content_id');
SET @sql := IF(@exists = 0, 'CREATE INDEX `idx_content_id` ON `zsk_pet_template` (`content_id`)', 'SELECT 1');
PREPARE s2 FROM @sql; EXECUTE s2; DEALLOCATE PREPARE s2;

SELECT COLUMN_NAME FROM information_schema.COLUMNS
WHERE TABLE_SCHEMA = @db AND TABLE_NAME = 'zsk_pet_template' AND COLUMN_NAME = 'content_id';

-- 回滚（默认注释）
-- ALTER TABLE `zsk_pet_template` DROP INDEX `idx_content_id`, DROP COLUMN `content_id`;
