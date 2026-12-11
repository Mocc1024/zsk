-- =============================================================
--  桌宠模板绑定：发码时锁定模板，激活码只能给对应安装包用
--  执行顺序：在 upgrade_pet_v1.sql、upgrade_pet_template.sql 之后
--     php scripts/run_sql.php database/upgrade_pet_template_bind.sql
--
--  模板标识 template_key = pet_type@version（如 xmas-tree@2.0.1），
--  与客户端 package.json 的 version + 内置 petType 一致，不依赖数据库自增 ID。
--  历史宠物/激活码 template_key 为空，按旧逻辑放行，不打断老用户。
-- =============================================================
SET NAMES utf8mb4;
SET @db := DATABASE();

-- 1. 宠物实例：记录来自哪个模板
SET @exists := (SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = @db AND TABLE_NAME = 'zsk_pet' AND COLUMN_NAME = 'template_id');
SET @sql := IF(@exists = 0, 'ALTER TABLE `zsk_pet` ADD COLUMN `template_id` int(10) unsigned NOT NULL DEFAULT 0 COMMENT ''来源模板ID'' AFTER `pet_type`', 'SELECT 1');
PREPARE s1 FROM @sql; EXECUTE s1; DEALLOCATE PREPARE s1;

SET @exists := (SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = @db AND TABLE_NAME = 'zsk_pet' AND COLUMN_NAME = 'template_key');
SET @sql := IF(@exists = 0, 'ALTER TABLE `zsk_pet` ADD COLUMN `template_key` varchar(120) NOT NULL DEFAULT '''' COMMENT ''模板标识 pet_type@version'' AFTER `template_id`', 'SELECT 1');
PREPARE s2 FROM @sql; EXECUTE s2; DEALLOCATE PREPARE s2;

-- 2. 激活码：真正用来校验安装包的是这一列
SET @exists := (SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = @db AND TABLE_NAME = 'zsk_pet_license' AND COLUMN_NAME = 'template_id');
SET @sql := IF(@exists = 0, 'ALTER TABLE `zsk_pet_license` ADD COLUMN `template_id` int(10) unsigned NOT NULL DEFAULT 0 COMMENT ''绑定的模板ID'' AFTER `pet_id`', 'SELECT 1');
PREPARE s3 FROM @sql; EXECUTE s3; DEALLOCATE PREPARE s3;

SET @exists := (SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = @db AND TABLE_NAME = 'zsk_pet_license' AND COLUMN_NAME = 'template_key');
SET @sql := IF(@exists = 0, 'ALTER TABLE `zsk_pet_license` ADD COLUMN `template_key` varchar(120) NOT NULL DEFAULT '''' COMMENT ''绑定的模板标识，激活时必须匹配'' AFTER `template_id`', 'SELECT 1');
PREPARE s4 FROM @sql; EXECUTE s4; DEALLOCATE PREPARE s4;

-- 3. 模板表补 template_key（upgrade_pet_template.sql 已含时自动跳过）
SET @exists := (SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = @db AND TABLE_NAME = 'zsk_pet_template' AND COLUMN_NAME = 'template_key');
SET @sql := IF(@exists = 0, 'ALTER TABLE `zsk_pet_template` ADD COLUMN `template_key` varchar(120) NOT NULL DEFAULT '''' COMMENT ''模板标识 pet_type@version，客户端据此校验'' AFTER `version`', 'SELECT 1');
PREPARE s5 FROM @sql; EXECUTE s5; DEALLOCATE PREPARE s5;

-- 已有模板回填 key（版本号为空的用 template-N，避免空 key 成为通用钥匙）
UPDATE `zsk_pet_template`
SET `template_key` = CONCAT(`pet_type`, '@', IF(`version` = '', CONCAT('template-', `id`), `version`))
WHERE `template_key` = '';

-- 索引：按 key 查模板、按模板统计宠物（重复执行时跳过已存在的索引）
SET @exists := (SELECT COUNT(*) FROM information_schema.STATISTICS WHERE TABLE_SCHEMA = @db AND TABLE_NAME = 'zsk_pet_template' AND INDEX_NAME = 'idx_template_key');
SET @sql := IF(@exists = 0, 'CREATE INDEX `idx_template_key` ON `zsk_pet_template` (`template_key`)', 'SELECT 1');
PREPARE s6 FROM @sql; EXECUTE s6; DEALLOCATE PREPARE s6;

SET @exists := (SELECT COUNT(*) FROM information_schema.STATISTICS WHERE TABLE_SCHEMA = @db AND TABLE_NAME = 'zsk_pet' AND INDEX_NAME = 'idx_pet_template');
SET @sql := IF(@exists = 0, 'CREATE INDEX `idx_pet_template` ON `zsk_pet` (`template_id`)', 'SELECT 1');
PREPARE s7 FROM @sql; EXECUTE s7; DEALLOCATE PREPARE s7;

SET @exists := (SELECT COUNT(*) FROM information_schema.STATISTICS WHERE TABLE_SCHEMA = @db AND TABLE_NAME = 'zsk_pet_license' AND INDEX_NAME = 'idx_license_template');
SET @sql := IF(@exists = 0, 'CREATE INDEX `idx_license_template` ON `zsk_pet_license` (`template_id`)', 'SELECT 1');
PREPARE s8 FROM @sql; EXECUTE s8; DEALLOCATE PREPARE s8;

SELECT COLUMN_NAME FROM information_schema.COLUMNS
WHERE TABLE_SCHEMA = @db AND TABLE_NAME IN ('zsk_pet', 'zsk_pet_license', 'zsk_pet_template')
  AND COLUMN_NAME = 'template_key'
ORDER BY TABLE_NAME;

-- 回滚（默认注释）
-- ALTER TABLE `zsk_pet` DROP COLUMN `template_id`, DROP COLUMN `template_key`;
-- ALTER TABLE `zsk_pet_license` DROP COLUMN `template_id`, DROP COLUMN `template_key`;
-- ALTER TABLE `zsk_pet_template` DROP COLUMN `template_key`;
