-- ============================================================
-- 清空测试数据（用户 + 用户关联 + 宠物业务 + 健身业务）
-- 共 25 张表；后台账号、权限、网站内容、配置、字典、模板、附件、日志全部保留
--
-- ⚠ 执行前务必先备份整个库，例如：
--     mysqldump -uroot -p --single-transaction zsk > zsk_backup_$(date +%F).sql
--   TRUNCATE 不可回滚，也不写 binlog 的逐行记录（只记录语句）。
--
-- 表前缀按 zsk_ 编写；如果你的线上前缀不是 zsk_，先把下面的 zsk_ 全部替换。
-- 若某张表在线上不存在（例如没装健身模块），那一条会报 #1146，
-- 跳过它继续执行其余语句即可，不影响其它表。
-- 健身相关的 10 张表放在最后，即使报错也不会挡住前面的用户表。
-- ============================================================

SET FOREIGN_KEY_CHECKS = 0;

-- 用户主表
TRUNCATE TABLE `zsk_user`;

-- 用户关联数据
TRUNCATE TABLE `zsk_user_exp_log`;
TRUNCATE TABLE `zsk_user_points_log`;
TRUNCATE TABLE `zsk_user_signin`;
TRUNCATE TABLE `zsk_user_favorite`;
TRUNCATE TABLE `zsk_user_message`;
TRUNCATE TABLE `zsk_user_oauth`;
TRUNCATE TABLE `zsk_user_report`;
TRUNCATE TABLE `zsk_comment`;
TRUNCATE TABLE `zsk_comment_like`;
TRUNCATE TABLE `zsk_export_task`;

-- 宠物业务数据（用户归属的宠物、授权、设备、成长日志）
TRUNCATE TABLE `zsk_pet`;
TRUNCATE TABLE `zsk_pet_log`;
TRUNCATE TABLE `zsk_pet_device`;
TRUNCATE TABLE `zsk_pet_license`;

-- 全民健身业务数据
TRUNCATE TABLE `zsk_fitness_member`;
TRUNCATE TABLE `zsk_fitness_coach`;
TRUNCATE TABLE `zsk_fitness_member_card`;
TRUNCATE TABLE `zsk_fitness_member_coach`;
TRUNCATE TABLE `zsk_fitness_booking`;
TRUNCATE TABLE `zsk_fitness_lesson_consume`;
TRUNCATE TABLE `zsk_fitness_performance`;
TRUNCATE TABLE `zsk_fitness_store`;
TRUNCATE TABLE `zsk_fitness_course_type`;
TRUNCATE TABLE `zsk_fitness_enterprise`;

SET FOREIGN_KEY_CHECKS = 1;

-- 执行后自查：下面这些应该全部是 0
-- SELECT 'zsk_user' t, COUNT(*) n FROM zsk_user
-- UNION ALL SELECT 'zsk_comment', COUNT(*) FROM zsk_comment
-- UNION ALL SELECT 'zsk_pet', COUNT(*) FROM zsk_pet
-- UNION ALL SELECT 'zsk_fitness_member', COUNT(*) FROM zsk_fitness_member
-- UNION ALL SELECT 'zsk_fitness_booking', COUNT(*) FROM zsk_fitness_booking;
