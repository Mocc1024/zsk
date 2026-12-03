-- ============================================================
--  全民健身模块：预约课程（会员按绑定教练选择起止时间段预约）
--  依赖：upgrade_fitness_v1.sql、upgrade_fitness_menu.sql
--  特性：幂等建表 / 幂等权限点，InnoDB + utf8mb4
--  执行：php scripts/run_sql.php database/upgrade_fitness_booking.sql
-- ============================================================

SET NAMES utf8mb4;

-- ---------------- 预约记录表 ----------------
-- 时间段重叠由服务层事务 + 锁教练行校验（唯一索引无法表达区间不重叠）；
-- 取消时写 delete_time，记录保留可查且该时间段立即释放。
CREATE TABLE IF NOT EXISTS `zsk_fitness_booking` (
  `id`          int(10) unsigned NOT NULL AUTO_INCREMENT COMMENT '主键',
  `coach_id`    int(10) unsigned NOT NULL DEFAULT 0 COMMENT '教练ID',
  `member_id`   int(10) unsigned NOT NULL DEFAULT 0 COMMENT '会员ID',
  `start_time`  datetime NOT NULL COMMENT '预约开始时间（年月日 时分，秒固定为00）',
  `end_time`    datetime NOT NULL COMMENT '预约结束时间（年月日 时分，秒固定为00）',
  `remark`      varchar(255) NOT NULL DEFAULT '' COMMENT '备注',
  `create_time` datetime(6) DEFAULT NULL,
  `update_time` datetime(6) DEFAULT NULL,
  `delete_time` datetime(6) DEFAULT NULL COMMENT '取消时间，NULL=有效预约',
  PRIMARY KEY (`id`),
  KEY `idx_coach_time` (`coach_id`, `start_time`, `end_time`),
  KEY `idx_coach` (`coach_id`),
  KEY `idx_member` (`member_id`),
  KEY `idx_time` (`start_time`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='全民健身-预约课程记录';

-- ---------------- 权限点（挂在全民健身一级栏目 600 下） ----------------
INSERT INTO `zsk_auth_rule` (`id`, `pid`, `type`, `title`, `name`, `path`, `icon`, `sort`, `status`, `create_time`, `update_time`) VALUES
(660, 600, 2, '查看预约', 'fitness.booking.list',   '', '', 8, 1, NOW(), NOW()),
(661, 600, 2, '新增预约', 'fitness.booking.create', '', '', 7, 1, NOW(), NOW()),
(662, 600, 2, '取消预约', 'fitness.booking.cancel', '', '', 6, 1, NOW(), NOW())
ON DUPLICATE KEY UPDATE
  `pid` = VALUES(`pid`), `type` = VALUES(`type`), `title` = VALUES(`title`),
  `name` = VALUES(`name`), `sort` = VALUES(`sort`), `status` = VALUES(`status`),
  `update_time` = NOW();

-- ---------------- 授权提示 ----------------
-- 超级管理员组 rules='*' 自动拥有。其他用户组请在后台
-- 「系统管理 → 用户组管理」勾选权限点 ID 660、661、662（不要勾选菜单 ID）。

-- ============================================================
--  回滚（默认注释，按需手工执行；执行前请备份）
-- DROP TABLE IF EXISTS `zsk_fitness_booking`;
-- DELETE FROM `zsk_auth_rule` WHERE `id` BETWEEN 660 AND 662;
-- ============================================================
