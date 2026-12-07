-- ============================================================
--  异步导出任务表
--  用途：大数据量导出改为分片生成，前端轮询真实进度
--  执行：php scripts/run_sql.php database/upgrade_export_task.sql
-- ============================================================

SET NAMES utf8mb4;

CREATE TABLE IF NOT EXISTS `zsk_export_task` (
  `id`          int(10) unsigned NOT NULL AUTO_INCREMENT COMMENT '任务ID',
  `user_id`     int(10) unsigned NOT NULL DEFAULT 0 COMMENT '发起人管理员ID',
  `type`        varchar(64)  NOT NULL DEFAULT '' COMMENT '导出类型',
  `params`      text         COMMENT '导出筛选参数JSON',
  `filename`    varchar(255) NOT NULL DEFAULT '' COMMENT '下载文件名',
  `file_path`   varchar(500) NOT NULL DEFAULT '' COMMENT '生成文件路径',
  `status`      tinyint(2)   NOT NULL DEFAULT 0 COMMENT '0等待 1生成中 2成功 3失败',
  `total`       int(10) unsigned NOT NULL DEFAULT 0 COMMENT '总记录数',
  `processed`   int(10) unsigned NOT NULL DEFAULT 0 COMMENT '已处理记录数',
  `percent`     tinyint(3) unsigned NOT NULL DEFAULT 0 COMMENT '进度百分比',
  `error`       varchar(500) NOT NULL DEFAULT '' COMMENT '失败原因',
  `create_time` datetime DEFAULT NULL COMMENT '创建时间',
  `update_time` datetime DEFAULT NULL COMMENT '更新时间',
  `finish_time` datetime DEFAULT NULL COMMENT '完成时间',
  PRIMARY KEY (`id`),
  KEY `idx_user` (`user_id`),
  KEY `idx_status` (`status`),
  KEY `idx_create` (`create_time`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='异步导出任务';

-- ============================================================
--  回滚（默认注释，按需手工执行；执行前请备份）
-- DROP TABLE IF EXISTS `zsk_export_task`;
-- ============================================================
