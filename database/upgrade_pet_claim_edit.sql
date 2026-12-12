-- =============================================================
--  领取链接：新增「编辑第三方订单号」权限点
--
--  背景：闲管家自动发卡时会把闲鱼订单号写进领取记录，
--        偶尔需要人工纠正/补填，后台列表里可以直接编辑。
--
--  幂等：按 name 判重，可重复执行。
--  执行：php scripts/run_sql.php database/upgrade_pet_claim_edit.sql
-- =============================================================
SET NAMES utf8mb4;

-- 父级按 name 动态取，避免不同环境 id 不同
SET @claim_pid := (SELECT `id` FROM `zsk_auth_rule` WHERE `name` = 'pet.claim.page' AND `delete_time` IS NULL ORDER BY `id` LIMIT 1);

INSERT INTO `zsk_auth_rule` (`pid`, `type`, `title`, `name`, `path`, `icon`, `sort`, `status`, `create_time`, `update_time`)
SELECT @claim_pid, 2, '编辑第三方订单号', 'pet.claim.edit', '', '', 6, 1, NOW(), NOW()
FROM DUAL
WHERE @claim_pid > 0
  AND NOT EXISTS (SELECT 1 FROM `zsk_auth_rule` WHERE `name` = 'pet.claim.edit');

-- 自查
SELECT `id`, `pid`, `type`, `title`, `name` FROM `zsk_auth_rule` WHERE `name` = 'pet.claim.edit';
