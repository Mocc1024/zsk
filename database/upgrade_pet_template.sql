-- =============================================================
--  桌面宠物模板库：安装包上传 + 前台下载 + 后台菜单改造
--  执行顺序：在 upgrade_pet_v1.sql 之后执行（可重复执行）
--     php scripts/run_sql.php database/upgrade_pet_template.sql
--
--  菜单调整：
--    300 桌面宠物（一级菜单，仅容器，不直接指向页面）
--      ├─ 305 桌宠管理 /pet        ← 原来的「桌面宠物」页面
--      │    └─ 301-304 原有宠物权限点（仅改 pid，权限标识不变）
--      └─ 306 模板库   /pet/template
--           └─ 307-311 模板库权限点
--
--  注意：用户组 rules 存的是规则 ID，这里只改 pid 不改权限标识，
--        原有授权不受影响；但授予「菜单 300」仍会递归放开全部子权限。
-- =============================================================
SET NAMES utf8mb4;

-- 1. 模板文件表（文件本体放在 runtime/pet-template，不走公开静态目录）
CREATE TABLE IF NOT EXISTS `zsk_pet_template` (
  `id`           int(10) unsigned NOT NULL AUTO_INCREMENT COMMENT '主键',
  `name`         varchar(80)  NOT NULL DEFAULT '' COMMENT '模板名称，前台展示',
  `pet_type`     varchar(50)  NOT NULL DEFAULT 'xmas-tree' COMMENT '宠物类型标识，与客户端一致',
  `version`      varchar(30)  NOT NULL DEFAULT '' COMMENT '版本号，需与客户端 package.json 一致',
  `template_key` varchar(120) NOT NULL DEFAULT '' COMMENT '模板标识 pet_type@version，客户端据此校验',
  `description`  varchar(255) NOT NULL DEFAULT '' COMMENT '一句话说明，前台展示',
  `file_name`    varchar(255) NOT NULL DEFAULT '' COMMENT '上传时的原始文件名',
  `path`         varchar(255) NOT NULL DEFAULT '' COMMENT '相对 runtime/pet-template 的存储路径',
  `ext`          varchar(10)  NOT NULL DEFAULT '' COMMENT '扩展名 exe/msi/zip',
  `size`         int(10) unsigned NOT NULL DEFAULT 0 COMMENT '文件字节数',
  `downloads`    int(10) unsigned NOT NULL DEFAULT 0 COMMENT '下载次数',
  `sort`         smallint(5) unsigned NOT NULL DEFAULT 0 COMMENT '排序，越大越靠前',
  `status`       tinyint(1) NOT NULL DEFAULT 1 COMMENT '1启用（前台可见可下载）0停用',
  `admin_id`     int(10) unsigned NOT NULL DEFAULT 0 COMMENT '上传管理员ID',
  `create_time`  datetime DEFAULT NULL,
  `update_time`  datetime DEFAULT NULL,
  `delete_time`  datetime DEFAULT NULL COMMENT '软删除时间',
  PRIMARY KEY (`id`),
  KEY `idx_status_sort` (`status`, `sort`),
  KEY `idx_delete` (`delete_time`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='桌面宠物安装包模板表';

-- 2. 300 变成一级容器；新增两个二级页面菜单 + 模板库权限点（幂等）
UPDATE `zsk_auth_rule`
SET `title` = '桌面宠物', `pid` = 0, `type` = 1, `name` = 'pet',
    `path` = '', `icon` = 'GiftOutlined', `sort` = 55, `status` = 1,
    `update_time` = NOW()
WHERE `id` = 300;

INSERT INTO `zsk_auth_rule`
  (`id`, `pid`, `type`, `title`, `name`, `path`, `icon`, `sort`, `status`, `create_time`, `update_time`) VALUES
(305, 300, 1, '桌宠管理',       'pet.manage',          '/pet',          'GiftOutlined',      10, 1, NOW(), NOW()),
(306, 300, 1, '模板库',         'pet.template',        '/pet/template', 'AppstoreOutlined',   9, 1, NOW(), NOW()),
(307, 306, 2, '查看模板',       'pet.template.list',   '',              '',                  10, 1, NOW(), NOW()),
(308, 306, 2, '上传模板',       'pet.template.upload', '',              '',                   9, 1, NOW(), NOW()),
(309, 306, 2, '编辑模板',       'pet.template.update', '',              '',                   8, 1, NOW(), NOW()),
(310, 306, 2, '启停模板',       'pet.template.status', '',              '',                   7, 1, NOW(), NOW()),
(311, 306, 2, '删除模板',       'pet.template.delete', '',              '',                   6, 1, NOW(), NOW())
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

-- 3. 原有宠物权限点挂到「桌宠管理」下，保证二级菜单对普通管理员可见
UPDATE `zsk_auth_rule` SET `pid` = 305, `update_time` = NOW()
WHERE `id` IN (301, 302, 303, 304);

-- 4. 执行结果校验：template_tables=1，权限行应为 12 条（300-311）
SELECT COUNT(*) AS template_tables
FROM information_schema.TABLES
WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'zsk_pet_template';

SELECT `id`, `pid`, `type`, `title`, `name`, `path`, `status`
FROM `zsk_auth_rule` WHERE `id` BETWEEN 300 AND 311 ORDER BY `id`;

-- =============================================================
-- 回滚（默认注释，确认后手工执行；会丢失全部模板记录）
-- =============================================================
-- DELETE FROM `zsk_auth_rule` WHERE `id` BETWEEN 305 AND 311;
-- UPDATE `zsk_auth_rule` SET `pid` = 300, `path` = '/pet' WHERE `id` = 300;
-- UPDATE `zsk_auth_rule` SET `pid` = 300 WHERE `id` IN (301, 302, 303, 304);
-- DROP TABLE IF EXISTS `zsk_pet_template`;
