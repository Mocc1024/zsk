-- =============================================================
--  桌宠领取链接：保存领取时生成的登录密码明文
--  执行顺序：在 upgrade_pet_claim.sql 之后
--     php scripts/run_sql.php database/upgrade_pet_claim_password_plain.sql
--
--  领取页复看时不再隐藏登录密码，因此要把领取当时生成的明文
--  存到领取记录里（zsk_user 只存哈希，无法反推）。
--  只有拿着领取时下发、存在该浏览器 localStorage 的 view_key
--  才能通过 view 接口读回，别人拿到链接仍看不到。
-- =============================================================
SET NAMES utf8mb4;
SET @db := DATABASE();

-- 重复执行自动跳过
SET @exists := (SELECT COUNT(*) FROM information_schema.COLUMNS
                WHERE TABLE_SCHEMA = @db AND TABLE_NAME = 'zsk_pet_claim'
                  AND COLUMN_NAME = 'password_plain');
SET @sql := IF(@exists = 0,
    'ALTER TABLE `zsk_pet_claim` ADD COLUMN `password_plain` varchar(64) NOT NULL DEFAULT '''' COMMENT ''领取时生成的登录密码明文，供同浏览器复看'' AFTER `license_code`',
    'SELECT 1');
PREPARE s1 FROM @sql; EXECUTE s1; DEALLOCATE PREPARE s1;

SELECT COLUMN_NAME, COLUMN_TYPE
FROM information_schema.COLUMNS
WHERE TABLE_SCHEMA = @db AND TABLE_NAME = 'zsk_pet_claim' AND COLUMN_NAME = 'password_plain';

-- 回滚（默认注释）
-- ALTER TABLE `zsk_pet_claim` DROP COLUMN `password_plain`;
