-- =============================================================
--  桌宠模板：安装包下载地址（外部网盘）
--  执行顺序：在 upgrade_pet_template.sql 之后
--     php scripts/run_sql.php database/upgrade_pet_template_download_links.sql
--
--  每个模板单独配置自己的安装包下载地址，后台「模板库」上传/编辑里的
--  textarea 保存到这里。前台领取页只展示这些地址，不再从本站下载安装包。
--
--  每行一项，格式：名称|链接|提取码（提取码可省略）
--     阿里云盘|https://www.alipan.com/s/xxxx
--     百度网盘|https://pan.baidu.com/s/xxxx|y27p
--  注意：表里已有的 downloads 是「下载次数」，不要混用。
-- =============================================================
SET NAMES utf8mb4;
SET @db := DATABASE();

-- 重复执行自动跳过
SET @exists := (SELECT COUNT(*) FROM information_schema.COLUMNS
                WHERE TABLE_SCHEMA = @db AND TABLE_NAME = 'zsk_pet_template'
                  AND COLUMN_NAME = 'download_links');
SET @sql := IF(@exists = 0,
    'ALTER TABLE `zsk_pet_template` ADD COLUMN `download_links` TEXT NULL COMMENT ''安装包下载地址，每行一项：名称|链接|提取码'' AFTER `description`',
    'SELECT 1');
PREPARE s1 FROM @sql; EXECUTE s1; DEALLOCATE PREPARE s1;

SELECT COLUMN_NAME, COLUMN_TYPE
FROM information_schema.COLUMNS
WHERE TABLE_SCHEMA = @db AND TABLE_NAME = 'zsk_pet_template' AND COLUMN_NAME = 'download_links';

-- 回滚（默认注释）
-- ALTER TABLE `zsk_pet_template` DROP COLUMN `download_links`;
