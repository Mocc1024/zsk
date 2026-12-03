-- ============================================================
-- 全民健身：教练-学员绑定改为多对多（一个学员可绑定多个教练）
-- 执行方式：php scripts/run_sql.php database/upgrade_fitness_member_coach.sql
-- 说明：幂等脚本，可重复执行；会迁移旧版 fitness_member.coach_id 数据。
-- ============================================================

CREATE TABLE IF NOT EXISTS `zsk_fitness_member_coach` (
  `id`          int(10) unsigned NOT NULL AUTO_INCREMENT COMMENT '主键',
  `member_id`   int(10) unsigned NOT NULL DEFAULT 0 COMMENT '会员（学员）ID',
  `coach_id`    int(10) unsigned NOT NULL DEFAULT 0 COMMENT '教练ID',
  `create_time` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_member_coach` (`member_id`, `coach_id`),
  KEY `idx_coach` (`coach_id`),
  KEY `idx_member` (`member_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='全民健身-教练学员关联（一个学员可绑定多个教练）';

-- 迁移旧数据：把已绑定教练的学员写入关联表（已存在则忽略）
INSERT IGNORE INTO `zsk_fitness_member_coach` (`member_id`, `coach_id`, `create_time`)
SELECT `id`, `coach_id`, NOW()
FROM `zsk_fitness_member`
WHERE `coach_id` > 0 AND `delete_time` IS NULL;

-- ============================================================
-- 回滚（默认注释，按需手工执行；执行前请备份）
-- DROP TABLE IF EXISTS `zsk_fitness_member_coach`;
-- ============================================================
