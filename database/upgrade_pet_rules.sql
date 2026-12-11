-- =============================================================
--  桌面宠物成长规则：后台可配（互动增益 / 经验 / 冷却 / 自然衰减 / 升级）
--  执行顺序：在 upgrade_pet_template.sql 之后执行（可重复执行）
--     php scripts/run_sql.php database/upgrade_pet_rules.sql
--
--  新增内容：
--    · 菜单 312「成长规则」/pet/config，其下 313/314 两个权限点
--    · zsk_setting（group=pet）补 9 个键：
--        feed_hunger / feed_mood    喂食增加饱食度 / 心情
--        water_hunger / water_mood  喝水增加饱食度 / 心情
--        pat_hunger / pat_mood      抚摸增加饱食度 / 心情
--        decay_hunger 每次结算饱食度下降
--        decay_mood   每次结算心情下降
--        level_max    等级上限（0 = 不限）
--
--  已有键（feed_cd / exp_feed / decay_sec / level_step 等）在 upgrade_pet_v1.sql
--  里就已插入，本脚本不重复写值，避免覆盖运营已经调好的数值。
-- =============================================================
SET NAMES utf8mb4;

-- =========================================================
-- 1. 菜单与权限点（幂等）
--    312 挂在一级菜单 300 下；权限点用 type=2，
--    因为权限校验只认 type=2 的 name（见 Permission::keysByRuleIds）。
-- =========================================================
INSERT INTO `zsk_auth_rule`
  (`id`, `pid`, `type`, `title`, `name`, `path`, `icon`, `sort`, `status`, `create_time`, `update_time`) VALUES
(312, 300, 1, '成长规则',   'pet.config.page', '/pet/config', 'SlidersOutlined', 8, 1, NOW(), NOW()),
(313, 312, 2, '查看规则',   'pet.config',      '',            '',               10, 1, NOW(), NOW()),
(314, 312, 2, '修改规则',   'pet.config.save', '',            '',                9, 1, NOW(), NOW())
ON DUPLICATE KEY UPDATE
  `pid`         = VALUES(`pid`),
  `type`        = VALUES(`type`),
  `title`       = VALUES(`title`),
  `name`        = VALUES(`name`),
  `path`        = VALUES(`path`),
  `icon`        = VALUES(`icon`),
  `sort`        = VALUES(`sort`),
  `status`      = VALUES(`status`),
  `update_time` = NOW();

-- =========================================================
-- 2. 新增配置键（幂等；不覆盖已有 value）
--    只更新 name / remark，方便后台表单展示统一文案。
-- =========================================================
INSERT INTO `zsk_setting` (`group`, `key`, `value`, `name`, `remark`, `update_time`) VALUES
  ('pet', 'feed_hunger',   '20', '喂食增加饱食度', '每次喂食提升的饱食度，超过 100 按 100 算', NOW()),
  ('pet', 'feed_mood',     '0',  '喂食增加心情',   '每次喂食提升的心情，0 表示不加', NOW()),
  ('pet', 'water_hunger',  '0',  '喝水增加饱食度', '每次喝水提升的饱食度，0 表示不加', NOW()),
  ('pet', 'water_mood',    '10', '喝水增加心情',   '每次喝水提升的心情，超过 100 按 100 算', NOW()),
  ('pet', 'pat_hunger',    '0',  '抚摸增加饱食度', '每次抚摸提升的饱食度，0 表示不加', NOW()),
  ('pet', 'pat_mood',      '5',  '抚摸增加心情',   '每次抚摸提升的心情，超过 100 按 100 算', NOW()),
  ('pet', 'decay_hunger',  '1',  '每次饱食度下降', '每结算一次扣掉的饱食度，0 表示不衰减', NOW()),
  ('pet', 'decay_mood',    '1',  '每次心情下降',   '每结算一次扣掉的心情，0 表示不衰减', NOW()),
  ('pet', 'level_max',     '0',  '等级上限',       '超过该等级不再升级，0 表示不限制', NOW())
ON DUPLICATE KEY UPDATE
  `name`        = VALUES(`name`),
  `remark`      = VALUES(`remark`),
  `update_time` = NOW();

-- =========================================================
-- 3. 执行结果校验
--    权限行应为 3 条（312-314）；配置键应为 9 条
-- =========================================================
SELECT `id`, `pid`, `type`, `title`, `name`, `path`, `status`
FROM `zsk_auth_rule` WHERE `id` BETWEEN 312 AND 314 ORDER BY `id`;

SELECT `key`, `value`, `name` FROM `zsk_setting`
WHERE `group` = 'pet' AND `key` IN (
  'feed_hunger','feed_mood','water_hunger','water_mood','pat_hunger','pat_mood',
  'decay_hunger','decay_mood','level_max'
)
ORDER BY `key`;

-- =========================================================
-- 回滚（默认注释，确认后手工执行）
-- 只删菜单与权限点，配置键保留（服务端有默认值，删了也只是回落到默认）
-- =========================================================
-- DELETE FROM `zsk_auth_rule` WHERE `id` BETWEEN 312 AND 314;
-- DELETE FROM `zsk_setting` WHERE `group` = 'pet' AND `key` IN (
--   'feed_hunger','feed_mood','water_hunger','water_mood','pat_hunger','pat_mood',
--   'decay_hunger','decay_mood','level_max'
-- );
