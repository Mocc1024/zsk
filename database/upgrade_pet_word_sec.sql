-- =============================================================
--  自动说话间隔：单位由「分钟」改为「秒」
--
--  背景：分钟粒度太粗（最小 1 分钟），运营想按 10 秒、30 秒验证效果，
--        所以配置项换成 pet.auto_say_sec，范围为 0–86400 秒。
--
--  兼容：把旧的 pet.auto_say_min 值 ×60 迁到新键（旧值为 0 时保持关闭），
--        迁移完删除旧键，避免后台出现两份同名配置。
--
--  幂等：可重复执行；第二次执行时旧键已不存在，不会重复换算。
--  执行：php scripts/run_sql.php database/upgrade_pet_word_sec.sql
-- =============================================================
SET NAMES utf8mb4;

INSERT INTO `zsk_setting` (`group`, `key`, `value`, `name`, `remark`, `update_time`)
VALUES ('pet', 'auto_say_sec', '0', '自动说话间隔(秒)', '桌宠每隔多少秒自己说一句词库内容，0 表示关闭；86400 秒 = 1 天', NOW())
ON DUPLICATE KEY UPDATE `name` = VALUES(`name`), `remark` = VALUES(`remark`);

SET @old_min := (SELECT CAST(`value` AS UNSIGNED) FROM `zsk_setting` WHERE `group` = 'pet' AND `key` = 'auto_say_min' LIMIT 1);

UPDATE `zsk_setting` SET `value` = CAST(@old_min * 60 AS CHAR), `update_time` = NOW() WHERE `group` = 'pet' AND `key` = 'auto_say_sec' AND @old_min > 0;

DELETE FROM `zsk_setting` WHERE `group` = 'pet' AND `key` = 'auto_say_min';

SELECT `group`, `key`, `value`, `name` FROM `zsk_setting` WHERE `group` = 'pet' AND `key` IN ('auto_say_sec', 'auto_say_min');
