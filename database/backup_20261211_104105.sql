-- zsk 全库备份 2026-12-11 10:41:05
SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS = 0;

DROP TABLE IF EXISTS `zsk_admin`;
CREATE TABLE `zsk_admin` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT COMMENT '主键',
  `username` varchar(50) NOT NULL DEFAULT '' COMMENT '登录账号',
  `password` varchar(255) NOT NULL DEFAULT '' COMMENT '密码(bcrypt)',
  `nickname` varchar(50) NOT NULL DEFAULT '' COMMENT '昵称',
  `avatar` varchar(255) NOT NULL DEFAULT '' COMMENT '头像',
  `group_id` int(10) unsigned NOT NULL DEFAULT '0' COMMENT '所属用户组ID',
  `email` varchar(100) NOT NULL DEFAULT '' COMMENT '邮箱',
  `status` tinyint(1) NOT NULL DEFAULT '1' COMMENT '状态 1启用 0禁用',
  `last_login_ip` varchar(45) NOT NULL DEFAULT '' COMMENT '最后登录IP',
  `last_login_time` datetime DEFAULT NULL COMMENT '最后登录时间',
  `totp_secret` varchar(64) NOT NULL DEFAULT '' COMMENT 'TOTP 密钥（Base32）',
  `totp_enabled` tinyint(1) NOT NULL DEFAULT '0' COMMENT '是否启用两步验证',
  `totp_recovery` text COMMENT '恢复码（bcrypt 散列 JSON），一次性使用',
  `create_time` datetime DEFAULT NULL COMMENT '创建时间',
  `update_time` datetime DEFAULT NULL COMMENT '更新时间',
  `delete_time` datetime DEFAULT NULL COMMENT '软删除时间',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_username` (`username`),
  KEY `idx_status` (`status`)
) ENGINE=InnoDB AUTO_INCREMENT=15 DEFAULT CHARSET=utf8mb4 COMMENT='管理员表';

INSERT INTO `zsk_admin` (`id`, `username`, `password`, `nickname`, `avatar`, `group_id`, `email`, `status`, `last_login_ip`, `last_login_time`, `totp_secret`, `totp_enabled`, `totp_recovery`, `create_time`, `update_time`, `delete_time`) VALUES ('1', 'admin', '$2y$10$vJWdKz/j/5//zDiDSTB3oe94lX9BbKZKR2oQ/XbMtec.Qtx0toRVe', 'BOSS', '', '1', 'admin@zsk.com', '1', '127.0.0.1', '2026-12-10 20:22:56', 'XDN63VLPZZ6TH5QZRPPTKG4UYDWM63ZR', '0', '', '2026-10-28 09:00:51', '2026-12-10 20:22:57', NULL);
INSERT INTO `zsk_admin` (`id`, `username`, `password`, `nickname`, `avatar`, `group_id`, `email`, `status`, `last_login_ip`, `last_login_time`, `totp_secret`, `totp_enabled`, `totp_recovery`, `create_time`, `update_time`, `delete_time`) VALUES ('2', 'editor', '$2y$10$zS8.admN0mh5zOVr9s3xVOkyQjFTT39OqxJyd5I1azlW/.4VJAS5.', '内容运营', '', '2', 'editor@zsk.com', '1', '127.0.0.1', '2026-11-02 11:22:32', '', '0', '', '2026-10-28 09:00:51', '2026-11-02 11:22:32', NULL);
INSERT INTO `zsk_admin` (`id`, `username`, `password`, `nickname`, `avatar`, `group_id`, `email`, `status`, `last_login_ip`, `last_login_time`, `totp_secret`, `totp_enabled`, `totp_recovery`, `create_time`, `update_time`, `delete_time`) VALUES ('8', 'rbac1030102250', '$2y$10$Glh7twLhaMkTg1N/9zGFku94mNMFv1pxB5wQP3MpS.oBBjNbhT0eC', 'RBAC测试账号', '', '14', '', '1', '127.0.0.1', '2026-10-30 10:22:51', '', '0', NULL, '2026-10-30 10:22:50', '2026-10-30 10:22:52', '2026-10-30 10:22:51');
INSERT INTO `zsk_admin` (`id`, `username`, `password`, `nickname`, `avatar`, `group_id`, `email`, `status`, `last_login_ip`, `last_login_time`, `totp_secret`, `totp_enabled`, `totp_recovery`, `create_time`, `update_time`, `delete_time`) VALUES ('9', 'readonly_probe', '$2y$10$emOej/3q/5bgzl4AsjJXAuG2oiR0kWutufwXMVLpz3GWVZJeB/EVC', '只读探针', '', '3', '', '1', '127.0.0.1', '2026-10-30 12:29:12', '', '0', NULL, '2026-10-30 12:29:12', '2026-10-30 12:29:13', '2026-10-30 12:29:13');

DROP TABLE IF EXISTS `zsk_attachment`;
CREATE TABLE `zsk_attachment` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT COMMENT '主键',
  `type` varchar(20) NOT NULL DEFAULT 'image' COMMENT '类型：image 图片 / video 视频 / file 附件',
  `folder` varchar(30) NOT NULL DEFAULT '' COMMENT '分组标识，如 default / cover / editor',
  `name` varchar(255) NOT NULL DEFAULT '' COMMENT '原始文件名',
  `path` varchar(255) NOT NULL DEFAULT '' COMMENT '相对存储路径',
  `url` varchar(255) NOT NULL DEFAULT '' COMMENT '访问 URL',
  `mime` varchar(100) NOT NULL DEFAULT '' COMMENT 'MIME 类型',
  `ext` varchar(10) NOT NULL DEFAULT '' COMMENT '扩展名',
  `size` int(10) unsigned NOT NULL DEFAULT '0' COMMENT '文件大小（字节）',
  `width` smallint(5) unsigned NOT NULL DEFAULT '0' COMMENT '图片宽度',
  `height` smallint(5) unsigned NOT NULL DEFAULT '0' COMMENT '图片高度',
  `alt` varchar(255) NOT NULL DEFAULT '' COMMENT '替代文本',
  `ref_count` int(10) unsigned NOT NULL DEFAULT '0' COMMENT '被引用次数，>0 时禁止删除',
  `admin_id` int(10) unsigned NOT NULL DEFAULT '0' COMMENT '上传者管理员ID',
  `create_time` datetime DEFAULT NULL,
  `update_time` datetime DEFAULT NULL,
  `delete_time` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_type` (`type`),
  KEY `idx_folder` (`folder`),
  KEY `idx_create` (`create_time`),
  KEY `idx_delete` (`delete_time`)
) ENGINE=InnoDB AUTO_INCREMENT=30 DEFAULT CHARSET=utf8mb4 COMMENT='附件素材表';

INSERT INTO `zsk_attachment` (`id`, `type`, `folder`, `name`, `path`, `url`, `mime`, `ext`, `size`, `width`, `height`, `alt`, `ref_count`, `admin_id`, `create_time`, `update_time`, `delete_time`) VALUES ('1', 'image', 'smoke', 'smoke.png', 'image/20261029/224123_f3c888da25d3.png', '/storage/image/20261029/224123_f3c888da25d3.png', 'image/png', 'png', '70', '1', '1', '', '0', '1', '2026-10-29 22:41:23', '2026-10-29 22:41:23', '2026-10-29 22:41:23');
INSERT INTO `zsk_attachment` (`id`, `type`, `folder`, `name`, `path`, `url`, `mime`, `ext`, `size`, `width`, `height`, `alt`, `ref_count`, `admin_id`, `create_time`, `update_time`, `delete_time`) VALUES ('2', 'image', 'default', 'ref.png', 'image/20261029/224811_e13c2081d8c5.png', '/storage/image/20261029/224811_e13c2081d8c5.png', 'image/png', 'png', '70', '1', '1', '', '0', '1', '2026-10-29 22:48:11', '2026-10-29 22:48:11', '2026-10-29 22:48:11');
INSERT INTO `zsk_attachment` (`id`, `type`, `folder`, `name`, `path`, `url`, `mime`, `ext`, `size`, `width`, `height`, `alt`, `ref_count`, `admin_id`, `create_time`, `update_time`, `delete_time`) VALUES ('3', 'image', 'default', 'ref.png', 'image/20261029/225108_3b538147c17f.png', '/storage/image/20261029/225108_3b538147c17f.png', 'image/png', 'png', '70', '1', '1', '', '0', '1', '2026-10-29 22:51:08', '2026-10-29 22:51:08', '2026-10-29 22:51:08');
INSERT INTO `zsk_attachment` (`id`, `type`, `folder`, `name`, `path`, `url`, `mime`, `ext`, `size`, `width`, `height`, `alt`, `ref_count`, `admin_id`, `create_time`, `update_time`, `delete_time`) VALUES ('4', 'image', 'default', 'perm.png', 'image/20261029/225425_553a805293cd.png', '/storage/image/20261029/225425_553a805293cd.png', 'image/png', 'png', '70', '1', '1', '', '0', '1', '2026-10-29 22:54:25', '2026-10-29 22:54:25', '2026-10-29 22:54:25');
INSERT INTO `zsk_attachment` (`id`, `type`, `folder`, `name`, `path`, `url`, `mime`, `ext`, `size`, `width`, `height`, `alt`, `ref_count`, `admin_id`, `create_time`, `update_time`, `delete_time`) VALUES ('5', 'image', 'default', 'perm.png', 'image/20261029/225425_33475209ce71.png', '/storage/image/20261029/225425_33475209ce71.png', 'image/png', 'png', '70', '1', '1', '', '0', '2', '2026-10-29 22:54:25', '2026-10-29 22:54:25', '2026-10-29 22:54:25');
INSERT INTO `zsk_attachment` (`id`, `type`, `folder`, `name`, `path`, `url`, `mime`, `ext`, `size`, `width`, `height`, `alt`, `ref_count`, `admin_id`, `create_time`, `update_time`, `delete_time`) VALUES ('6', 'image', 'default', '16比9.png', 'image/20261030/103444_5ac961b8bec7.png', '/storage/image/20261030/103444_5ac961b8bec7.png', 'image/png', 'png', '2162981', '1673', '940', '', '0', '1', '2026-10-30 10:34:44', '2026-10-30 10:35:10', '2026-10-30 10:35:10');
INSERT INTO `zsk_attachment` (`id`, `type`, `folder`, `name`, `path`, `url`, `mime`, `ext`, `size`, `width`, `height`, `alt`, `ref_count`, `admin_id`, `create_time`, `update_time`, `delete_time`) VALUES ('7', 'image', 'default', '16比9.png', 'image/20261030/103514_6b99693fdd00.png', '/storage/image/20261030/103514_6b99693fdd00.png', 'image/png', 'png', '2162981', '1673', '940', '', '0', '1', '2026-10-30 10:35:14', '2026-10-30 10:36:09', '2026-10-30 10:36:09');
INSERT INTO `zsk_attachment` (`id`, `type`, `folder`, `name`, `path`, `url`, `mime`, `ext`, `size`, `width`, `height`, `alt`, `ref_count`, `admin_id`, `create_time`, `update_time`, `delete_time`) VALUES ('8', 'image', 'default', '16比9.png', 'image/20261030/103549_867e4440d778.png', '/storage/image/20261030/103549_867e4440d778.png', 'image/png', 'png', '2162981', '1673', '940', '', '0', '1', '2026-10-30 10:35:49', '2026-10-30 10:36:08', '2026-10-30 10:36:08');
INSERT INTO `zsk_attachment` (`id`, `type`, `folder`, `name`, `path`, `url`, `mime`, `ext`, `size`, `width`, `height`, `alt`, `ref_count`, `admin_id`, `create_time`, `update_time`, `delete_time`) VALUES ('9', 'image', 'default', '16比9.png', 'image/20261030/113236_fe458fe25988.png', '/storage/image/20261030/113236_fe458fe25988.png', 'image/png', 'png', '2162981', '1673', '940', '', '0', '1', '2026-10-30 11:32:36', '2026-10-30 11:38:15', '2026-10-30 11:38:15');
INSERT INTO `zsk_attachment` (`id`, `type`, `folder`, `name`, `path`, `url`, `mime`, `ext`, `size`, `width`, `height`, `alt`, `ref_count`, `admin_id`, `create_time`, `update_time`, `delete_time`) VALUES ('10', 'image', 'default', '16比9.png', 'image/20261030/113332_cce3d4270488.png', '/storage/image/20261030/113332_cce3d4270488.png', 'image/png', 'png', '2162981', '1673', '940', '', '0', '1', '2026-10-30 11:33:32', '2026-10-30 11:37:34', '2026-10-30 11:37:34');
INSERT INTO `zsk_attachment` (`id`, `type`, `folder`, `name`, `path`, `url`, `mime`, `ext`, `size`, `width`, `height`, `alt`, `ref_count`, `admin_id`, `create_time`, `update_time`, `delete_time`) VALUES ('11', 'image', 'cover', '16比9.png', 'image/20261030/113725_96ec9c3ce391.png', '/storage/image/20261030/113725_96ec9c3ce391.png', 'image/png', 'png', '2162981', '1673', '940', '', '0', '1', '2026-10-30 11:37:25', '2026-10-30 11:37:33', '2026-10-30 11:37:33');
INSERT INTO `zsk_attachment` (`id`, `type`, `folder`, `name`, `path`, `url`, `mime`, `ext`, `size`, `width`, `height`, `alt`, `ref_count`, `admin_id`, `create_time`, `update_time`, `delete_time`) VALUES ('12', 'image', 'default', '16比9.png', 'image/20261030/113807_c305fe7a773b.png', '/storage/image/20261030/113807_c305fe7a773b.png', 'image/png', 'png', '2162981', '1673', '940', '', '0', '1', '2026-10-30 11:38:07', '2026-10-30 12:18:58', '2026-10-30 12:18:58');
INSERT INTO `zsk_attachment` (`id`, `type`, `folder`, `name`, `path`, `url`, `mime`, `ext`, `size`, `width`, `height`, `alt`, `ref_count`, `admin_id`, `create_time`, `update_time`, `delete_time`) VALUES ('13', 'image', 'editor', 'test.png', 'image/20261030/121648_cb18b4b784f3.png', '/storage/image/20261030/121648_cb18b4b784f3.png', 'image/png', 'png', '69', '1', '1', '', '0', '1', '2026-10-30 12:16:48', '2026-10-30 17:34:53', '2026-10-30 17:34:53');
INSERT INTO `zsk_attachment` (`id`, `type`, `folder`, `name`, `path`, `url`, `mime`, `ext`, `size`, `width`, `height`, `alt`, `ref_count`, `admin_id`, `create_time`, `update_time`, `delete_time`) VALUES ('14', 'image', 'editor', '9比16.png', 'image/20261030/121751_13aa3168e934.png', '/storage/image/20261030/121751_13aa3168e934.png', 'image/png', 'png', '2318443', '940', '1672', '', '0', '1', '2026-10-30 12:17:51', '2026-10-30 19:08:44', '2026-10-30 19:08:44');
INSERT INTO `zsk_attachment` (`id`, `type`, `folder`, `name`, `path`, `url`, `mime`, `ext`, `size`, `width`, `height`, `alt`, `ref_count`, `admin_id`, `create_time`, `update_time`, `delete_time`) VALUES ('15', 'image', 'editor', '16比9.png', 'image/20261030/121751_5ebad870521d.png', '/storage/image/20261030/121751_5ebad870521d.png', 'image/png', 'png', '2162981', '1673', '940', '', '0', '1', '2026-10-30 12:17:51', '2026-10-30 19:08:44', '2026-10-30 19:08:44');
INSERT INTO `zsk_attachment` (`id`, `type`, `folder`, `name`, `path`, `url`, `mime`, `ext`, `size`, `width`, `height`, `alt`, `ref_count`, `admin_id`, `create_time`, `update_time`, `delete_time`) VALUES ('16', 'image', 'editor', 'test.png', 'image/20261030/122556_1f664a24a463.png', '/storage/image/20261030/122556_1f664a24a463.png', 'image/png', 'png', '69', '1', '1', '', '0', '2', '2026-10-30 12:25:56', '2026-10-30 12:25:56', '2026-10-30 12:25:56');
INSERT INTO `zsk_attachment` (`id`, `type`, `folder`, `name`, `path`, `url`, `mime`, `ext`, `size`, `width`, `height`, `alt`, `ref_count`, `admin_id`, `create_time`, `update_time`, `delete_time`) VALUES ('17', 'image', 'default', 't2.png', 'image/20261030/122758_51c9bf3b7e5b.png', '/storage/image/20261030/122758_51c9bf3b7e5b.png', 'image/png', 'png', '69', '1', '1', '', '0', '2', '2026-10-30 12:27:58', '2026-10-30 12:27:58', '2026-10-30 12:27:58');
INSERT INTO `zsk_attachment` (`id`, `type`, `folder`, `name`, `path`, `url`, `mime`, `ext`, `size`, `width`, `height`, `alt`, `ref_count`, `admin_id`, `create_time`, `update_time`, `delete_time`) VALUES ('18', 'image', 'cover', '16比9.png', 'image/20261030/123745_ea7ddb82aa6d.png', '/storage/image/20261030/123745_ea7ddb82aa6d.png', 'image/png', 'png', '2162981', '1673', '940', '', '0', '1', '2026-10-30 12:37:45', '2026-10-30 19:08:32', '2026-10-30 19:08:32');
INSERT INTO `zsk_attachment` (`id`, `type`, `folder`, `name`, `path`, `url`, `mime`, `ext`, `size`, `width`, `height`, `alt`, `ref_count`, `admin_id`, `create_time`, `update_time`, `delete_time`) VALUES ('19', 'image', 'editor', '9比16.png', 'image/20261030/123853_f07cecc356bf.png', '/storage/image/20261030/123853_f07cecc356bf.png', 'image/png', 'png', '2318443', '940', '1672', '', '0', '1', '2026-10-30 12:38:53', '2026-10-30 19:08:44', '2026-10-30 19:08:44');
INSERT INTO `zsk_attachment` (`id`, `type`, `folder`, `name`, `path`, `url`, `mime`, `ext`, `size`, `width`, `height`, `alt`, `ref_count`, `admin_id`, `create_time`, `update_time`, `delete_time`) VALUES ('20', 'image', 'editor', '16比9.png', 'image/20261030/124535_daa51bf646bd.png', '/storage/image/20261030/124535_daa51bf646bd.png', 'image/png', 'png', '2162981', '1673', '940', '', '0', '1', '2026-10-30 12:45:35', '2026-10-30 19:08:39', '2026-10-30 19:08:39');
INSERT INTO `zsk_attachment` (`id`, `type`, `folder`, `name`, `path`, `url`, `mime`, `ext`, `size`, `width`, `height`, `alt`, `ref_count`, `admin_id`, `create_time`, `update_time`, `delete_time`) VALUES ('21', 'image', 'editor', '9比16.png', 'image/20261030/124642_6a8d491f763e.png', '/storage/image/20261030/124642_6a8d491f763e.png', 'image/png', 'png', '2318443', '940', '1672', '', '0', '1', '2026-10-30 12:46:42', '2026-10-30 19:08:38', '2026-10-30 19:08:38');
INSERT INTO `zsk_attachment` (`id`, `type`, `folder`, `name`, `path`, `url`, `mime`, `ext`, `size`, `width`, `height`, `alt`, `ref_count`, `admin_id`, `create_time`, `update_time`, `delete_time`) VALUES ('22', 'image', 'editor', 'ai-datacenter.png', 'image/20261030/175118_5a5b214bba4a.png', '/storage/image/20261030/175118_5a5b214bba4a.png', 'image/png', 'png', '1118572', '1024', '576', '', '1', '1', '2026-10-30 17:51:18', '2026-10-30 17:51:18', NULL);
INSERT INTO `zsk_attachment` (`id`, `type`, `folder`, `name`, `path`, `url`, `mime`, `ext`, `size`, `width`, `height`, `alt`, `ref_count`, `admin_id`, `create_time`, `update_time`, `delete_time`) VALUES ('23', 'image', 'editor', 'internet-city.png', 'image/20261030/175119_c7d5662e4bdd.png', '/storage/image/20261030/175119_c7d5662e4bdd.png', 'image/png', 'png', '969222', '1024', '576', '', '2', '1', '2026-10-30 17:51:19', '2026-10-30 17:51:19', NULL);
INSERT INTO `zsk_attachment` (`id`, `type`, `folder`, `name`, `path`, `url`, `mime`, `ext`, `size`, `width`, `height`, `alt`, `ref_count`, `admin_id`, `create_time`, `update_time`, `delete_time`) VALUES ('24', 'image', 'editor', 'smart-hospital.png', 'image/20261030/175119_b85cc7418ff0.png', '/storage/image/20261030/175119_b85cc7418ff0.png', 'image/png', 'png', '903065', '1024', '576', '', '3', '1', '2026-10-30 17:51:19', '2026-10-30 17:51:19', NULL);
INSERT INTO `zsk_attachment` (`id`, `type`, `folder`, `name`, `path`, `url`, `mime`, `ext`, `size`, `width`, `height`, `alt`, `ref_count`, `admin_id`, `create_time`, `update_time`, `delete_time`) VALUES ('25', 'image', 'editor', 'elder-care.png', 'image/20261030/175119_24c66d28b985.png', '/storage/image/20261030/175119_24c66d28b985.png', 'image/png', 'png', '923851', '1024', '576', '', '2', '1', '2026-10-30 17:51:19', '2026-10-30 17:51:19', NULL);
INSERT INTO `zsk_attachment` (`id`, `type`, `folder`, `name`, `path`, `url`, `mime`, `ext`, `size`, `width`, `height`, `alt`, `ref_count`, `admin_id`, `create_time`, `update_time`, `delete_time`) VALUES ('26', 'image', 'editor', 'digital-economy.png', 'image/20261030/175119_8f56d1e578f0.png', '/storage/image/20261030/175119_8f56d1e578f0.png', 'image/png', 'png', '869921', '1024', '576', '', '1', '1', '2026-10-30 17:51:19', '2026-10-30 17:51:19', NULL);
INSERT INTO `zsk_attachment` (`id`, `type`, `folder`, `name`, `path`, `url`, `mime`, `ext`, `size`, `width`, `height`, `alt`, `ref_count`, `admin_id`, `create_time`, `update_time`, `delete_time`) VALUES ('27', 'image', 'editor', 'ai-robot.png', 'image/20261030/175119_920dda487bd0.png', '/storage/image/20261030/175119_920dda487bd0.png', 'image/png', 'png', '830521', '1024', '576', '', '1', '1', '2026-10-30 17:51:19', '2026-10-30 17:51:19', NULL);
INSERT INTO `zsk_attachment` (`id`, `type`, `folder`, `name`, `path`, `url`, `mime`, `ext`, `size`, `width`, `height`, `alt`, `ref_count`, `admin_id`, `create_time`, `update_time`, `delete_time`) VALUES ('28', 'video', 'editor', 'ai-compute-tour.mp4', 'video/20261030/175119_740fe0dca005.mp4', '/storage/video/20261030/175119_740fe0dca005.mp4', 'video/mp4', 'mp4', '866678', '0', '0', '', '1', '1', '2026-10-30 17:51:19', '2026-10-30 17:51:19', NULL);
INSERT INTO `zsk_attachment` (`id`, `type`, `folder`, `name`, `path`, `url`, `mime`, `ext`, `size`, `width`, `height`, `alt`, `ref_count`, `admin_id`, `create_time`, `update_time`, `delete_time`) VALUES ('29', 'video', 'editor', 'smart-hospital-tour.mp4', 'video/20261030/175119_4b4a0e8890a1.mp4', '/storage/video/20261030/175119_4b4a0e8890a1.mp4', 'video/mp4', 'mp4', '631683', '0', '0', '', '1', '1', '2026-10-30 17:51:19', '2026-10-30 17:51:19', NULL);

DROP TABLE IF EXISTS `zsk_attachment_folder`;
CREATE TABLE `zsk_attachment_folder` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT COMMENT '主键',
  `name` varchar(30) NOT NULL DEFAULT '' COMMENT '分组名称，唯一',
  `sort` int(11) NOT NULL DEFAULT '0' COMMENT '排序，越大越靠前',
  `create_time` datetime DEFAULT NULL,
  `update_time` datetime DEFAULT NULL,
  `delete_time` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_name` (`name`)
) ENGINE=InnoDB AUTO_INCREMENT=9 DEFAULT CHARSET=utf8mb4 COMMENT='素材分组表';

INSERT INTO `zsk_attachment_folder` (`id`, `name`, `sort`, `create_time`, `update_time`, `delete_time`) VALUES ('1', 'default', '100', '2026-10-30 12:09:36', '2026-10-30 12:09:36', NULL);
INSERT INTO `zsk_attachment_folder` (`id`, `name`, `sort`, `create_time`, `update_time`, `delete_time`) VALUES ('2', 'cover', '90', '2026-10-30 12:09:36', '2026-10-30 12:09:36', NULL);
INSERT INTO `zsk_attachment_folder` (`id`, `name`, `sort`, `create_time`, `update_time`, `delete_time`) VALUES ('3', 'editor', '80', '2026-10-30 12:09:36', '2026-10-30 12:09:36', NULL);
INSERT INTO `zsk_attachment_folder` (`id`, `name`, `sort`, `create_time`, `update_time`, `delete_time`) VALUES ('7', '回归测试分组v2', '0', '2026-10-30 12:20:24', '2026-10-30 12:20:24', '2026-10-30 12:20:24');
INSERT INTO `zsk_attachment_folder` (`id`, `name`, `sort`, `create_time`, `update_time`, `delete_time`) VALUES ('8', 'editor分组v2', '0', '2026-10-30 12:24:11', '2026-10-30 12:24:11', '2026-10-30 12:24:11');

DROP TABLE IF EXISTS `zsk_attachment_ref`;
CREATE TABLE `zsk_attachment_ref` (
  `content_id` int(10) unsigned NOT NULL DEFAULT '0' COMMENT '内容ID',
  `attachment_id` int(10) unsigned NOT NULL DEFAULT '0' COMMENT '附件ID',
  PRIMARY KEY (`content_id`,`attachment_id`),
  KEY `idx_attachment` (`attachment_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='内容附件引用关系表';

INSERT INTO `zsk_attachment_ref` (`content_id`, `attachment_id`) VALUES ('1', '22');
INSERT INTO `zsk_attachment_ref` (`content_id`, `attachment_id`) VALUES ('3', '23');
INSERT INTO `zsk_attachment_ref` (`content_id`, `attachment_id`) VALUES ('4', '23');
INSERT INTO `zsk_attachment_ref` (`content_id`, `attachment_id`) VALUES ('2', '24');
INSERT INTO `zsk_attachment_ref` (`content_id`, `attachment_id`) VALUES ('5', '24');
INSERT INTO `zsk_attachment_ref` (`content_id`, `attachment_id`) VALUES ('6', '24');
INSERT INTO `zsk_attachment_ref` (`content_id`, `attachment_id`) VALUES ('7', '25');
INSERT INTO `zsk_attachment_ref` (`content_id`, `attachment_id`) VALUES ('8', '25');
INSERT INTO `zsk_attachment_ref` (`content_id`, `attachment_id`) VALUES ('9', '26');
INSERT INTO `zsk_attachment_ref` (`content_id`, `attachment_id`) VALUES ('10', '27');
INSERT INTO `zsk_attachment_ref` (`content_id`, `attachment_id`) VALUES ('1', '28');
INSERT INTO `zsk_attachment_ref` (`content_id`, `attachment_id`) VALUES ('5', '29');

DROP TABLE IF EXISTS `zsk_auth_group`;
CREATE TABLE `zsk_auth_group` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT COMMENT '用户组ID',
  `title` varchar(60) NOT NULL DEFAULT '' COMMENT '用户组名称',
  `description` varchar(255) NOT NULL DEFAULT '' COMMENT '用户组描述',
  `rules` text COMMENT '权限规则ID集合，逗号分隔；* 表示全部权限',
  `sort` smallint(5) unsigned NOT NULL DEFAULT '0' COMMENT '排序',
  `status` tinyint(1) NOT NULL DEFAULT '1' COMMENT '状态：1启用 0禁用',
  `create_time` datetime DEFAULT NULL,
  `update_time` datetime DEFAULT NULL,
  `delete_time` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_status` (`status`)
) ENGINE=InnoDB AUTO_INCREMENT=16 DEFAULT CHARSET=utf8mb4 COMMENT='用户组（角色）表';

INSERT INTO `zsk_auth_group` (`id`, `title`, `description`, `rules`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('1', '超级管理员', '系统内置，拥有全部权限', '*', '100', '1', '2026-10-28 22:20:15', '2026-10-29 08:44:36', NULL);
INSERT INTO `zsk_auth_group` (`id`, `title`, `description`, `rules`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('2', '内容运营', '可管理内容与分类，查看数据看板', '10,11,20,21,22,23,24,25,26,27,28,29,30,31,32,33,34,35,37,38,45,281,282,291,292,293,294,451,452,453,454,455,121,122,123,125,126,124,127,128,101,102,103,104,106,107,108,141,111,91,92', '90', '1', '2026-10-28 22:20:15', '2026-11-02 11:02:51', NULL);
INSERT INTO `zsk_auth_group` (`id`, `title`, `description`, `rules`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('3', '只读访客', '仅可查看看板、内容与分类列表', '10,11,21,31,41,101,102,108,121,125,291,451,91,92', '80', '1', '2026-10-28 22:20:15', '2026-11-02 11:02:51', NULL);
INSERT INTO `zsk_auth_group` (`id`, `title`, `description`, `rules`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('13', '测试运营组（改）', '改过的描述', '21,31,91,92', '10', '1', '2026-10-30 10:22:49', '2026-11-02 11:02:51', '2026-10-30 10:22:50');
INSERT INTO `zsk_auth_group` (`id`, `title`, `description`, `rules`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('14', '自动化测试组1030102250', '仅授予内容查看权限，用于验证用户组授权生效', '21,91,92', '0', '1', '2026-10-30 10:22:50', '2026-11-02 11:02:51', '2026-10-30 10:22:51');
INSERT INTO `zsk_auth_group` (`id`, `title`, `description`, `rules`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('15', '禁用组1030102250', '', '21,91,92', '0', '0', '2026-10-30 10:22:51', '2026-11-02 11:02:51', '2026-10-30 10:22:51');

DROP TABLE IF EXISTS `zsk_auth_group_access`;
CREATE TABLE `zsk_auth_group_access` (
  `uid` int(10) unsigned NOT NULL DEFAULT '0' COMMENT '管理员ID',
  `group_id` int(10) unsigned NOT NULL DEFAULT '0' COMMENT '用户组ID',
  PRIMARY KEY (`uid`,`group_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='管理员与用户组关联表';

INSERT INTO `zsk_auth_group_access` (`uid`, `group_id`) VALUES ('1', '1');
INSERT INTO `zsk_auth_group_access` (`uid`, `group_id`) VALUES ('2', '2');
INSERT INTO `zsk_auth_group_access` (`uid`, `group_id`) VALUES ('11', '1');

DROP TABLE IF EXISTS `zsk_auth_rule`;
CREATE TABLE `zsk_auth_rule` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT COMMENT '规则ID',
  `pid` int(10) unsigned NOT NULL DEFAULT '0' COMMENT '上级ID，0为顶级菜单',
  `type` tinyint(1) NOT NULL DEFAULT '1' COMMENT '类型：1菜单 2权限点（按钮/接口）',
  `title` varchar(60) NOT NULL DEFAULT '' COMMENT '名称',
  `name` varchar(100) NOT NULL DEFAULT '' COMMENT '权限标识，如 content.list',
  `path` varchar(150) NOT NULL DEFAULT '' COMMENT '前端路由路径',
  `icon` varchar(60) NOT NULL DEFAULT '' COMMENT '图标名称',
  `sort` smallint(5) unsigned NOT NULL DEFAULT '0' COMMENT '排序，越大越靠前',
  `status` tinyint(1) NOT NULL DEFAULT '1' COMMENT '状态：1启用 0禁用',
  `create_time` datetime DEFAULT NULL,
  `update_time` datetime DEFAULT NULL,
  `delete_time` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_pid` (`pid`),
  KEY `idx_name` (`name`)
) ENGINE=InnoDB AUTO_INCREMENT=672 DEFAULT CHARSET=utf8mb4 COMMENT='权限菜单表';

INSERT INTO `zsk_auth_rule` (`id`, `pid`, `type`, `title`, `name`, `path`, `icon`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('10', '0', '1', '数据看板', 'dashboard', '/dashboard', 'DashboardOutlined', '100', '1', '2026-10-28 22:20:15', '2026-10-29 15:54:05', NULL);
INSERT INTO `zsk_auth_rule` (`id`, `pid`, `type`, `title`, `name`, `path`, `icon`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('11', '10', '2', '查看看板', 'dashboard.view', '', '', '1', '1', '2026-10-28 22:20:15', '2026-10-28 22:20:15', NULL);
INSERT INTO `zsk_auth_rule` (`id`, `pid`, `type`, `title`, `name`, `path`, `icon`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('20', '0', '1', '内容管理', 'content', '', 'FileTextOutlined', '90', '1', '2026-10-28 22:20:15', '2026-10-30 10:20:32', NULL);
INSERT INTO `zsk_auth_rule` (`id`, `pid`, `type`, `title`, `name`, `path`, `icon`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('21', '201', '2', '查看列表', 'content.list', '', '', '10', '1', '2026-10-28 22:20:15', '2026-10-30 13:43:54', NULL);
INSERT INTO `zsk_auth_rule` (`id`, `pid`, `type`, `title`, `name`, `path`, `icon`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('22', '201', '2', '新增内容', 'content.create', '', '', '9', '1', '2026-10-28 22:20:15', '2026-10-30 13:43:54', NULL);
INSERT INTO `zsk_auth_rule` (`id`, `pid`, `type`, `title`, `name`, `path`, `icon`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('23', '201', '2', '编辑内容', 'content.update', '', '', '8', '1', '2026-10-28 22:20:15', '2026-10-30 13:43:54', NULL);
INSERT INTO `zsk_auth_rule` (`id`, `pid`, `type`, `title`, `name`, `path`, `icon`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('24', '201', '2', '删除内容', 'content.delete', '', '', '7', '1', '2026-10-28 22:20:15', '2026-10-30 13:43:54', NULL);
INSERT INTO `zsk_auth_rule` (`id`, `pid`, `type`, `title`, `name`, `path`, `icon`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('25', '201', '2', '批量删除', 'content.batch-delete', '', '', '6', '1', '2026-10-28 22:20:15', '2026-10-30 13:43:54', NULL);
INSERT INTO `zsk_auth_rule` (`id`, `pid`, `type`, `title`, `name`, `path`, `icon`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('26', '201', '2', '发布/下架', 'content.status', '', '', '5', '1', '2026-10-28 22:20:15', '2026-10-30 13:43:54', NULL);
INSERT INTO `zsk_auth_rule` (`id`, `pid`, `type`, `title`, `name`, `path`, `icon`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('27', '201', '2', '置顶操作', 'content.top', '', '', '4', '1', '2026-10-28 22:20:15', '2026-10-30 13:43:54', NULL);
INSERT INTO `zsk_auth_rule` (`id`, `pid`, `type`, `title`, `name`, `path`, `icon`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('28', '20', '1', '内容回收站', 'trash', '/content/trash', 'DeleteOutlined', '30', '1', '2026-10-29 22:01:03', '2026-10-29 22:01:03', NULL);
INSERT INTO `zsk_auth_rule` (`id`, `pid`, `type`, `title`, `name`, `path`, `icon`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('29', '20', '1', '标签管理', 'tag', '/tag', 'TagsOutlined', '29', '1', '2026-10-29 22:01:03', '2026-10-29 22:01:03', NULL);
INSERT INTO `zsk_auth_rule` (`id`, `pid`, `type`, `title`, `name`, `path`, `icon`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('30', '20', '1', '分类管理', 'category', '/category', 'AppstoreOutlined', '28', '1', '2026-10-28 22:20:15', '2026-10-30 10:28:24', NULL);
INSERT INTO `zsk_auth_rule` (`id`, `pid`, `type`, `title`, `name`, `path`, `icon`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('31', '30', '2', '查看列表', 'category.list', '', '', '10', '1', '2026-10-28 22:20:15', '2026-10-28 22:20:15', NULL);
INSERT INTO `zsk_auth_rule` (`id`, `pid`, `type`, `title`, `name`, `path`, `icon`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('32', '30', '2', '新增分类', 'category.create', '', '', '9', '1', '2026-10-28 22:20:15', '2026-10-28 22:20:15', NULL);
INSERT INTO `zsk_auth_rule` (`id`, `pid`, `type`, `title`, `name`, `path`, `icon`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('33', '30', '2', '编辑分类', 'category.update', '', '', '8', '1', '2026-10-28 22:20:15', '2026-10-28 22:20:15', NULL);
INSERT INTO `zsk_auth_rule` (`id`, `pid`, `type`, `title`, `name`, `path`, `icon`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('34', '30', '2', '删除分类', 'category.delete', '', '', '7', '1', '2026-10-28 22:20:15', '2026-10-28 22:20:15', NULL);
INSERT INTO `zsk_auth_rule` (`id`, `pid`, `type`, `title`, `name`, `path`, `icon`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('35', '30', '2', '启用/禁用', 'category.status', '', '', '6', '1', '2026-10-28 22:20:15', '2026-10-28 22:20:15', NULL);
INSERT INTO `zsk_auth_rule` (`id`, `pid`, `type`, `title`, `name`, `path`, `icon`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('37', '201', '2', '内容导出', 'content.export', '', '', '2', '1', '2026-10-29 22:01:03', '2026-10-30 13:43:54', NULL);
INSERT INTO `zsk_auth_rule` (`id`, `pid`, `type`, `title`, `name`, `path`, `icon`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('38', '201', '2', '内容复制', 'content.copy', '', '', '1', '1', '2026-10-29 22:01:03', '2026-10-30 13:43:54', NULL);
INSERT INTO `zsk_auth_rule` (`id`, `pid`, `type`, `title`, `name`, `path`, `icon`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('40', '0', '1', '操作日志', 'log', '/log', 'HistoryOutlined', '70', '1', '2026-10-28 22:20:15', '2026-10-29 09:48:17', NULL);
INSERT INTO `zsk_auth_rule` (`id`, `pid`, `type`, `title`, `name`, `path`, `icon`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('41', '40', '2', '查看日志', 'log.list', '', '', '10', '1', '2026-10-28 22:20:15', '2026-10-28 22:20:15', NULL);
INSERT INTO `zsk_auth_rule` (`id`, `pid`, `type`, `title`, `name`, `path`, `icon`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('42', '40', '2', '清空日志', 'log.clear', '', '', '9', '1', '2026-10-28 22:20:15', '2026-10-28 22:20:15', NULL);
INSERT INTO `zsk_auth_rule` (`id`, `pid`, `type`, `title`, `name`, `path`, `icon`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('45', '0', '1', '素材库', 'attachment', '/attachment', 'PictureOutlined', '75', '1', '2026-10-29 22:01:03', '2026-10-29 22:01:03', NULL);
INSERT INTO `zsk_auth_rule` (`id`, `pid`, `type`, `title`, `name`, `path`, `icon`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('50', '0', '1', '系统管理', 'system', '', 'SettingOutlined', '60', '1', '2026-10-28 22:20:15', '2026-10-29 09:47:22', NULL);
INSERT INTO `zsk_auth_rule` (`id`, `pid`, `type`, `title`, `name`, `path`, `icon`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('51', '50', '1', '管理员管理', 'admin', '/admin', 'TeamOutlined', '59', '1', '2026-10-28 22:20:15', '2026-10-28 22:20:15', NULL);
INSERT INTO `zsk_auth_rule` (`id`, `pid`, `type`, `title`, `name`, `path`, `icon`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('52', '50', '1', '用户组管理', 'group', '/group', 'SafetyCertificateOutlined', '58', '1', '2026-10-28 22:20:15', '2026-10-28 22:20:15', NULL);
INSERT INTO `zsk_auth_rule` (`id`, `pid`, `type`, `title`, `name`, `path`, `icon`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('53', '50', '1', '权限菜单', 'permission', '/permission', 'MenuOutlined', '57', '1', '2026-10-28 22:20:15', '2026-10-28 22:20:15', NULL);
INSERT INTO `zsk_auth_rule` (`id`, `pid`, `type`, `title`, `name`, `path`, `icon`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('54', '50', '1', '安全设置', 'security', '/security', 'SafetyCertificateOutlined', '56', '1', '2026-11-02 10:30:48', '2026-11-02 10:30:48', NULL);
INSERT INTO `zsk_auth_rule` (`id`, `pid`, `type`, `title`, `name`, `path`, `icon`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('55', '50', '1', '个人中心', 'profile', '/profile', 'UserOutlined', '55', '1', '2026-11-02 11:02:51', '2026-11-02 11:02:51', NULL);
INSERT INTO `zsk_auth_rule` (`id`, `pid`, `type`, `title`, `name`, `path`, `icon`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('61', '51', '2', '查看列表', 'admin.list', '', '', '10', '1', '2026-10-28 22:20:15', '2026-10-28 22:20:15', NULL);
INSERT INTO `zsk_auth_rule` (`id`, `pid`, `type`, `title`, `name`, `path`, `icon`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('62', '51', '2', '新增管理员', 'admin.create', '', '', '9', '1', '2026-10-28 22:20:15', '2026-10-28 22:20:15', NULL);
INSERT INTO `zsk_auth_rule` (`id`, `pid`, `type`, `title`, `name`, `path`, `icon`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('63', '51', '2', '编辑管理员', 'admin.update', '', '', '8', '1', '2026-10-28 22:20:15', '2026-10-28 22:20:15', NULL);
INSERT INTO `zsk_auth_rule` (`id`, `pid`, `type`, `title`, `name`, `path`, `icon`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('64', '51', '2', '删除管理员', 'admin.delete', '', '', '7', '1', '2026-10-28 22:20:15', '2026-10-28 22:20:15', NULL);
INSERT INTO `zsk_auth_rule` (`id`, `pid`, `type`, `title`, `name`, `path`, `icon`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('65', '51', '2', '启用/禁用', 'admin.status', '', '', '6', '1', '2026-10-28 22:20:15', '2026-10-28 22:20:15', NULL);
INSERT INTO `zsk_auth_rule` (`id`, `pid`, `type`, `title`, `name`, `path`, `icon`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('71', '52', '2', '查看列表', 'group.list', '', '', '10', '1', '2026-10-28 22:20:15', '2026-10-28 22:20:15', NULL);
INSERT INTO `zsk_auth_rule` (`id`, `pid`, `type`, `title`, `name`, `path`, `icon`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('72', '52', '2', '新增用户组', 'group.create', '', '', '9', '1', '2026-10-28 22:20:15', '2026-10-28 22:20:15', NULL);
INSERT INTO `zsk_auth_rule` (`id`, `pid`, `type`, `title`, `name`, `path`, `icon`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('73', '52', '2', '编辑用户组', 'group.update', '', '', '8', '1', '2026-10-28 22:20:15', '2026-10-28 22:20:15', NULL);
INSERT INTO `zsk_auth_rule` (`id`, `pid`, `type`, `title`, `name`, `path`, `icon`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('74', '52', '2', '删除用户组', 'group.delete', '', '', '7', '1', '2026-10-28 22:20:15', '2026-10-28 22:20:15', NULL);
INSERT INTO `zsk_auth_rule` (`id`, `pid`, `type`, `title`, `name`, `path`, `icon`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('75', '52', '2', '启用/禁用', 'group.status', '', '', '6', '1', '2026-10-28 22:20:15', '2026-10-28 22:20:15', NULL);
INSERT INTO `zsk_auth_rule` (`id`, `pid`, `type`, `title`, `name`, `path`, `icon`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('76', '52', '2', '分配权限', 'group.authorize', '', '', '5', '1', '2026-10-28 22:20:15', '2026-10-28 22:20:15', NULL);
INSERT INTO `zsk_auth_rule` (`id`, `pid`, `type`, `title`, `name`, `path`, `icon`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('81', '53', '2', '查看列表', 'permission.list', '', '', '10', '1', '2026-10-28 22:20:15', '2026-10-29 10:25:06', NULL);
INSERT INTO `zsk_auth_rule` (`id`, `pid`, `type`, `title`, `name`, `path`, `icon`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('82', '53', '2', '新增菜单', 'permission.create', '', '', '9', '1', '2026-10-28 22:20:15', '2026-10-28 22:20:15', NULL);
INSERT INTO `zsk_auth_rule` (`id`, `pid`, `type`, `title`, `name`, `path`, `icon`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('83', '53', '2', '编辑菜单', 'permission.update', '', '', '8', '1', '2026-10-28 22:20:15', '2026-10-28 22:20:15', NULL);
INSERT INTO `zsk_auth_rule` (`id`, `pid`, `type`, `title`, `name`, `path`, `icon`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('84', '53', '2', '删除菜单', 'permission.delete', '', '', '7', '1', '2026-10-28 22:20:15', '2026-10-28 22:20:15', NULL);
INSERT INTO `zsk_auth_rule` (`id`, `pid`, `type`, `title`, `name`, `path`, `icon`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('85', '53', '2', '启用/禁用', 'permission.status', '', '', '6', '1', '2026-10-28 22:20:15', '2026-10-28 22:20:15', NULL);
INSERT INTO `zsk_auth_rule` (`id`, `pid`, `type`, `title`, `name`, `path`, `icon`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('91', '54', '2', '查看', 'security.view', '', '', '56', '1', '2026-11-02 10:30:48', '2026-11-02 10:30:48', NULL);
INSERT INTO `zsk_auth_rule` (`id`, `pid`, `type`, `title`, `name`, `path`, `icon`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('92', '55', '2', '查看', 'profile.view', '', '', '55', '1', '2026-11-02 11:02:51', '2026-11-02 11:02:51', NULL);
INSERT INTO `zsk_auth_rule` (`id`, `pid`, `type`, `title`, `name`, `path`, `icon`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('100', '0', '1', '用户管理', 'user', '/user', 'TeamOutlined', '65', '1', '2026-10-31 09:26:52', '2026-10-31 11:48:45', NULL);
INSERT INTO `zsk_auth_rule` (`id`, `pid`, `type`, `title`, `name`, `path`, `icon`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('101', '100', '2', '查看用户', 'user.list', '', '', '10', '1', '2026-10-31 09:26:52', '2026-10-31 11:48:45', NULL);
INSERT INTO `zsk_auth_rule` (`id`, `pid`, `type`, `title`, `name`, `path`, `icon`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('102', '100', '2', '用户详情', 'user.view', '', '', '9', '1', '2026-10-31 09:26:52', '2026-10-31 11:48:45', NULL);
INSERT INTO `zsk_auth_rule` (`id`, `pid`, `type`, `title`, `name`, `path`, `icon`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('103', '100', '2', '编辑用户', 'user.update', '', '', '8', '1', '2026-10-31 09:26:52', '2026-10-31 11:48:45', NULL);
INSERT INTO `zsk_auth_rule` (`id`, `pid`, `type`, `title`, `name`, `path`, `icon`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('104', '100', '2', '启用/禁用', 'user.status', '', '', '7', '1', '2026-10-31 09:26:52', '2026-10-31 11:48:45', NULL);
INSERT INTO `zsk_auth_rule` (`id`, `pid`, `type`, `title`, `name`, `path`, `icon`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('105', '100', '2', '重置密码', 'user.reset-password', '', '', '6', '1', '2026-10-31 09:26:52', '2026-10-31 11:48:45', NULL);
INSERT INTO `zsk_auth_rule` (`id`, `pid`, `type`, `title`, `name`, `path`, `icon`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('106', '100', '2', '调整积分', 'user.points', '', '', '5', '1', '2026-10-31 09:26:52', '2026-10-31 11:48:45', NULL);
INSERT INTO `zsk_auth_rule` (`id`, `pid`, `type`, `title`, `name`, `path`, `icon`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('107', '100', '2', '调整经验', 'user.exp', '', '', '4', '1', '2026-10-31 09:26:52', '2026-10-31 11:48:45', NULL);
INSERT INTO `zsk_auth_rule` (`id`, `pid`, `type`, `title`, `name`, `path`, `icon`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('108', '100', '2', '查看等级规则', 'level.list', '', '', '3', '1', '2026-10-31 09:26:52', '2026-10-31 11:48:45', NULL);
INSERT INTO `zsk_auth_rule` (`id`, `pid`, `type`, `title`, `name`, `path`, `icon`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('109', '100', '2', '新增等级', 'level.create', '', '', '2', '1', '2026-10-31 09:26:52', '2026-10-31 11:48:45', NULL);
INSERT INTO `zsk_auth_rule` (`id`, `pid`, `type`, `title`, `name`, `path`, `icon`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('110', '100', '2', '编辑等级', 'level.update', '', '', '1', '1', '2026-10-31 09:26:52', '2026-10-31 11:48:45', NULL);
INSERT INTO `zsk_auth_rule` (`id`, `pid`, `type`, `title`, `name`, `path`, `icon`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('111', '100', '2', '新增用户', 'user.create', '', '', '9', '1', '2026-10-31 11:48:45', '2026-10-31 11:48:45', NULL);
INSERT INTO `zsk_auth_rule` (`id`, `pid`, `type`, `title`, `name`, `path`, `icon`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('120', '0', '1', '互动管理', 'interact', '/interact', 'MessageOutlined', '64', '1', '2026-10-31 09:26:52', '2026-10-31 11:48:45', NULL);
INSERT INTO `zsk_auth_rule` (`id`, `pid`, `type`, `title`, `name`, `path`, `icon`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('121', '120', '2', '查看评论', 'comment.list', '', '', '10', '1', '2026-10-31 09:26:52', '2026-10-31 11:48:45', NULL);
INSERT INTO `zsk_auth_rule` (`id`, `pid`, `type`, `title`, `name`, `path`, `icon`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('122', '120', '2', '评论审核', 'comment.audit', '', '', '9', '1', '2026-10-31 09:26:52', '2026-10-31 11:48:45', NULL);
INSERT INTO `zsk_auth_rule` (`id`, `pid`, `type`, `title`, `name`, `path`, `icon`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('123', '120', '2', '删除评论', 'comment.delete', '', '', '8', '1', '2026-10-31 09:26:52', '2026-10-31 11:48:45', NULL);
INSERT INTO `zsk_auth_rule` (`id`, `pid`, `type`, `title`, `name`, `path`, `icon`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('124', '120', '2', '评论配置', 'comment.config', '', '', '7', '1', '2026-10-31 09:26:52', '2026-10-31 11:48:45', NULL);
INSERT INTO `zsk_auth_rule` (`id`, `pid`, `type`, `title`, `name`, `path`, `icon`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('125', '120', '2', '查看举报', 'report.list', '', '', '6', '1', '2026-10-31 09:26:52', '2026-10-31 11:48:45', NULL);
INSERT INTO `zsk_auth_rule` (`id`, `pid`, `type`, `title`, `name`, `path`, `icon`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('126', '120', '2', '处理举报', 'report.handle', '', '', '5', '1', '2026-10-31 09:26:52', '2026-10-31 11:48:45', NULL);
INSERT INTO `zsk_auth_rule` (`id`, `pid`, `type`, `title`, `name`, `path`, `icon`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('127', '120', '2', '积分规则配置', 'points.rule', '', '', '4', '1', '2026-10-31 09:26:52', '2026-10-31 11:48:45', NULL);
INSERT INTO `zsk_auth_rule` (`id`, `pid`, `type`, `title`, `name`, `path`, `icon`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('128', '120', '2', '积分统计', 'points.stat', '', '', '3', '1', '2026-10-31 09:26:52', '2026-10-31 11:48:45', NULL);
INSERT INTO `zsk_auth_rule` (`id`, `pid`, `type`, `title`, `name`, `path`, `icon`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('140', '0', '1', '开放平台', 'open', '/open-app', 'ApiOutlined', '50', '1', '2026-10-31 09:26:52', '2026-10-31 11:48:45', NULL);
INSERT INTO `zsk_auth_rule` (`id`, `pid`, `type`, `title`, `name`, `path`, `icon`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('141', '140', '2', '查看应用', 'open.list', '', '', '10', '1', '2026-10-31 09:26:52', '2026-10-31 11:48:45', NULL);
INSERT INTO `zsk_auth_rule` (`id`, `pid`, `type`, `title`, `name`, `path`, `icon`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('142', '140', '2', '新增应用', 'open.create', '', '', '9', '1', '2026-10-31 09:26:52', '2026-10-31 11:48:45', NULL);
INSERT INTO `zsk_auth_rule` (`id`, `pid`, `type`, `title`, `name`, `path`, `icon`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('143', '140', '2', '编辑应用', 'open.update', '', '', '8', '1', '2026-10-31 09:26:52', '2026-10-31 11:48:45', NULL);
INSERT INTO `zsk_auth_rule` (`id`, `pid`, `type`, `title`, `name`, `path`, `icon`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('144', '140', '2', '启用/禁用', 'open.status', '', '', '7', '1', '2026-10-31 09:26:52', '2026-10-31 11:48:45', NULL);
INSERT INTO `zsk_auth_rule` (`id`, `pid`, `type`, `title`, `name`, `path`, `icon`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('145', '140', '2', '轮换密钥', 'open.rotate', '', '', '6', '1', '2026-10-31 09:26:52', '2026-10-31 11:48:45', NULL);
INSERT INTO `zsk_auth_rule` (`id`, `pid`, `type`, `title`, `name`, `path`, `icon`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('201', '20', '1', '内容列表', 'content.list', '/content', 'FileTextOutlined', '31', '1', '2026-10-30 10:20:32', '2026-10-30 10:20:32', NULL);
INSERT INTO `zsk_auth_rule` (`id`, `pid`, `type`, `title`, `name`, `path`, `icon`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('281', '28', '2', '恢复内容', 'content.restore', '', '', '10', '1', '2026-10-29 22:01:03', '2026-10-29 22:01:03', NULL);
INSERT INTO `zsk_auth_rule` (`id`, `pid`, `type`, `title`, `name`, `path`, `icon`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('282', '28', '2', '彻底删除', 'content.force-delete', '', '', '9', '1', '2026-10-29 22:01:03', '2026-10-29 22:01:03', NULL);
INSERT INTO `zsk_auth_rule` (`id`, `pid`, `type`, `title`, `name`, `path`, `icon`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('291', '29', '2', '查看标签', 'tag.list', '', '', '10', '1', '2026-10-29 22:01:03', '2026-10-29 22:01:03', NULL);
INSERT INTO `zsk_auth_rule` (`id`, `pid`, `type`, `title`, `name`, `path`, `icon`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('292', '29', '2', '新增标签', 'tag.create', '', '', '9', '1', '2026-10-29 22:01:03', '2026-10-29 22:01:03', NULL);
INSERT INTO `zsk_auth_rule` (`id`, `pid`, `type`, `title`, `name`, `path`, `icon`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('293', '29', '2', '编辑标签', 'tag.update', '', '', '8', '1', '2026-10-29 22:01:03', '2026-10-29 22:01:03', NULL);
INSERT INTO `zsk_auth_rule` (`id`, `pid`, `type`, `title`, `name`, `path`, `icon`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('294', '29', '2', '删除标签', 'tag.delete', '', '', '7', '1', '2026-10-29 22:01:03', '2026-10-29 22:01:03', NULL);
INSERT INTO `zsk_auth_rule` (`id`, `pid`, `type`, `title`, `name`, `path`, `icon`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('300', '0', '1', '桌面宠物', 'pet', '', 'GiftOutlined', '55', '1', '2026-12-10 09:51:51', '2026-12-10 13:34:47', NULL);
INSERT INTO `zsk_auth_rule` (`id`, `pid`, `type`, `title`, `name`, `path`, `icon`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('301', '305', '2', '查看列表', 'pet.list', '', '', '10', '1', '2026-12-10 09:51:51', '2026-12-10 13:34:47', NULL);
INSERT INTO `zsk_auth_rule` (`id`, `pid`, `type`, `title`, `name`, `path`, `icon`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('302', '305', '2', '新增宠物/发码', 'pet.create', '', '', '9', '1', '2026-12-10 09:51:51', '2026-12-10 13:34:47', NULL);
INSERT INTO `zsk_auth_rule` (`id`, `pid`, `type`, `title`, `name`, `path`, `icon`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('303', '305', '2', '启停宠物', 'pet.status', '', '', '8', '1', '2026-12-10 09:51:51', '2026-12-10 13:34:47', NULL);
INSERT INTO `zsk_auth_rule` (`id`, `pid`, `type`, `title`, `name`, `path`, `icon`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('304', '305', '2', '激活码管理', 'pet.license', '', '', '7', '1', '2026-12-10 09:51:51', '2026-12-10 13:34:47', NULL);
INSERT INTO `zsk_auth_rule` (`id`, `pid`, `type`, `title`, `name`, `path`, `icon`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('305', '300', '1', '桌宠管理', 'pet.manage', '/pet', 'GiftOutlined', '10', '1', '2026-12-10 13:34:47', '2026-12-10 13:34:47', NULL);
INSERT INTO `zsk_auth_rule` (`id`, `pid`, `type`, `title`, `name`, `path`, `icon`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('306', '300', '1', '模板库', 'pet.template', '/pet/template', 'AppstoreOutlined', '9', '1', '2026-12-10 13:34:47', '2026-12-10 13:34:47', NULL);
INSERT INTO `zsk_auth_rule` (`id`, `pid`, `type`, `title`, `name`, `path`, `icon`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('307', '306', '2', '查看模板', 'pet.template.list', '', '', '10', '1', '2026-12-10 13:34:47', '2026-12-10 13:34:47', NULL);
INSERT INTO `zsk_auth_rule` (`id`, `pid`, `type`, `title`, `name`, `path`, `icon`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('308', '306', '2', '上传模板', 'pet.template.upload', '', '', '9', '1', '2026-12-10 13:34:47', '2026-12-10 13:34:47', NULL);
INSERT INTO `zsk_auth_rule` (`id`, `pid`, `type`, `title`, `name`, `path`, `icon`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('309', '306', '2', '编辑模板', 'pet.template.update', '', '', '8', '1', '2026-12-10 13:34:47', '2026-12-10 13:34:47', NULL);
INSERT INTO `zsk_auth_rule` (`id`, `pid`, `type`, `title`, `name`, `path`, `icon`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('310', '306', '2', '启停模板', 'pet.template.status', '', '', '7', '1', '2026-12-10 13:34:47', '2026-12-10 13:34:47', NULL);
INSERT INTO `zsk_auth_rule` (`id`, `pid`, `type`, `title`, `name`, `path`, `icon`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('311', '306', '2', '删除模板', 'pet.template.delete', '', '', '6', '1', '2026-12-10 13:34:47', '2026-12-10 13:34:47', NULL);
INSERT INTO `zsk_auth_rule` (`id`, `pid`, `type`, `title`, `name`, `path`, `icon`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('312', '300', '1', '成长规则', 'pet.config.page', '/pet/config', 'SlidersOutlined', '8', '1', '2026-12-10 20:15:10', '2026-12-10 20:22:42', NULL);
INSERT INTO `zsk_auth_rule` (`id`, `pid`, `type`, `title`, `name`, `path`, `icon`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('313', '312', '2', '查看规则', 'pet.config', '', '', '10', '1', '2026-12-10 20:15:10', '2026-12-10 20:22:42', NULL);
INSERT INTO `zsk_auth_rule` (`id`, `pid`, `type`, `title`, `name`, `path`, `icon`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('314', '312', '2', '修改规则', 'pet.config.save', '', '', '9', '1', '2026-12-10 20:15:10', '2026-12-10 20:22:42', NULL);
INSERT INTO `zsk_auth_rule` (`id`, `pid`, `type`, `title`, `name`, `path`, `icon`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('451', '45', '2', '查看素材', 'attachment.list', '', '', '10', '1', '2026-10-29 22:01:03', '2026-10-29 22:01:03', NULL);
INSERT INTO `zsk_auth_rule` (`id`, `pid`, `type`, `title`, `name`, `path`, `icon`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('452', '45', '2', '上传文件', 'attachment.upload', '', '', '9', '1', '2026-10-29 22:01:03', '2026-10-29 22:01:03', NULL);
INSERT INTO `zsk_auth_rule` (`id`, `pid`, `type`, `title`, `name`, `path`, `icon`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('453', '45', '2', '编辑素材', 'attachment.update', '', '', '8', '1', '2026-10-29 22:01:03', '2026-10-29 22:01:03', NULL);
INSERT INTO `zsk_auth_rule` (`id`, `pid`, `type`, `title`, `name`, `path`, `icon`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('454', '45', '2', '删除素材', 'attachment.delete', '', '', '7', '1', '2026-10-29 22:01:03', '2026-10-29 22:01:03', NULL);
INSERT INTO `zsk_auth_rule` (`id`, `pid`, `type`, `title`, `name`, `path`, `icon`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('455', '45', '2', '分组管理', 'attachment.folder', '', '', '6', '1', '2026-10-30 12:09:36', '2026-10-30 12:09:36', NULL);
INSERT INTO `zsk_auth_rule` (`id`, `pid`, `type`, `title`, `name`, `path`, `icon`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('600', '0', '1', '全民健身', 'fitness', '/fitness', 'HeartOutlined', '95', '1', '2026-11-24 15:06:22', '2026-11-24 15:06:22', NULL);
INSERT INTO `zsk_auth_rule` (`id`, `pid`, `type`, `title`, `name`, `path`, `icon`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('601', '600', '1', '统计管理', 'fitness.stat', '/fitness/stat', '', '95', '1', '2026-11-24 15:06:22', '2026-11-24 15:06:22', NULL);
INSERT INTO `zsk_auth_rule` (`id`, `pid`, `type`, `title`, `name`, `path`, `icon`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('602', '600', '1', '门店管理', 'fitness.store', '/fitness/store', '', '94', '1', '2026-11-24 15:06:22', '2026-11-24 15:06:22', NULL);
INSERT INTO `zsk_auth_rule` (`id`, `pid`, `type`, `title`, `name`, `path`, `icon`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('603', '600', '1', '教练管理', 'fitness.coach', '/fitness/coach', '', '93', '1', '2026-11-24 15:06:22', '2026-11-24 15:06:22', NULL);
INSERT INTO `zsk_auth_rule` (`id`, `pid`, `type`, `title`, `name`, `path`, `icon`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('604', '600', '1', '会员管理', 'fitness.member', '/fitness/member', '', '92', '1', '2026-11-24 15:06:22', '2026-11-24 15:06:22', NULL);
INSERT INTO `zsk_auth_rule` (`id`, `pid`, `type`, `title`, `name`, `path`, `icon`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('605', '600', '1', '企业管理', 'fitness.enterprise', '/fitness/enterprise', '', '91', '1', '2026-11-24 15:06:22', '2026-11-24 15:06:22', NULL);
INSERT INTO `zsk_auth_rule` (`id`, `pid`, `type`, `title`, `name`, `path`, `icon`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('611', '601', '2', '查看统计', 'fitness.stat.view', '', '', '10', '1', '2026-11-24 15:06:22', '2026-11-24 15:06:22', NULL);
INSERT INTO `zsk_auth_rule` (`id`, `pid`, `type`, `title`, `name`, `path`, `icon`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('620', '602', '2', '查看门店', 'fitness.store.list', '', '', '10', '1', '2026-11-24 15:06:22', '2026-11-24 15:06:22', NULL);
INSERT INTO `zsk_auth_rule` (`id`, `pid`, `type`, `title`, `name`, `path`, `icon`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('621', '602', '2', '新增门店', 'fitness.store.create', '', '', '9', '1', '2026-11-24 15:06:22', '2026-11-24 15:06:22', NULL);
INSERT INTO `zsk_auth_rule` (`id`, `pid`, `type`, `title`, `name`, `path`, `icon`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('622', '602', '2', '编辑门店', 'fitness.store.update', '', '', '8', '1', '2026-11-24 15:06:22', '2026-11-24 15:06:22', NULL);
INSERT INTO `zsk_auth_rule` (`id`, `pid`, `type`, `title`, `name`, `path`, `icon`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('623', '602', '2', '删除门店', 'fitness.store.delete', '', '', '7', '1', '2026-11-24 15:06:22', '2026-11-24 15:06:22', NULL);
INSERT INTO `zsk_auth_rule` (`id`, `pid`, `type`, `title`, `name`, `path`, `icon`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('630', '603', '2', '查看教练', 'fitness.coach.list', '', '', '10', '1', '2026-11-24 15:06:22', '2026-11-24 15:06:22', NULL);
INSERT INTO `zsk_auth_rule` (`id`, `pid`, `type`, `title`, `name`, `path`, `icon`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('631', '603', '2', '加入教练', 'fitness.coach.create', '', '', '9', '1', '2026-11-24 15:06:22', '2026-11-24 15:06:22', NULL);
INSERT INTO `zsk_auth_rule` (`id`, `pid`, `type`, `title`, `name`, `path`, `icon`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('632', '603', '2', '编辑教练', 'fitness.coach.update', '', '', '8', '1', '2026-11-24 15:06:22', '2026-11-24 15:06:22', NULL);
INSERT INTO `zsk_auth_rule` (`id`, `pid`, `type`, `title`, `name`, `path`, `icon`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('633', '603', '2', '绑定门店', 'fitness.coach.bind-store', '', '', '7', '1', '2026-11-24 15:06:22', '2026-11-24 15:06:22', NULL);
INSERT INTO `zsk_auth_rule` (`id`, `pid`, `type`, `title`, `name`, `path`, `icon`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('634', '603', '2', '绑定学员', 'fitness.coach.bind-students', '', '', '6', '1', '2026-11-24 15:06:22', '2026-11-24 15:06:22', NULL);
INSERT INTO `zsk_auth_rule` (`id`, `pid`, `type`, `title`, `name`, `path`, `icon`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('635', '603', '2', '绩效管理', 'fitness.coach.performance', '', '', '5', '1', '2026-11-24 15:06:22', '2026-11-24 15:06:22', NULL);
INSERT INTO `zsk_auth_rule` (`id`, `pid`, `type`, `title`, `name`, `path`, `icon`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('636', '603', '2', '教练离职', 'fitness.coach.resign', '', '', '4', '1', '2026-11-24 15:06:22', '2026-11-24 15:06:22', NULL);
INSERT INTO `zsk_auth_rule` (`id`, `pid`, `type`, `title`, `name`, `path`, `icon`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('640', '604', '2', '查看会员', 'fitness.member.list', '', '', '10', '1', '2026-11-24 15:06:22', '2026-11-24 15:06:22', NULL);
INSERT INTO `zsk_auth_rule` (`id`, `pid`, `type`, `title`, `name`, `path`, `icon`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('641', '604', '2', '新增会员', 'fitness.member.create', '', '', '9', '1', '2026-11-24 15:06:22', '2026-11-24 15:06:22', NULL);
INSERT INTO `zsk_auth_rule` (`id`, `pid`, `type`, `title`, `name`, `path`, `icon`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('642', '604', '2', '编辑会员', 'fitness.member.update', '', '', '8', '1', '2026-11-24 15:06:22', '2026-11-24 15:06:22', NULL);
INSERT INTO `zsk_auth_rule` (`id`, `pid`, `type`, `title`, `name`, `path`, `icon`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('643', '604', '2', '消课', 'fitness.member.consume', '', '', '7', '1', '2026-11-24 15:06:22', '2026-11-24 15:06:22', NULL);
INSERT INTO `zsk_auth_rule` (`id`, `pid`, `type`, `title`, `name`, `path`, `icon`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('644', '604', '2', '会员卡管理', 'fitness.member.card', '', '', '6', '1', '2026-11-24 15:06:22', '2026-11-24 15:06:22', NULL);
INSERT INTO `zsk_auth_rule` (`id`, `pid`, `type`, `title`, `name`, `path`, `icon`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('645', '604', '2', '删除会员', 'fitness.member.delete', '', '', '5', '1', '2026-11-24 15:06:22', '2026-11-24 15:06:22', NULL);
INSERT INTO `zsk_auth_rule` (`id`, `pid`, `type`, `title`, `name`, `path`, `icon`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('650', '605', '2', '查看企业', 'fitness.enterprise.list', '', '', '10', '1', '2026-11-24 15:06:22', '2026-11-24 15:06:22', NULL);
INSERT INTO `zsk_auth_rule` (`id`, `pid`, `type`, `title`, `name`, `path`, `icon`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('651', '605', '2', '新增企业', 'fitness.enterprise.create', '', '', '9', '1', '2026-11-24 15:06:22', '2026-11-24 15:06:22', NULL);
INSERT INTO `zsk_auth_rule` (`id`, `pid`, `type`, `title`, `name`, `path`, `icon`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('652', '605', '2', '编辑企业', 'fitness.enterprise.update', '', '', '8', '1', '2026-11-24 15:06:22', '2026-11-24 15:06:22', NULL);
INSERT INTO `zsk_auth_rule` (`id`, `pid`, `type`, `title`, `name`, `path`, `icon`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('653', '605', '2', '绑定学员', 'fitness.enterprise.bind-students', '', '', '7', '1', '2026-11-24 15:06:22', '2026-11-24 15:06:22', NULL);
INSERT INTO `zsk_auth_rule` (`id`, `pid`, `type`, `title`, `name`, `path`, `icon`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('654', '605', '2', '删除企业', 'fitness.enterprise.delete', '', '', '6', '1', '2026-11-24 15:06:22', '2026-11-24 15:06:22', NULL);
INSERT INTO `zsk_auth_rule` (`id`, `pid`, `type`, `title`, `name`, `path`, `icon`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('660', '600', '2', '查看预约', 'fitness.booking.list', '', '', '8', '1', '2026-12-03 09:13:39', '2026-12-03 09:13:39', NULL);
INSERT INTO `zsk_auth_rule` (`id`, `pid`, `type`, `title`, `name`, `path`, `icon`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('661', '600', '2', '新增预约', 'fitness.booking.create', '', '', '7', '1', '2026-12-03 09:13:39', '2026-12-03 09:13:39', NULL);
INSERT INTO `zsk_auth_rule` (`id`, `pid`, `type`, `title`, `name`, `path`, `icon`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('662', '600', '2', '取消预约', 'fitness.booking.cancel', '', '', '6', '1', '2026-12-03 09:13:39', '2026-12-03 09:13:39', NULL);
INSERT INTO `zsk_auth_rule` (`id`, `pid`, `type`, `title`, `name`, `path`, `icon`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('670', '602', '2', '课程类型管理', 'fitness.store.course', '', '', '6', '1', '2026-12-03 19:40:17', '2026-12-03 19:40:17', NULL);
INSERT INTO `zsk_auth_rule` (`id`, `pid`, `type`, `title`, `name`, `path`, `icon`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('671', '602', '2', '查看课程课时', 'fitness.course.view', '', '', '5', '1', '2026-12-07 12:23:36', '2026-12-07 12:23:36', NULL);

DROP TABLE IF EXISTS `zsk_category`;
CREATE TABLE `zsk_category` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT COMMENT '主键',
  `name` varchar(60) NOT NULL DEFAULT '' COMMENT '分类名称',
  `slug` varchar(60) NOT NULL DEFAULT '' COMMENT '英文标识',
  `description` varchar(255) NOT NULL DEFAULT '' COMMENT '分类描述',
  `sort` int(11) NOT NULL DEFAULT '0' COMMENT '排序 越大越前',
  `status` tinyint(1) NOT NULL DEFAULT '1' COMMENT '状态 1启用 0禁用',
  `create_time` datetime DEFAULT NULL COMMENT '创建时间',
  `update_time` datetime DEFAULT NULL COMMENT '更新时间',
  `delete_time` datetime DEFAULT NULL COMMENT '软删除时间',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_slug` (`slug`),
  KEY `idx_status` (`status`)
) ENGINE=InnoDB AUTO_INCREMENT=7 DEFAULT CHARSET=utf8mb4 COMMENT='内容分类表';

INSERT INTO `zsk_category` (`id`, `name`, `slug`, `description`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('1', '人工智能', 'ai', '大模型、算力与产业落地', '100', '1', '2026-10-30 17:51:17', '2026-10-30 20:17:39', NULL);
INSERT INTO `zsk_category` (`id`, `name`, `slug`, `description`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('2', '互联网', 'internet', '平台经济、网络基础设施与新业态', '90', '1', '2026-10-30 17:51:17', '2026-10-30 17:51:17', NULL);
INSERT INTO `zsk_category` (`id`, `name`, `slug`, `description`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('3', '医疗健康', 'medical', '智慧医院、医共体与医药创新', '80', '1', '2026-10-30 17:51:17', '2026-10-30 17:51:17', NULL);
INSERT INTO `zsk_category` (`id`, `name`, `slug`, `description`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('4', '民生服务', 'livelihood', '养老、社区与公共服务数字化', '70', '1', '2026-10-30 17:51:17', '2026-10-30 17:51:17', NULL);
INSERT INTO `zsk_category` (`id`, `name`, `slug`, `description`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('5', '数字经济', 'digital-economy', '数据要素、产业数字化与治理', '60', '1', '2026-10-30 17:51:17', '2026-10-30 17:51:17', NULL);
INSERT INTO `zsk_category` (`id`, `name`, `slug`, `description`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('6', '前沿科技', 'frontier-tech', '具身智能、量子与未来产业', '50', '1', '2026-10-30 17:51:17', '2026-10-30 20:07:01', NULL);

DROP TABLE IF EXISTS `zsk_comment`;
CREATE TABLE `zsk_comment` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT COMMENT '主键',
  `user_id` int(10) unsigned NOT NULL DEFAULT '0' COMMENT '用户ID',
  `content_id` int(10) unsigned NOT NULL DEFAULT '0' COMMENT '内容ID',
  `pid` int(10) unsigned NOT NULL DEFAULT '0' COMMENT '父评论ID，0为顶层',
  `root_id` int(10) unsigned NOT NULL DEFAULT '0' COMMENT '根评论ID，用于按楼聚合',
  `content` varchar(1000) NOT NULL DEFAULT '' COMMENT '评论内容（已过 HTML 白名单）',
  `like_count` int(10) unsigned NOT NULL DEFAULT '0' COMMENT '点赞数',
  `status` tinyint(1) NOT NULL DEFAULT '0' COMMENT '状态 0待审 1通过 2驳回',
  `ip` varchar(45) NOT NULL DEFAULT '' COMMENT '发布IP',
  `create_time` datetime DEFAULT NULL,
  `update_time` datetime DEFAULT NULL,
  `delete_time` datetime DEFAULT NULL COMMENT '软删除时间',
  PRIMARY KEY (`id`),
  KEY `idx_content_status_create` (`content_id`,`status`,`create_time`),
  KEY `idx_root` (`root_id`),
  KEY `idx_user` (`user_id`),
  KEY `idx_delete` (`delete_time`)
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COMMENT='内容评论表';

INSERT INTO `zsk_comment` (`id`, `user_id`, `content_id`, `pid`, `root_id`, `content`, `like_count`, `status`, `ip`, `create_time`, `update_time`, `delete_time`) VALUES ('1', '57', '10', '0', '1', '??', '0', '1', '127.0.0.1', '2026-10-31 13:55:41', '2026-10-31 13:55:41', NULL);
INSERT INTO `zsk_comment` (`id`, `user_id`, `content_id`, `pid`, `root_id`, `content`, `like_count`, `status`, `ip`, `create_time`, `update_time`, `delete_time`) VALUES ('2', '57', '10', '1', '1', '11', '0', '1', '127.0.0.1', '2026-10-31 13:55:50', '2026-10-31 13:55:50', NULL);

DROP TABLE IF EXISTS `zsk_comment_like`;
CREATE TABLE `zsk_comment_like` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT COMMENT '主键',
  `user_id` int(10) unsigned NOT NULL DEFAULT '0' COMMENT '用户ID',
  `comment_id` int(10) unsigned NOT NULL DEFAULT '0' COMMENT '评论ID',
  `create_time` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_user_comment` (`user_id`,`comment_id`),
  KEY `idx_comment` (`comment_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='评论点赞表';

DROP TABLE IF EXISTS `zsk_content`;
CREATE TABLE `zsk_content` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT COMMENT '主键',
  `category_id` int(10) unsigned NOT NULL DEFAULT '0' COMMENT '分类ID',
  `title` varchar(200) NOT NULL DEFAULT '' COMMENT '标题',
  `author` varchar(50) NOT NULL DEFAULT '' COMMENT '作者',
  `cover` varchar(255) NOT NULL DEFAULT '' COMMENT '封面图URL',
  `tags` varchar(255) NOT NULL DEFAULT '' COMMENT '标签 逗号分隔',
  `summary` varchar(500) NOT NULL DEFAULT '' COMMENT '摘要',
  `seo_title` varchar(200) NOT NULL DEFAULT '' COMMENT 'SEO标题，空则回退用 title',
  `seo_keywords` varchar(255) NOT NULL DEFAULT '' COMMENT 'SEO关键词，逗号分隔',
  `seo_description` varchar(500) NOT NULL DEFAULT '' COMMENT 'SEO描述，空则回退用 summary',
  `content` mediumtext COMMENT '正文内容',
  `status` tinyint(1) NOT NULL DEFAULT '0' COMMENT '状态 0草稿 1已发布 2已下架',
  `is_top` tinyint(1) NOT NULL DEFAULT '0' COMMENT '是否置顶 1是 0否',
  `attachment_count` int(10) unsigned NOT NULL DEFAULT '0' COMMENT '引用附件数',
  `views` int(10) unsigned NOT NULL DEFAULT '0' COMMENT '浏览量',
  `favorite_count` int(10) unsigned NOT NULL DEFAULT '0' COMMENT '收藏数（冗余）',
  `comment_count` int(10) unsigned NOT NULL DEFAULT '0' COMMENT '评论数（冗余，仅统计已通过）',
  `sort` int(11) NOT NULL DEFAULT '0' COMMENT '排序 越大越前',
  `publish_time` datetime DEFAULT NULL COMMENT '发布时间',
  `create_time` datetime DEFAULT NULL COMMENT '创建时间',
  `update_time` datetime DEFAULT NULL COMMENT '更新时间',
  `delete_time` datetime DEFAULT NULL COMMENT '软删除时间',
  PRIMARY KEY (`id`),
  KEY `idx_category` (`category_id`),
  KEY `idx_status` (`status`),
  KEY `idx_create` (`create_time`),
  KEY `idx_delete` (`delete_time`),
  FULLTEXT KEY `ft_search` (`title`,`summary`,`content`) /*!50100 WITH PARSER `ngram` */ 
) ENGINE=InnoDB AUTO_INCREMENT=31 DEFAULT CHARSET=utf8mb4 COMMENT='内容表';

INSERT INTO `zsk_content` (`id`, `category_id`, `title`, `author`, `cover`, `tags`, `summary`, `seo_title`, `seo_keywords`, `seo_description`, `content`, `status`, `is_top`, `attachment_count`, `views`, `favorite_count`, `comment_count`, `sort`, `publish_time`, `create_time`, `update_time`, `delete_time`) VALUES ('1', '1', '国产大模型进入\"落地年\"：竞争焦点从参数规模转向场景深度', '林越', '/storage/image/20261030/175118_5a5b214bba4a.png', '产业落地,人工智能,数字化转型,成本控制', '参数竞赛告一段落，2026 年的关键词变成\"能不能用、值不值\"。我们梳理了制造、金融、政务三类场景的落地成本结构变化。', '', '', '', '<p>过去两年，大模型行业的发布会几乎都在比参数：千亿、万亿、上下文长度。进入 2026 年，这个指标正在失去解释力——<strong>客户问的第一句话变成了\"在我这条产线上能省多少钱\"</strong>。</p><p>配图：ai-datacenter</p><h2>一、参数不再决定胜负</h2><p>某汽车零部件厂商的实测数据显示，把通用大模型换成经过领域微调的 70 亿参数模型后，质检报告的准确率从 81% 提升到 94%，而单次推理成本下降了约 <strong>72%</strong>。这说明在垂直场景里，<em>数据质量与流程贴合度</em>的权重已经超过模型规模。</p><blockquote>模型能力的边际收益在递减，而流程改造的边际收益才刚刚开始释放。</blockquote><h2>二、真正的成本在\"最后一公里\"</h2><p>调研中，企业反馈最多的不是模型不够聪明，而是三类落地摩擦：</p><ul><li><strong>数据孤岛</strong>：业务数据分散在七八个系统里，光做对齐就要两三个月</li><li><strong>责任边界</strong>：模型给出建议后，出错算谁的？多数企业卡在这一步</li><li><strong>效果度量</strong>：没有基线，说不清\"提升了 30%\"到底指什么</li></ul><h2>三、算力价格下探带来的新变量</h2><p>随着国产算力卡批量交付，2026 年三季度单位算力价格较去年同期下降约四成。这直接改变了经济账：此前因为成本被否决的长文本处理、全量质检等场景，现在重新进入了可行性区间。</p><table style=\"width: auto\"><tbody><tr><th colspan=\"1\" rowspan=\"1\" width=\"auto\">场景</th><th colspan=\"1\" rowspan=\"1\" width=\"auto\">2025 年单次成本</th><th colspan=\"1\" rowspan=\"1\" width=\"auto\">2026 年单次成本</th><th colspan=\"1\" rowspan=\"1\" width=\"auto\">结论</th></tr><tr><td colspan=\"1\" rowspan=\"1\" width=\"auto\">长文档摘要</td><td colspan=\"1\" rowspan=\"1\" width=\"auto\">0.42 元</td><td colspan=\"1\" rowspan=\"1\" width=\"auto\">0.11 元</td><td colspan=\"1\" rowspan=\"1\" width=\"auto\">已可全量铺开</td></tr><tr><td colspan=\"1\" rowspan=\"1\" width=\"auto\">图像质检</td><td colspan=\"1\" rowspan=\"1\" width=\"auto\">0.18 元</td><td colspan=\"1\" rowspan=\"1\" width=\"auto\">0.05 元</td><td colspan=\"1\" rowspan=\"1\" width=\"auto\">替代人工抽检</td></tr><tr><td colspan=\"1\" rowspan=\"1\" width=\"auto\">坐席辅助</td><td colspan=\"1\" rowspan=\"1\" width=\"auto\">0.09 元</td><td colspan=\"1\" rowspan=\"1\" width=\"auto\">0.03 元</td><td colspan=\"1\" rowspan=\"1\" width=\"auto\">全员可用</td></tr></tbody></table><h2>四、接下来看什么</h2><p>判断一家模型公司是否走出了\"demo 阶段\"，可以只看一个指标：<strong>它的收入里有多少来自按效果计费</strong>。按 token 收费说明还在卖算力，按结果收费才说明真的解决了问题。</p><div>\n<video poster=\"/storage/image/20261030/175118_5a5b214bba4a.png\" controls=\"true\" width=\"auto\" height=\"auto\"><source src=\"/storage/video/20261030/175119_740fe0dca005.mp4\" type=\"video/mp4\"></source></video>\n</div><p>算力供给的持续宽松，会让 2027 年的竞争进一步向应用层倾斜。留给\"只做模型、不做场景\"的窗口期，已经不多了。</p>', '1', '1', '0', '12845', '0', '0', '0', '2026-10-28 09:30:00', '2026-10-28 09:30:00', '2026-10-30 19:53:08', NULL);
INSERT INTO `zsk_content` (`id`, `category_id`, `title`, `author`, `cover`, `tags`, `summary`, `seo_title`, `seo_keywords`, `seo_description`, `content`, `status`, `is_top`, `attachment_count`, `views`, `favorite_count`, `comment_count`, `sort`, `publish_time`, `create_time`, `update_time`, `delete_time`) VALUES ('2', '1', 'AI 制药提速：一款候选药物的研发周期到底能压缩多少', '苏黎', '/storage/image/20261030/175119_b85cc7418ff0.png', '人工智能,创新药,产业落地,医疗健康', '业界常说 AI 能把新药研发从十年压到三年。我们拆解了靶点发现、分子设计、临床前三个阶段，看看时间究竟省在哪里。', '', '', '', '<p>\"AI 让新药研发从十年缩短到三年\"是个流传很广的说法。这句话既不假，也严重误导——因为<strong>研发周期里真正耗时的部分，AI 目前还动不了</strong>。</p>\r\n<figure><img src=\"/storage/image/20261030/175119_b85cc7418ff0.png\" alt=\"配图\" /><figcaption>配图：smart-hospital</figcaption></figure>\r\n<h2>一、时间到底省在哪一段</h2>\r\n<p>一款新药从立项到上市，大致分为靶点发现、分子设计与优化、临床前研究、临床试验、审批五个阶段。其中临床试验通常占去总时长的 <strong>60% 以上</strong>，而这部分受限于受试者招募与伦理流程，几乎无法靠算法加速。</p>\r\n<p>AI 真正发挥作用的是前两段：</p>\r\n<ul>\r\n<li><strong>靶点发现</strong>：从 18–24 个月压缩到 6–9 个月，靠的是多组学数据的关联挖掘</li>\r\n<li><strong>分子设计</strong>：从 12–18 个月压缩到 3–6 个月，生成模型可以在数周内给出上万个可合成候选</li>\r\n<li><strong>临床前</strong>：毒性预测把部分动物实验前置为计算筛选，节省约 30% 时间</li>\r\n</ul>\r\n<h2>二、压缩的是时间，不是风险</h2>\r\n<blockquote><p>把候选分子推进临床的速度越快，失败暴露得也越早——这本身是好事，但它不会让整体成功率自动上升。</p></blockquote>\r\n<p>行业数据显示，AI 辅助发现的分子在 I 期临床的通过率确实高于历史均值，但进入 II/III 期后，差距迅速收敛。原因很直接：<em>早期筛选能解决的只是\"分子像不像药\"，解决不了\"人会不会应答\"</em>。</p>\r\n<h2>三、国内的真实进展</h2>\r\n<p>截至 2026 年三季度，国内已有十余条 AI 辅助发现的管线进入临床阶段，集中在肿瘤与自身免疫两大领域。其中进展最快的一条已进入 II 期，从立项到获批临床用了 <strong>21 个月</strong>，比同类传统管线快了大约一半。</p>\r\n<h2>四、冷静看待\"提速\"</h2>\r\n<p>把各阶段加总，AI 目前能压缩的其实是<strong>研发周期的前 30%</strong>——大约节省 2 到 3 年，而不是坊间传闻的\"十年变三年\"。这依然是可观的进步，但把它包装成颠覆，只会透支行业信誉。</p>', '1', '0', '0', '7621', '0', '0', '0', '2026-10-26 14:10:00', '2026-10-26 14:10:00', '2026-10-30 18:01:18', NULL);
INSERT INTO `zsk_content` (`id`, `category_id`, `title`, `author`, `cover`, `tags`, `summary`, `seo_title`, `seo_keywords`, `seo_description`, `content`, `status`, `is_top`, `attachment_count`, `views`, `favorite_count`, `comment_count`, `sort`, `publish_time`, `create_time`, `update_time`, `delete_time`) VALUES ('3', '2', '平台经济常态化监管下的三条新增长曲线', '周牧', '/storage/image/20261030/175119_c7d5662e4bdd.png', '平台经济,政策观察,数字化转型', '野蛮生长结束，平台公司开始把重心转向履约效率、产业带与出海。我们梳理了财报里能验证的三条曲线。', '', '', '', '<p>监管框架稳定之后，平台经济的估值逻辑发生了根本变化：<strong>从\"用户增速\"切换到\"单位经济模型\"</strong>。2026 年三季报里，这个转向已经能被数据验证。</p>\r\n<figure><img src=\"/storage/image/20261030/175119_c7d5662e4bdd.png\" alt=\"配图\" /><figcaption>配图：internet-city</figcaption></figure>\r\n<h2>曲线一：履约效率而不是流量规模</h2>\r\n<p>头部本地生活平台把补贴率从高峰期的 12% 降到 4% 左右，同时订单量并未下滑。支撑这一点的是调度算法的迭代——骑手单均配送时长同比下降 <strong>9%</strong>，等餐时间下降 14%。流量买不来的效率，算法可以。</p>\r\n<h2>曲线二：下沉到产业带</h2>\r\n<p>单纯做交易撮合的利润越来越薄，平台开始往供应链里走。典型做法是在产业带建产地仓、提供数字化工具，把\"帮商家卖货\"变成\"帮商家造货\"。</p>\r\n<ul>\r\n<li>某服装产业带的数字化打版，把新品上市周期从 45 天压到 15 天</li>\r\n<li>农产品产地仓让损耗率从 18% 降到 7%</li>\r\n<li>平台从抽佣模式转向服务费模式，客单价提升明显</li>\r\n</ul>\r\n<h2>曲线三：合规能力本身成为壁垒</h2>\r\n<blockquote><p>当所有玩家都必须遵守同一套规则时，谁把合规成本压得最低，谁就获得了实质性的成本优势。</p></blockquote>\r\n<p>数据出境、算法备案、消费者权益保护——这些事项在两年前被视为负担，现在成了<em>筛掉中小竞争者的门槛</em>。头部平台凭借法务与技术中台，把单笔合规成本摊薄到了对手难以跟随的水平。</p>\r\n<h2>仍需警惕的两点</h2>\r\n<p>其一是<strong>过度金融化</strong>：部分平台把账期变成变相的信贷业务，风险不在表内。其二是<strong>算法黑箱</strong>：当调度规则直接影响千万从业者的收入时，可解释性不该停留在自愿披露层面。</p>', '1', '0', '0', '5391', '0', '0', '0', '2026-10-24 10:00:00', '2026-10-24 10:00:00', '2026-10-30 18:01:18', NULL);
INSERT INTO `zsk_content` (`id`, `category_id`, `title`, `author`, `cover`, `tags`, `summary`, `seo_title`, `seo_keywords`, `seo_description`, `content`, `status`, `is_top`, `attachment_count`, `views`, `favorite_count`, `comment_count`, `sort`, `publish_time`, `create_time`, `update_time`, `delete_time`) VALUES ('4', '2', '卫星互联网加速组网，\"空天地一体\"还有多远', '郑霄', '/storage/image/20261030/175119_c7d5662e4bdd.png', '基础设施,产业落地,政策观察', '低轨星座进入批量发射期，但真正的瓶颈已经从\"造得出\"转向\"用得起\"。我们算了一笔用户侧的成本账。', '', '', '', '<p>低轨卫星星座在过去 18 个月完成了从\"技术验证\"到\"批量组网\"的跨越。<strong>但决定它能否普及的，不是发射次数，而是终端价格与资费</strong>。</p>\r\n<figure><img src=\"/storage/image/20261030/175119_c7d5662e4bdd.png\" alt=\"配图\" /><figcaption>配图：internet-city</figcaption></figure>\r\n<h2>一、组网进度超出预期</h2>\r\n<p>截至 2026 年三季度，国内两大低轨星座在轨卫星合计已超过 600 颗，完成了一期规划的七成。单箭发射成本较两年前下降约 <strong>35%</strong>，主要来自可回收技术与批量化生产。</p>\r\n<h2>二、瓶颈已经转移</h2>\r\n<p>产业链调研显示，当前真正的制约因素有三个，且都不在天上：</p>\r\n<table>\r\n<thead><tr><th>环节</th><th>现状</th><th>目标</th></tr></thead>\r\n<tbody>\r\n<tr><td>用户终端</td><td>相控阵天线约 8000 元</td><td>降到 2000 元以内</td></tr>\r\n<tr><td>月资费</td><td>约 300 元</td><td>100 元以内</td></tr>\r\n<tr><td>星间链路</td><td>部分在轨验证</td><td>全网贯通</td></tr>\r\n</tbody>\r\n</table>\r\n<h2>三、最先落地的不是消费市场</h2>\r\n<blockquote><p>卫星互联网的第一批规模化用户，大概率不在城市，而在地面网络到不了的地方。</p></blockquote>\r\n<p>三类场景的商业闭环已经跑通：</p>\r\n<ul>\r\n<li><strong>远洋与航空</strong>：单船年付 12 万元仍比现有方案便宜一半</li>\r\n<li><strong>应急通信</strong>：地质灾害发生时，地面基站平均恢复时间 72 小时，卫星终端可即时开通</li>\r\n<li><strong>能源与农业</strong>：油气管道、远牧区的传感器回传，单价敏感度低</li>\r\n</ul>\r\n<h2>四、\"空天地一体\"的时间表</h2>\r\n<p>业内较一致的判断是：<em>2027 年完成骨干组网，2028 年实现消费级终端普及，2030 年前后与地面 5G/6G 完成协议级融合</em>。真正的难点在最后一步——两套网络的切换时延要控制在毫秒级，这需要的不是卫星，而是统一的核心网标准。</p>', '0', '0', '0', '4310', '0', '0', '0', NULL, '2026-10-22 16:20:00', '2026-10-31 20:30:56', '2026-10-31 20:30:56');
INSERT INTO `zsk_content` (`id`, `category_id`, `title`, `author`, `cover`, `tags`, `summary`, `seo_title`, `seo_keywords`, `seo_description`, `content`, `status`, `is_top`, `attachment_count`, `views`, `favorite_count`, `comment_count`, `sort`, `publish_time`, `create_time`, `update_time`, `delete_time`) VALUES ('5', '3', '智慧医院建设进入深水区：从挂号到诊疗的全流程再造', '沈知微', '/storage/image/20261030/175119_b85cc7418ff0.png', '医疗健康,人工智能,数字化转型,数据安全', '挂号、缴费这些\"外围\"环节已经改造完毕，剩下的都是硬骨头：临床决策、院间协同、数据互通。', '', '', '', '<p>如果只统计\"手机上能办多少事\"，国内三甲医院的智慧化率已经超过 90%。但这个数字掩盖了一个事实：<strong>最容易改的都改完了，剩下的全在临床核心区</strong>。</p><figure><img src=\"/storage/image/20261030/175119_b85cc7418ff0.png\" alt=\"配图\"><figcaption>配图：smart-hospital</figcaption></figure><h2>一、外围环节已经饱和</h2><p>预约挂号、移动缴费、报告查询、智能导诊——这些面向患者的服务在过去五年基本完成了数字化，边际改善空间很小。某省会三甲医院的统计显示，线上渠道已经承担了 <strong>83%</strong> 的非诊疗事务。</p><h2>二、真正的战场在临床</h2><p>2026 年智慧医院建设的投入重心，正在向三个方向集中：</p><ul>\r\n<li><strong>临床决策支持</strong>：把指南与真实世界研究嵌进医生工作流，而不是做成另一个要登录的系统</li>\r\n<li><strong>影像与病理辅助</strong>：肺结节、糖网、宫颈细胞学的辅助判读已进入常规使用，敏感性普遍在 95% 以上</li>\r\n<li><strong>院间数据互通</strong>：检查检验结果互认，减少重复开单</li>\r\n</ul><blockquote><p>医生最缺的不是信息，而是\"在正确的时间、以不打断思路的方式\"拿到信息。</p></blockquote><h2>三、一个被低估的难点：互认</h2><p>检查检验结果互认推行多年，实际互认率仍不足 <strong>60%</strong>。障碍不在技术，而在责任——<em>下级医院的片子，上级医院敢不敢据此下诊断</em>？目前破题的做法是给互认项目加上质控标签，只有参与质控并通过的机构，其报告才被自动纳入互认池。</p><h2>四、AI 辅助诊断的边界</h2><table>\r\n<thead><tr><th>场景</th><th>AI 角色</th><th>责任归属</th></tr></thead>\r\n<tbody>\r\n<tr><td>影像初筛</td><td>标记可疑区域</td><td>医师</td></tr>\r\n<tr><td>病理计数</td><td>提供量化结果</td><td>医师复核</td></tr>\r\n<tr><td>风险预测</td><td>提示高危</td><td>医师判断</td></tr>\r\n</tbody>\r\n</table><p>行业共识正在形成：<strong>AI 不出具诊断结论</strong>。这条红线守住了，技术的渗透速度反而更快。</p><video src=\"/storage/video/20261030/175119_4b4a0e8890a1.mp4\" poster=\"/storage/image/20261030/175119_b85cc7418ff0.png\" controls preload=\"metadata\" style=\"width: 100%\"></video><h2>五、下一步看什么</h2><p>智慧医院的下一阶段，关键词是<em>连续性的全域管理</em>：从单次就诊扩展到院前筛查、院中治疗、院后随访的完整闭环。这需要的不仅是院内系统，还有与基层、医保、疾控的数据联动。</p>', '1', '0', '0', '15921', '0', '0', '0', '2026-10-27 08:40:00', '2026-10-27 08:40:00', '2026-10-30 19:41:07', NULL);
INSERT INTO `zsk_content` (`id`, `category_id`, `title`, `author`, `cover`, `tags`, `summary`, `seo_title`, `seo_keywords`, `seo_description`, `content`, `status`, `is_top`, `attachment_count`, `views`, `favorite_count`, `comment_count`, `sort`, `publish_time`, `create_time`, `update_time`, `delete_time`) VALUES ('6', '3', '县域医共体如何让优质医疗资源真正下沉', '沈知微', '/storage/image/20261030/175119_b85cc7418ff0.png', '医疗健康,基层治理,政策观察', '派专家下去容易，让病人留下来难。我们看了三个县域样本，发现决定成败的是利益分配机制而非技术水平。', '', '', '', '<p>\"让群众看病不出县\"提出多年，效果参差。派驻专家、远程会诊、设备捐赠都做了，但<strong>县域就诊率在一些地方不升反降</strong>。问题出在哪？</p>\r\n<figure><img src=\"/storage/image/20261030/175119_b85cc7418ff0.png\" alt=\"配图\" /><figcaption>配图：smart-hospital</figcaption></figure>\r\n<h2>一、专家下沉了，病人还是走了</h2>\r\n<p>某中部县医院 2025 年接收了省级医院 6 名常驻专家，全年三四级手术量增长 22%。但同期县域外转率只下降了 3 个百分点。访谈发现，患者顾虑的不是\"有没有专家\"，而是<em>\"万一出事，这里有没有抢救能力\"</em>——这指向的是整个支撑体系，而非单个医生。</p>\r\n<h2>二、决定成败的三件事</h2>\r\n<blockquote><p>医共体不是帮扶关系，而应该是利益共同体。只要县医院和乡镇卫生院还在各算各的账，资源就不可能真正流动。</p></blockquote>\r\n<ul>\r\n<li><strong>医保打包付费</strong>：把区域内人头医保总额交给医共体统筹，结余留用。这一条让\"让病人少生病\"从口号变成了收入</li>\r\n<li><strong>编制与薪酬统管</strong>：县管乡用，医生在体系内轮转不再涉及单位变更</li>\r\n<li><strong>检查检验中心化</strong>：乡镇采样、县级检测、结果互传，基层的诊断能力被整体抬升</li>\r\n</ul>\r\n<h2>三、一个可复制的样本</h2>\r\n<p>东部某县推行医保打包付费三年后，县域就诊率从 78% 升至 <strong>91%</strong>，医保基金首次出现结余。关键在于：医共体拿到了总额控制权后，主动把资源投向了慢病管理——因为<em>一个透析病人的年费用，够做一千例高血压规范管理</em>。</p>\r\n<h2>四、还没解开的结</h2>\r\n<p>信息化建设仍是短板。部分县域内，县医院与乡镇卫生院用的是两套互不兼容的系统，患者的连续性记录无法形成。此外，基层医生的能力提升需要周期，<strong>短期靠系统兜底，长期还得靠人</strong>。</p>', '1', '0', '0', '6180', '0', '0', '0', '2026-10-20 11:15:00', '2026-10-20 11:15:00', '2026-10-30 18:01:18', NULL);
INSERT INTO `zsk_content` (`id`, `category_id`, `title`, `author`, `cover`, `tags`, `summary`, `seo_title`, `seo_keywords`, `seo_description`, `content`, `status`, `is_top`, `attachment_count`, `views`, `favorite_count`, `comment_count`, `sort`, `publish_time`, `create_time`, `update_time`, `delete_time`) VALUES ('7', '4', '智慧养老试点观察：技术如何接住服务的\"最后一公里\"', '何蔓', '/storage/image/20261030/175119_24c66d28b985.png', '养老,基层治理,数字化转型', '智能手环、跌倒监测、一键呼叫——设备铺了不少，但真正被老人用起来的功能往往只有最朴素的那一两个。', '', '', '', '<p>智慧养老试点推进三年，一个反直觉的发现是：<strong>技术越复杂，使用率越低</strong>。真正被高频使用功能，往往是最简单的那一个。</p>\r\n<figure><img src=\"/storage/image/20261030/175119_24c66d28b985.png\" alt=\"配图\" /><figcaption>配图：elder-care</figcaption></figure>\r\n<h2>一、被用起来的是什么</h2>\r\n<p>对 12 个试点社区的回访显示，各类智能设备的月活差异极大：</p>\r\n<table>\r\n<thead><tr><th>功能</th><th>安装率</th><th>月活跃率</th></tr></thead>\r\n<tbody>\r\n<tr><td>一键呼叫</td><td>92%</td><td>61%</td></tr>\r\n<tr><td>跌倒监测</td><td>78%</td><td>34%</td></tr>\r\n<tr><td>健康数据上报</td><td>65%</td><td>11%</td></tr>\r\n<tr><td>智能音箱交互</td><td>58%</td><td>8%</td></tr>\r\n</tbody>\r\n</table>\r\n<h2>二、为什么复杂功能推不动</h2>\r\n<p>原因不是老人\"学不会\"，而是<em>这些功能没有接入真正的服务闭环</em>。健康数据上报后无人跟进，老人自然不再用；智能音箱答非所问，第二次就不会再开口。</p>\r\n<blockquote><p>设备只是入口，能不能接住，取决于后面有没有人、有没有流程、有没有响应时限。</p></blockquote>\r\n<h2>三、跑通的模式长什么样</h2>\r\n<p>三个留存率高的试点有一个共同点：<strong>设备告警直接派单到人</strong>。具体做法是——告警触发后 30 秒内进入社区服务中心工单池，15 分钟内必须有人电话确认，1 小时内上门。有了这个闭环，一键呼叫才从\"摆设\"变成了<em>真正的安全感</em>。</p>\r\n<h2>四、成本是绕不开的问题</h2>\r\n<ul>\r\n<li>硬件与平台：每户一次性投入约 1200 元</li>\r\n<li>服务人力：按 200 户配 1 名专职响应人员测算，年人力成本约 9 万元</li>\r\n<li>可持续来源：目前主要靠财政补贴，长效付费机制仍在探索</li>\r\n</ul>\r\n<h2>五、适老化的正确方向</h2>\r\n<p>行业正在从\"给老人装设备\"转向\"把现有服务做得更可达\"。大字版界面、语音代替打字、线下代办保留——<strong>这些看似不\"智慧\"的改进，实际使用率远高于任何新硬件</strong>。</p>', '1', '0', '0', '8940', '0', '0', '0', '2026-10-25 09:00:00', '2026-10-25 09:00:00', '2026-10-30 18:01:18', NULL);
INSERT INTO `zsk_content` (`id`, `category_id`, `title`, `author`, `cover`, `tags`, `summary`, `seo_title`, `seo_keywords`, `seo_description`, `content`, `status`, `is_top`, `attachment_count`, `views`, `favorite_count`, `comment_count`, `sort`, `publish_time`, `create_time`, `update_time`, `delete_time`) VALUES ('8', '4', '城市更新中的\"15分钟生活圈\"：从规划图走到日常烟火', '何蔓', '/storage/image/20261030/175119_24c66d28b985.png', '智慧城市,基层治理,政策观察', '补齐菜场、养老、托幼等设施并不难，难的是让它们在商业上可持续。我们对比了四种运营模式的存活率。', '', '', '', '<p>\"15分钟生活圈\"写进了几乎所有城市的更新规划。但把设施建起来只是开始，<strong>三年后还开着的才算数</strong>。</p>\r\n<figure><img src=\"/storage/image/20261030/175119_24c66d28b985.png\" alt=\"配图\" /><figcaption>配图：elder-care</figcaption></figure>\r\n<h2>一、建得快，活得难</h2>\r\n<p>某特大城市 2023–2025 年新建社区服务综合体 214 处，2026 年复查时，其中 37 处已变更用途或空置。空置的几乎全是<em>纯公益、无营收</em>的业态。</p>\r\n<h2>二、四种模式的存活情况</h2>\r\n<table>\r\n<thead><tr><th>运营模式</th><th>三年存活率</th><th>主要问题</th></tr></thead>\r\n<tbody>\r\n<tr><td>政府全额兜底</td><td>52%</td><td>财政一收紧就断供</td></tr>\r\n<tr><td>纯市场化招商</td><td>61%</td><td>业态向高毛利漂移</td></tr>\r\n<tr><td>低租换服务</td><td>88%</td><td>需要持续监管履约</td></tr>\r\n<tr><td>社区合作社</td><td>76%</td><td>缺乏专业运营能力</td></tr>\r\n</tbody>\r\n</table>\r\n<p>表现最好的是<strong>\"低租金换基本服务\"</strong>：运营方以低于市场三到五成的租金入驻，条件是必须提供平价早餐、老年助餐、普惠托育等指定服务。</p>\r\n<blockquote><p>公共服务不需要免费，只需要\"有保障地便宜\"。</p></blockquote>\r\n<h2>三、居民真正在意什么</h2>\r\n<p>问卷调查显示，居民对\"15分钟生活圈\"的诉求排序相当朴素：</p>\r\n<ul>\r\n<li>步行可达的菜市场或生鲜店（78%）</li>\r\n<li>社区诊所与常用药（71%）</li>\r\n<li>普惠托育（54%）</li>\r\n<li>老年助餐（49%）</li>\r\n<li>口袋公园与活动场地（43%）</li>\r\n</ul>\r\n<p>值得注意的是，<strong>书店、咖啡、共享空间这类\"网红\"业态的实际使用率不足 15%</strong>，但它们往往占据了最好的位置。</p>\r\n<h2>四、一个容易被忽略的维度</h2>\r\n<p>生活圈规划普遍按直线距离测算，但老年人实际通行受天桥、台阶、过街设施影响很大。把\"直线 800 米\"改成\"实际步行 10 分钟且无连续台阶\"，覆盖范围会缩小近三成——<em>这才是真实的 15 分钟</em>。</p>', '2', '0', '0', '4760', '0', '0', '0', '2026-10-18 15:30:00', '2026-10-18 15:30:00', '2026-10-31 20:31:01', NULL);
INSERT INTO `zsk_content` (`id`, `category_id`, `title`, `author`, `cover`, `tags`, `summary`, `seo_title`, `seo_keywords`, `seo_description`, `content`, `status`, `is_top`, `attachment_count`, `views`, `favorite_count`, `comment_count`, `sort`, `publish_time`, `create_time`, `update_time`, `delete_time`) VALUES ('9', '5', '数据要素市场化：从\"有数据\"到\"用数据\"的跨越', '骆航', '/storage/image/20261030/175119_8f56d1e578f0.png', '数据要素,数据安全,政策观察,数字化转型', '数据交易所挂牌量连年增长，但实际成交仍集中在少数几类。制约流通的不是意愿，而是定价与确权。', '', '', '', '<p>数据被列为生产要素已经六年。各地数据交易所累计挂牌产品数以万计，但<strong>真正形成稳定交易的，集中在金融风控、选址分析、供应链核验等少数几类</strong>。</p>\r\n<figure><img src=\"/storage/image/20261030/175119_8f56d1e578f0.png\" alt=\"配图\" /><figcaption>配图：digital-economy</figcaption></figure>\r\n<h2>一、挂牌多、成交少</h2>\r\n<p>某交易所 2026 年上半年挂牌数据产品 4200 余个，实际发生交易的不足 <strong>9%</strong>。深究原因，卡点不在\"想不想卖\"，而在三个基础问题没解决。</p>\r\n<h2>二、三个绕不开的卡点</h2>\r\n<ul>\r\n<li><strong>确权</strong>：同一条数据涉及采集方、加工方、原始主体，权益怎么切分？目前主要靠合同约定，缺乏统一规则</li>\r\n<li><strong>定价</strong>：数据价值高度依赖使用场景，同一份数据在 A 场景值百万，在 B 场景可能一文不值，传统定价模型失效</li>\r\n<li><strong>可复制性</strong>：数据一旦交付即可无限复制，\"卖出去\"等于\"失去控制\"，供给方天然谨慎</li>\r\n</ul>\r\n<blockquote><p>数据交易的实质不是买卖数据，而是买卖\"在特定约束下使用数据的许可\"。</p></blockquote>\r\n<h2>三、正在跑通的三条路径</h2>\r\n<p>实践中，绕开上述卡点的做法反而更有效：</p>\r\n<table>\r\n<thead><tr><th>路径</th><th>做法</th><th>典型场景</th></tr></thead>\r\n<tbody>\r\n<tr><td>可用不可见</td><td>数据不动、模型动，只返回结果</td><td>联合建模、风控</td></tr>\r\n<tr><td>数据信托</td><td>第三方受托管理，按授权分发收益</td><td>公共数据授权运营</td></tr>\r\n<tr><td>场内核验</td><td>不交付原文，只提供核验服务</td><td>身份、资质、征信</td></tr>\r\n</tbody>\r\n</table>\r\n<h2>四、公共数据开放的下一步</h2>\r\n<p>公共数据授权运营已在全国多地铺开。目前效果较好的做法是<em>分级分类</em>：无条件开放类直接公开，有条件开放类通过授权运营，涉敏类只提供核验接口。<strong>分级越清晰，市场主体越敢投入</strong>。</p>\r\n<h2>五、一个需要警惕的倾向</h2>\r\n<p>部分地区把\"数据交易额\"当作考核指标，催生了关联交易刷量——同一批数据在关联公司间反复\"交易\"。这类数字好看，但不产生任何真实价值，<em>应当以\"调用次数\"和\"衍生应用数\"替代\"交易额\"作为观测指标</em>。</p>', '1', '0', '0', '10251', '0', '0', '0', '2026-10-23 13:45:00', '2026-10-23 13:45:00', '2026-10-30 18:01:18', NULL);
INSERT INTO `zsk_content` (`id`, `category_id`, `title`, `author`, `cover`, `tags`, `summary`, `seo_title`, `seo_keywords`, `seo_description`, `content`, `status`, `is_top`, `attachment_count`, `views`, `favorite_count`, `comment_count`, `sort`, `publish_time`, `create_time`, `update_time`, `delete_time`) VALUES ('10', '6', '具身智能走向产线：人形机器人的第一份\"正式工作\"', '骆航', '/storage/image/20261030/175119_920dda487bd0.png', '人工智能,智能制造,机器人,产业落地', '从展会走向车间，人形机器人开始承担真实工序。我们记录了三个已上线岗位的实际表现与成本回收周期。', '', '', '', '<p>具身智能在 2026 年完成了关键一跃：<strong>从\"能演示\"到\"能顶岗\"</strong>。虽然离通用还很远，但在若干结构化岗位上，它的经济性已经成立。</p>\r\n<figure><img src=\"/storage/image/20261030/175119_920dda487bd0.png\" alt=\"配图\" /><figcaption>配图：ai-robot</figcaption></figure>\r\n<h2>一、真正上线的三类岗位</h2>\r\n<p>调研的 14 家试点工厂中，人形机器人连续运行超过三个月的岗位集中在三类：</p>\r\n<ul>\r\n<li><strong>总装线上下料</strong>：动作重复、节拍固定，替代的是最不愿意留人的岗位</li>\r\n<li><strong>质检搬运</strong>：需要跨工位移动，传统机械臂臂展不够</li>\r\n<li><strong>危险工位巡检</strong>：高温、粉尘、有害气体环境下的例行检查</li>\r\n</ul>\r\n<h2>二、实际表现数据</h2>\r\n<table>\r\n<thead><tr><th>指标</th><th>人工</th><th>机器人</th><th>差距</th></tr></thead>\r\n<tbody>\r\n<tr><td>单班产出</td><td>100%</td><td>82%</td><td>仍落后</td></tr>\r\n<tr><td>连续作业时长</td><td>8 小时</td><td>20 小时</td><td>明显优势</td></tr>\r\n<tr><td>失误率</td><td>1.2%</td><td>0.4%</td><td>更稳定</td></tr>\r\n<tr><td>综合成本</td><td>基准</td><td>0.68 倍</td><td>已具优势</td></tr>\r\n</tbody>\r\n</table>\r\n<p>结论很清楚：<em>单看效率，人仍占优；算上工时与稳定性，机器人已经领先</em>。</p>\r\n<blockquote><p>人形机器人的价值不在于比人做得快，而在于能在人不愿意做、做不了的时段和环境中稳定产出。</p></blockquote>\r\n<h2>三、成本回收周期</h2>\r\n<p>按单台 45 万元、年运维 4 万元、替代 1.5 个班次测算，静态回收期约 <strong>2.4 年</strong>。若设备寿命按 6 年计，全生命周期成本约为人工的六成。这个账在两年前还算不过来，现在开始转正。</p>\r\n<h2>四、技术上的真实瓶颈</h2>\r\n<p>厂商公开演示与车间实际表现之间，最大的落差在<strong>长尾场景</strong>：地面有油渍、零件摆放偏差几毫米、光照变化——这些在实验室里不会出现的情况，占据了实际停机时间的 <strong>70%</strong> 以上。</p>\r\n<h2>五、别高估短期，别低估长期</h2>\r\n<p>行业里存在两种极端预期。<em>认为两年内全面替代产线工人的，低估了长尾问题的难度；认为这只是展品的，则低估了成本曲线的下降速度</em>。更可能的路径是：2027 年前完成结构化岗位的规模渗透，2030 年后随着操作智能的突破，才开始进入非结构化场景。</p>', '1', '1', '0', '13772', '0', '2', '0', '2026-10-29 10:20:00', '2026-10-29 10:20:00', '2026-10-31 20:52:31', NULL);
INSERT INTO `zsk_content` (`id`, `category_id`, `title`, `author`, `cover`, `tags`, `summary`, `seo_title`, `seo_keywords`, `seo_description`, `content`, `status`, `is_top`, `attachment_count`, `views`, `favorite_count`, `comment_count`, `sort`, `publish_time`, `create_time`, `update_time`, `delete_time`) VALUES ('11', '1', '端侧大模型落地：手机厂商的算力与隐私权衡', '沈知远', '', '大模型,端侧AI', '把 7B 模型塞进手机，内存、功耗与个人数据不出端，三者很难同时满足。', '', '', '', '<p>端侧推理的最大约束不是算力峰值，而是内存带宽与散热。厂商普遍采用混合方案：意图识别、摘要改写这类轻量任务本地完成，复杂生成再上云。</p><p>隐私是端侧最强的卖点，但模型本身仍要从云端分发更新，权重与用户提示词的边界需要在产品层面讲清楚。</p>', '1', '0', '0', '191', '0', '0', '0', '2026-10-25 11:49:53', '2026-11-01 11:49:53', '2026-11-01 11:49:53', NULL);
INSERT INTO `zsk_content` (`id`, `category_id`, `title`, `author`, `cover`, `tags`, `summary`, `seo_title`, `seo_keywords`, `seo_description`, `content`, `status`, `is_top`, `attachment_count`, `views`, `favorite_count`, `comment_count`, `sort`, `publish_time`, `create_time`, `update_time`, `delete_time`) VALUES ('12', '2', 'Chiplet 走向主流：先进封装如何延续摩尔定律', '陆茸', '', '芯片,先进封装', '制程红利见顶后，把大芯片拆成小芯粒再用封装拼回去，成了性价比更高的路线。', '', '', '', '<p>Chiplet 的价值不在单颗性能，而在良率与复用：小面积芯粒良率更高，IO 与计算部分可以分别选用合适的制程。</p><p>难点从制造转向了互联标准与封装产能，UCIe 解决了接口，但 2.5D/3D 封装的产能与成本仍是瓶颈。</p>', '1', '0', '0', '666', '0', '0', '0', '2026-10-26 11:49:53', '2026-11-01 11:49:53', '2026-11-01 11:49:53', NULL);
INSERT INTO `zsk_content` (`id`, `category_id`, `title`, `author`, `cover`, `tags`, `summary`, `seo_title`, `seo_keywords`, `seo_description`, `content`, `status`, `is_top`, `attachment_count`, `views`, `favorite_count`, `comment_count`, `sort`, `publish_time`, `create_time`, `update_time`, `delete_time`) VALUES ('13', '3', '固态电池量产前夜：三条技术路线的成本账', '秦昭', '', '新能源,固态电池', '硫化物、氧化物、聚合物各有短板，中试线跑通不等于能装车。', '', '', '', '<p>硫化物离子电导率最高，但对水氧敏感，产线需要全干燥环境，固定资产投资陡增；氧化物稳定性好，界面阻抗是老问题。</p><p>眼下更现实的路线是半固态先行，用现有产线小幅改造换取能量密度与安全的改善。</p>', '1', '0', '0', '1704', '0', '0', '0', '2026-10-21 11:49:53', '2026-11-01 11:49:53', '2026-11-01 11:49:53', NULL);
INSERT INTO `zsk_content` (`id`, `category_id`, `title`, `author`, `cover`, `tags`, `summary`, `seo_title`, `seo_keywords`, `seo_description`, `content`, `status`, `is_top`, `attachment_count`, `views`, `favorite_count`, `comment_count`, `sort`, `publish_time`, `create_time`, `update_time`, `delete_time`) VALUES ('14', '4', 'GLP-1 之后：减重药物的下半场拼什么', '何嘉树', '', '生物医药,创新药', '从降糖到减重，适应症扩张之后，竞争转向产能、剂型与依从性。', '', '', '', '<p>多肽原料与灌装产能是当前最硬的约束，谁先解决供给，谁就能在医保谈判中占据主动。</p><p>口服剂型与更长给药周期是下一个分水岭，减重是长期用药场景，依从性直接决定真实世界的疗效数据。</p>', '1', '0', '0', '488', '0', '0', '0', '2026-10-26 11:49:53', '2026-11-01 11:49:53', '2026-11-01 11:49:53', NULL);
INSERT INTO `zsk_content` (`id`, `category_id`, `title`, `author`, `cover`, `tags`, `summary`, `seo_title`, `seo_keywords`, `seo_description`, `content`, `status`, `is_top`, `attachment_count`, `views`, `favorite_count`, `comment_count`, `sort`, `publish_time`, `create_time`, `update_time`, `delete_time`) VALUES ('15', '5', '6G 标准博弈：从速率指标到场景定义', '苏映', '', '通信,6G', '峰值速率不再是唯一叙事，通感一体与天地融合成了新的提案战场。', '', '', '', '<p>5G 商用暴露的问题不是速率不够，而是垂直行业的商业闭环没跑通，6G 的立项逻辑因此更强调场景。</p><p>通感一体化让基站兼具感知能力，在车路协同与低空经济里有明确需求，也带来了新的频谱与隐私讨论。</p>', '1', '0', '0', '2971', '0', '0', '0', '2026-10-31 11:49:53', '2026-11-01 11:49:54', '2026-11-01 11:49:54', NULL);
INSERT INTO `zsk_content` (`id`, `category_id`, `title`, `author`, `cover`, `tags`, `summary`, `seo_title`, `seo_keywords`, `seo_description`, `content`, `status`, `is_top`, `attachment_count`, `views`, `favorite_count`, `comment_count`, `sort`, `publish_time`, `create_time`, `update_time`, `delete_time`) VALUES ('16', '6', '自动驾驶数据闭环：影子模式还能走多远', '江维', '', '自动驾驶,数据集', '车队规模决定了数据上限，难例挖掘的效率决定了迭代速度。', '', '', '', '<p>影子模式的核心是低成本拿到\"人类怎么开\"的对照数据，但数据量增长到一定规模后，瓶颈变成了标注与仿真验证。</p><p>端到端模型让数据利用方式变了：不再只挑接管片段，而是整段轨迹都成为训练素材。</p>', '1', '0', '0', '1773', '0', '0', '0', '2026-10-28 11:49:54', '2026-11-01 11:49:54', '2026-11-01 11:49:54', NULL);
INSERT INTO `zsk_content` (`id`, `category_id`, `title`, `author`, `cover`, `tags`, `summary`, `seo_title`, `seo_keywords`, `seo_description`, `content`, `status`, `is_top`, `attachment_count`, `views`, `favorite_count`, `comment_count`, `sort`, `publish_time`, `create_time`, `update_time`, `delete_time`) VALUES ('17', '1', '液冷储能电站：安全标准与度电成本', '白鹿鸣', '', '储能,新能源', '热失控防护从电芯层级走到系统层级，液冷成为大容量电站的标配。', '', '', '', '<p>大容量电芯带来更高能量密度，也把散热与一致性问题放大，液冷把温差控制在更小范围，循环寿命随之改善。</p><p>真正决定收益的是度电成本，需要全生命周期去看：初始投资、衰减曲线、运维与残值一起算才准确。</p>', '1', '0', '0', '2766', '0', '0', '0', '2026-10-31 11:49:54', '2026-11-01 11:49:54', '2026-11-01 11:49:54', NULL);
INSERT INTO `zsk_content` (`id`, `category_id`, `title`, `author`, `cover`, `tags`, `summary`, `seo_title`, `seo_keywords`, `seo_description`, `content`, `status`, `is_top`, `attachment_count`, `views`, `favorite_count`, `comment_count`, `sort`, `publish_time`, `create_time`, `update_time`, `delete_time`) VALUES ('18', '2', '商业航天的复用竞赛：发射成本还能降多少', '温故', '', '商业航天,运载火箭', '一级回收已经常态化，下一个成本项是二级与整流罩的复用。', '', '', '', '<p>复用次数的增加并不线性降低成本，检修、翻新与检测占了大头，可靠性认证也需要时间。</p><p>更现实的路径是提高发射频次摊薄固定成本，星座组网带来的批量需求正好提供了这个条件。</p>', '1', '0', '0', '2878', '0', '0', '0', '2026-10-21 11:49:54', '2026-11-01 11:49:54', '2026-11-01 11:49:54', NULL);
INSERT INTO `zsk_content` (`id`, `category_id`, `title`, `author`, `cover`, `tags`, `summary`, `seo_title`, `seo_keywords`, `seo_description`, `content`, `status`, `is_top`, `attachment_count`, `views`, `favorite_count`, `comment_count`, `sort`, `publish_time`, `create_time`, `update_time`, `delete_time`) VALUES ('19', '3', '工业数字孪生：从可视化到可决策', '柳青禾', '', '数字孪生,智能制造', '大屏不是终点，孪生体的价值在于能反过来指导生产参数。', '', '', '', '<p>多数项目停在三维可视化阶段，因为机理模型与实时数据对不上，仿真结果无法用于决策。</p><p>可行做法是先做单台设备的孪生，把参数优化跑通，再逐步扩展到产线层级。</p>', '0', '0', '0', '3014', '0', '0', '0', NULL, '2026-11-01 11:49:54', '2026-11-02 09:27:41', '2026-11-02 09:27:41');
INSERT INTO `zsk_content` (`id`, `category_id`, `title`, `author`, `cover`, `tags`, `summary`, `seo_title`, `seo_keywords`, `seo_description`, `content`, `status`, `is_top`, `attachment_count`, `views`, `favorite_count`, `comment_count`, `sort`, `publish_time`, `create_time`, `update_time`, `delete_time`) VALUES ('20', '4', '开源大模型的商业化边界', '岳寒', '', '开源,大模型', '权重开放不等于能力开放，训练数据、算力与工具链仍是护城河。', '', '', '', '<p>开源模型拉低了应用门槛，但要把能力变成产品，还需要数据清洗、评测体系和推理优化这些工程积累。</p><p>对云厂商而言，开源更像获客手段，真正的收入来自托管推理与配套工具链。</p>', '0', '0', '0', '2221', '0', '0', '0', NULL, '2026-11-01 11:49:54', '2026-11-02 09:27:40', '2026-11-02 09:27:39');
INSERT INTO `zsk_content` (`id`, `category_id`, `title`, `author`, `cover`, `tags`, `summary`, `seo_title`, `seo_keywords`, `seo_description`, `content`, `status`, `is_top`, `attachment_count`, `views`, `favorite_count`, `comment_count`, `sort`, `publish_time`, `create_time`, `update_time`, `delete_time`) VALUES ('21', '1', '低空经济起飞前夜：eVTOL 的适航与空域两道关', '顾行舟', '', '低空经济,eVTOL', '载人飞行器要上天，先过适航审定，再谈空域协同，两道关都不快。', '', '', '', '<p>适航审定决定型号能否交付，专用条件要逐条谈，周期以年计；空域管控则要和城市空中交通管理平台对接。</p><p>低空飞行服务保障体系目前还在试点，起降点、通信导航监视的配套比飞行器本身更难落地。</p>', '1', '0', '0', '1416', '0', '0', '0', '2026-10-25 09:44:14', '2026-11-02 09:44:14', '2026-11-02 09:44:14', NULL);
INSERT INTO `zsk_content` (`id`, `category_id`, `title`, `author`, `cover`, `tags`, `summary`, `seo_title`, `seo_keywords`, `seo_description`, `content`, `status`, `is_top`, `attachment_count`, `views`, `favorite_count`, `comment_count`, `sort`, `publish_time`, `create_time`, `update_time`, `delete_time`) VALUES ('22', '2', '合成生物制造：从实验室菌株到吨级产线', '唐小满', '', '合成生物,生物制造', '菌株性能与发酵放大是两件事，吨级罐的传质和染菌控制才是门槛。', '', '', '', '<p>实验室里的产率数据放大了经常对不上，溶氧、传质、代谢流在吨级罐里完全是另一套逻辑。</p><p>真正拉开差距的是工艺工程团队与下游分离纯化能力，菌株只是入场券。</p>', '1', '0', '0', '2735', '0', '0', '0', '2026-10-27 09:44:14', '2026-11-02 09:44:14', '2026-11-02 09:44:14', NULL);
INSERT INTO `zsk_content` (`id`, `category_id`, `title`, `author`, `cover`, `tags`, `summary`, `seo_title`, `seo_keywords`, `seo_description`, `content`, `status`, `is_top`, `attachment_count`, `views`, `favorite_count`, `comment_count`, `sort`, `publish_time`, `create_time`, `update_time`, `delete_time`) VALUES ('23', '3', '算力网络调度：东数西算的\"最后一公里\"', '宋其', '', '算力网络,东数西算', '训练任务能西迁，推理任务仍要贴近用户，跨域调度卡在时延与成本上。', '', '', '', '<p>跨域调度依赖网络时延与带宽成本，非实时任务适合西迁，交互型业务搬不动。</p><p>调度平台的难点不在技术，而在计费与结算：算力跨省流动，账怎么算还没有统一答案。</p>', '1', '0', '0', '477', '0', '0', '0', '2026-10-22 09:44:14', '2026-11-02 09:44:14', '2026-11-02 09:44:14', NULL);
INSERT INTO `zsk_content` (`id`, `category_id`, `title`, `author`, `cover`, `tags`, `summary`, `seo_title`, `seo_keywords`, `seo_description`, `content`, `status`, `is_top`, `attachment_count`, `views`, `favorite_count`, `comment_count`, `sort`, `publish_time`, `create_time`, `update_time`, `delete_time`) VALUES ('24', '4', '智能座舱摈弃堆屏：交互范式回到驾驶本身', '闻笛', '', '智能座舱,汽车', '屏幕数量不再是卖点，语音与场景化服务的连贯性决定体验上限。', '', '', '', '<p>多屏堆叠带来的信息过载正在被反思，驾驶场景下最重要的是减少操作步骤。</p><p>座舱的竞争从硬件转向操作系统与生态，谁能把车控、导航、娱乐打通，谁就占先。</p>', '1', '0', '0', '1299', '0', '0', '0', '2026-10-25 09:44:14', '2026-11-02 09:44:14', '2026-11-02 09:44:14', NULL);
INSERT INTO `zsk_content` (`id`, `category_id`, `title`, `author`, `cover`, `tags`, `summary`, `seo_title`, `seo_keywords`, `seo_description`, `content`, `status`, `is_top`, `attachment_count`, `views`, `favorite_count`, `comment_count`, `sort`, `publish_time`, `create_time`, `update_time`, `delete_time`) VALUES ('25', '5', '氢能重卡商业化：加氢站密度决定生死', '骆一鸣', '', '氢能,商用车', '车辆成本在降，但加氢站建一座亏一座，网络密度不解决就上不了规模。', '', '', '', '<p>重卡路线固定、载重大，理论上最适合氢能，但加氢站的投资回收周期远长于充电站。</p><p>可行的破局点是沿干线走廊布站，靠车队规模锁定利用率，而不是先铺网络再等车。</p>', '1', '0', '0', '395', '0', '0', '0', '2026-10-28 09:44:14', '2026-11-02 09:44:14', '2026-11-02 09:44:14', NULL);
INSERT INTO `zsk_content` (`id`, `category_id`, `title`, `author`, `cover`, `tags`, `summary`, `seo_title`, `seo_keywords`, `seo_description`, `content`, `status`, `is_top`, `attachment_count`, `views`, `favorite_count`, `comment_count`, `sort`, `publish_time`, `create_time`, `update_time`, `delete_time`) VALUES ('26', '6', '半导体设备国产化：清洗先行，光刻仍在爬坡', '岑溪', '', '半导体设备,国产替代', '清洗、去胶、CMP 已能批量替代，光刻与量测仍是短板，替代是阶梯式的。', '', '', '', '<p>国产替代按难度递进：清洗、刻蚀、薄膜沉积推进较快，量测与光刻仍在验证阶段。</p><p>设备进厂只是第一步，工艺验证与良率爬坡需要与晶圆厂长期协同，周期以年计。</p>', '1', '0', '0', '3100', '0', '0', '0', '2026-10-21 09:44:14', '2026-11-02 09:44:14', '2026-11-02 09:44:14', NULL);
INSERT INTO `zsk_content` (`id`, `category_id`, `title`, `author`, `cover`, `tags`, `summary`, `seo_title`, `seo_keywords`, `seo_description`, `content`, `status`, `is_top`, `attachment_count`, `views`, `favorite_count`, `comment_count`, `sort`, `publish_time`, `create_time`, `update_time`, `delete_time`) VALUES ('27', '1', '跨境电商小包直邮：政策红利与合规成本', '钟离白', '', '跨境电商,供应链', '免税额度收紧后，小包的成本优势削弱，海外仓与合规申报成为必选项。', '', '', '', '<p>小包直邮靠的是免税额度与低申报成本，政策一收紧，价格优势立刻被侵蚀。</p><p>海外仓能缩短时效但压占资金，卖家要在周转率与履约体验之间重新算账。</p>', '1', '0', '0', '3139', '0', '0', '0', '2026-11-01 09:44:14', '2026-11-02 09:44:14', '2026-11-02 09:44:14', NULL);
INSERT INTO `zsk_content` (`id`, `category_id`, `title`, `author`, `cover`, `tags`, `summary`, `seo_title`, `seo_keywords`, `seo_description`, `content`, `status`, `is_top`, `attachment_count`, `views`, `favorite_count`, `comment_count`, `sort`, `publish_time`, `create_time`, `update_time`, `delete_time`) VALUES ('28', '2', '在轨服务：卫星延寿如何变成一门生意', '傅青', '', '在轨服务,商业航天', '延寿服务的客户是保险与运营商，定价取决于在轨资产价值与失效概率。', '', '', '', '<p>在轨服务的技术验证已有多例，商业化的关键是把\"延寿几年\"折算成可保的风险定价。</p><p>对接、捕获、加注每一步都有失败概率，保险产品不成熟之前，客户很难下决心付费。</p>', '1', '0', '0', '2904', '0', '0', '0', '2026-10-23 09:44:14', '2026-11-02 09:44:15', '2026-11-02 09:44:15', NULL);
INSERT INTO `zsk_content` (`id`, `category_id`, `title`, `author`, `cover`, `tags`, `summary`, `seo_title`, `seo_keywords`, `seo_description`, `content`, `status`, `is_top`, `attachment_count`, `views`, `favorite_count`, `comment_count`, `sort`, `publish_time`, `create_time`, `update_time`, `delete_time`) VALUES ('29', '3', '农业无人机：从打药工具到农情数据入口', '季白', '', '农业科技,无人机', '硬件利润薄，真正的价值在作业数据与农资渠道的复用。', '', '', '', '<p>植保无人机保有量已相当可观，单机作业价格战激烈，硬件本身很难赚钱。</p><p>作业轨迹、用药记录沉淀下来就是农情数据，配合农资经销能把一次性买卖变成持续服务。</p>', '0', '0', '0', '3150', '0', '0', '0', NULL, '2026-11-02 09:44:15', '2026-11-02 10:46:08', '2026-11-02 10:46:07');
INSERT INTO `zsk_content` (`id`, `category_id`, `title`, `author`, `cover`, `tags`, `summary`, `seo_title`, `seo_keywords`, `seo_description`, `content`, `status`, `is_top`, `attachment_count`, `views`, `favorite_count`, `comment_count`, `sort`, `publish_time`, `create_time`, `update_time`, `delete_time`) VALUES ('30', '4', '医疗影像 AI：三类证之后的定价难题', '阮清', '', '医疗AI,医疗器械', '拿证只是开始，医院采购的预算科目与付费方不明确，商业化仍在摸索。', '', '', '', '<p>三类证解决了合规问题，但医院采购要有预算科目，AI 软件该记在设备还是服务里，各地口径不一。</p><p>按例收费的模式在部分省份试点，能否进医保决定了这门生意的天花板。</p>', '0', '0', '0', '694', '0', '0', '0', NULL, '2026-11-02 09:44:15', '2026-11-02 10:46:05', '2026-11-02 10:46:04');

DROP TABLE IF EXISTS `zsk_content_stat`;
CREATE TABLE `zsk_content_stat` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT COMMENT '主键',
  `content_id` int(10) unsigned NOT NULL DEFAULT '0' COMMENT '内容ID',
  `date` date NOT NULL COMMENT '统计日期',
  `pv` int(10) unsigned NOT NULL DEFAULT '0' COMMENT '浏览量',
  `uv` int(10) unsigned NOT NULL DEFAULT '0' COMMENT '独立访客（当日 IP+UA 哈希去重）',
  `create_time` datetime DEFAULT NULL,
  `update_time` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_content_date` (`content_id`,`date`),
  KEY `idx_date` (`date`),
  KEY `idx_pv` (`pv`)
) ENGINE=InnoDB AUTO_INCREMENT=9 DEFAULT CHARSET=utf8mb4 COMMENT='内容日粒度统计表';

INSERT INTO `zsk_content_stat` (`id`, `content_id`, `date`, `pv`, `uv`, `create_time`, `update_time`) VALUES ('1', '1', '2026-10-31', '4', '0', '2026-10-31 13:29:12', '2026-10-31 17:35:05');
INSERT INTO `zsk_content_stat` (`id`, `content_id`, `date`, `pv`, `uv`, `create_time`, `update_time`) VALUES ('2', '10', '2026-10-31', '10', '0', '2026-10-31 13:55:29', '2026-10-31 20:52:33');
INSERT INTO `zsk_content_stat` (`id`, `content_id`, `date`, `pv`, `uv`, `create_time`, `update_time`) VALUES ('3', '3', '2026-10-31', '1', '0', '2026-10-31 17:35:11', '2026-10-31 17:35:11');
INSERT INTO `zsk_content_stat` (`id`, `content_id`, `date`, `pv`, `uv`, `create_time`, `update_time`) VALUES ('4', '5', '2026-10-31', '1', '0', '2026-10-31 17:35:13', '2026-10-31 17:35:13');
INSERT INTO `zsk_content_stat` (`id`, `content_id`, `date`, `pv`, `uv`, `create_time`, `update_time`) VALUES ('5', '2', '2026-10-31', '1', '0', '2026-10-31 17:35:22', '2026-10-31 17:35:22');
INSERT INTO `zsk_content_stat` (`id`, `content_id`, `date`, `pv`, `uv`, `create_time`, `update_time`) VALUES ('6', '9', '2026-10-31', '1', '0', '2026-10-31 20:52:04', '2026-10-31 20:52:04');
INSERT INTO `zsk_content_stat` (`id`, `content_id`, `date`, `pv`, `uv`, `create_time`, `update_time`) VALUES ('7', '10', '2026-11-02', '2', '0', '2026-11-02 09:28:17', '2026-11-02 17:40:40');
INSERT INTO `zsk_content_stat` (`id`, `content_id`, `date`, `pv`, `uv`, `create_time`, `update_time`) VALUES ('8', '1', '2026-11-02', '1', '0', '2026-11-02 09:31:56', '2026-11-02 09:31:56');

DROP TABLE IF EXISTS `zsk_content_tag`;
CREATE TABLE `zsk_content_tag` (
  `content_id` int(10) unsigned NOT NULL DEFAULT '0' COMMENT '内容ID',
  `tag_id` int(10) unsigned NOT NULL DEFAULT '0' COMMENT '标签ID',
  PRIMARY KEY (`content_id`,`tag_id`),
  KEY `idx_tag` (`tag_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='内容标签关联表';

INSERT INTO `zsk_content_tag` (`content_id`, `tag_id`) VALUES ('1', '3');
INSERT INTO `zsk_content_tag` (`content_id`, `tag_id`) VALUES ('2', '3');
INSERT INTO `zsk_content_tag` (`content_id`, `tag_id`) VALUES ('4', '3');
INSERT INTO `zsk_content_tag` (`content_id`, `tag_id`) VALUES ('10', '3');
INSERT INTO `zsk_content_tag` (`content_id`, `tag_id`) VALUES ('3', '8');
INSERT INTO `zsk_content_tag` (`content_id`, `tag_id`) VALUES ('4', '13');
INSERT INTO `zsk_content_tag` (`content_id`, `tag_id`) VALUES ('9', '26');
INSERT INTO `zsk_content_tag` (`content_id`, `tag_id`) VALUES ('10', '31');
INSERT INTO `zsk_content_tag` (`content_id`, `tag_id`) VALUES ('19', '31');
INSERT INTO `zsk_content_tag` (`content_id`, `tag_id`) VALUES ('1', '32');
INSERT INTO `zsk_content_tag` (`content_id`, `tag_id`) VALUES ('2', '32');
INSERT INTO `zsk_content_tag` (`content_id`, `tag_id`) VALUES ('5', '32');
INSERT INTO `zsk_content_tag` (`content_id`, `tag_id`) VALUES ('10', '32');
INSERT INTO `zsk_content_tag` (`content_id`, `tag_id`) VALUES ('1', '33');
INSERT INTO `zsk_content_tag` (`content_id`, `tag_id`) VALUES ('3', '33');
INSERT INTO `zsk_content_tag` (`content_id`, `tag_id`) VALUES ('5', '33');
INSERT INTO `zsk_content_tag` (`content_id`, `tag_id`) VALUES ('7', '33');
INSERT INTO `zsk_content_tag` (`content_id`, `tag_id`) VALUES ('9', '33');
INSERT INTO `zsk_content_tag` (`content_id`, `tag_id`) VALUES ('1', '34');
INSERT INTO `zsk_content_tag` (`content_id`, `tag_id`) VALUES ('2', '35');
INSERT INTO `zsk_content_tag` (`content_id`, `tag_id`) VALUES ('14', '35');
INSERT INTO `zsk_content_tag` (`content_id`, `tag_id`) VALUES ('2', '36');
INSERT INTO `zsk_content_tag` (`content_id`, `tag_id`) VALUES ('5', '36');
INSERT INTO `zsk_content_tag` (`content_id`, `tag_id`) VALUES ('6', '36');
INSERT INTO `zsk_content_tag` (`content_id`, `tag_id`) VALUES ('3', '37');
INSERT INTO `zsk_content_tag` (`content_id`, `tag_id`) VALUES ('4', '37');
INSERT INTO `zsk_content_tag` (`content_id`, `tag_id`) VALUES ('6', '37');
INSERT INTO `zsk_content_tag` (`content_id`, `tag_id`) VALUES ('8', '37');
INSERT INTO `zsk_content_tag` (`content_id`, `tag_id`) VALUES ('9', '37');
INSERT INTO `zsk_content_tag` (`content_id`, `tag_id`) VALUES ('5', '38');
INSERT INTO `zsk_content_tag` (`content_id`, `tag_id`) VALUES ('9', '38');
INSERT INTO `zsk_content_tag` (`content_id`, `tag_id`) VALUES ('6', '39');
INSERT INTO `zsk_content_tag` (`content_id`, `tag_id`) VALUES ('7', '39');
INSERT INTO `zsk_content_tag` (`content_id`, `tag_id`) VALUES ('8', '39');
INSERT INTO `zsk_content_tag` (`content_id`, `tag_id`) VALUES ('7', '40');
INSERT INTO `zsk_content_tag` (`content_id`, `tag_id`) VALUES ('8', '41');
INSERT INTO `zsk_content_tag` (`content_id`, `tag_id`) VALUES ('10', '42');
INSERT INTO `zsk_content_tag` (`content_id`, `tag_id`) VALUES ('11', '43');
INSERT INTO `zsk_content_tag` (`content_id`, `tag_id`) VALUES ('20', '43');
INSERT INTO `zsk_content_tag` (`content_id`, `tag_id`) VALUES ('11', '44');
INSERT INTO `zsk_content_tag` (`content_id`, `tag_id`) VALUES ('12', '45');
INSERT INTO `zsk_content_tag` (`content_id`, `tag_id`) VALUES ('12', '46');
INSERT INTO `zsk_content_tag` (`content_id`, `tag_id`) VALUES ('13', '47');
INSERT INTO `zsk_content_tag` (`content_id`, `tag_id`) VALUES ('17', '47');
INSERT INTO `zsk_content_tag` (`content_id`, `tag_id`) VALUES ('13', '48');
INSERT INTO `zsk_content_tag` (`content_id`, `tag_id`) VALUES ('14', '49');
INSERT INTO `zsk_content_tag` (`content_id`, `tag_id`) VALUES ('15', '50');
INSERT INTO `zsk_content_tag` (`content_id`, `tag_id`) VALUES ('15', '51');
INSERT INTO `zsk_content_tag` (`content_id`, `tag_id`) VALUES ('16', '52');
INSERT INTO `zsk_content_tag` (`content_id`, `tag_id`) VALUES ('16', '53');
INSERT INTO `zsk_content_tag` (`content_id`, `tag_id`) VALUES ('17', '54');
INSERT INTO `zsk_content_tag` (`content_id`, `tag_id`) VALUES ('18', '55');
INSERT INTO `zsk_content_tag` (`content_id`, `tag_id`) VALUES ('28', '55');
INSERT INTO `zsk_content_tag` (`content_id`, `tag_id`) VALUES ('18', '56');
INSERT INTO `zsk_content_tag` (`content_id`, `tag_id`) VALUES ('19', '57');
INSERT INTO `zsk_content_tag` (`content_id`, `tag_id`) VALUES ('20', '58');
INSERT INTO `zsk_content_tag` (`content_id`, `tag_id`) VALUES ('21', '59');
INSERT INTO `zsk_content_tag` (`content_id`, `tag_id`) VALUES ('21', '60');
INSERT INTO `zsk_content_tag` (`content_id`, `tag_id`) VALUES ('22', '61');
INSERT INTO `zsk_content_tag` (`content_id`, `tag_id`) VALUES ('22', '62');
INSERT INTO `zsk_content_tag` (`content_id`, `tag_id`) VALUES ('23', '63');
INSERT INTO `zsk_content_tag` (`content_id`, `tag_id`) VALUES ('23', '64');
INSERT INTO `zsk_content_tag` (`content_id`, `tag_id`) VALUES ('24', '65');
INSERT INTO `zsk_content_tag` (`content_id`, `tag_id`) VALUES ('24', '66');
INSERT INTO `zsk_content_tag` (`content_id`, `tag_id`) VALUES ('25', '67');
INSERT INTO `zsk_content_tag` (`content_id`, `tag_id`) VALUES ('25', '68');
INSERT INTO `zsk_content_tag` (`content_id`, `tag_id`) VALUES ('26', '69');
INSERT INTO `zsk_content_tag` (`content_id`, `tag_id`) VALUES ('26', '70');
INSERT INTO `zsk_content_tag` (`content_id`, `tag_id`) VALUES ('27', '71');
INSERT INTO `zsk_content_tag` (`content_id`, `tag_id`) VALUES ('27', '72');
INSERT INTO `zsk_content_tag` (`content_id`, `tag_id`) VALUES ('28', '73');
INSERT INTO `zsk_content_tag` (`content_id`, `tag_id`) VALUES ('29', '74');
INSERT INTO `zsk_content_tag` (`content_id`, `tag_id`) VALUES ('29', '75');
INSERT INTO `zsk_content_tag` (`content_id`, `tag_id`) VALUES ('30', '76');
INSERT INTO `zsk_content_tag` (`content_id`, `tag_id`) VALUES ('30', '77');

DROP TABLE IF EXISTS `zsk_export_task`;
CREATE TABLE `zsk_export_task` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT COMMENT '任务ID',
  `user_id` int(10) unsigned NOT NULL DEFAULT '0' COMMENT '发起人管理员ID',
  `type` varchar(64) NOT NULL DEFAULT '' COMMENT '导出类型',
  `params` text COMMENT '导出筛选参数JSON',
  `filename` varchar(255) NOT NULL DEFAULT '' COMMENT '下载文件名',
  `file_path` varchar(500) NOT NULL DEFAULT '' COMMENT '生成文件路径',
  `status` tinyint(2) NOT NULL DEFAULT '0' COMMENT '0等待 1生成中 2成功 3失败',
  `total` int(10) unsigned NOT NULL DEFAULT '0' COMMENT '总记录数',
  `processed` int(10) unsigned NOT NULL DEFAULT '0' COMMENT '已处理记录数',
  `percent` tinyint(3) unsigned NOT NULL DEFAULT '0' COMMENT '进度百分比',
  `error` varchar(500) NOT NULL DEFAULT '' COMMENT '失败原因',
  `processing_until` datetime DEFAULT NULL COMMENT '分片处理租约到期时间，NULL 表示未占用',
  `download_token` varchar(64) NOT NULL DEFAULT '' COMMENT '短 TTL 下载票据（bin2hex random_bytes）',
  `download_token_expire` datetime DEFAULT NULL COMMENT '下载票据过期时间',
  `create_time` datetime DEFAULT NULL COMMENT '创建时间',
  `update_time` datetime DEFAULT NULL COMMENT '更新时间',
  `finish_time` datetime DEFAULT NULL COMMENT '完成时间',
  PRIMARY KEY (`id`),
  KEY `idx_user` (`user_id`),
  KEY `idx_status` (`status`),
  KEY `idx_create` (`create_time`)
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COMMENT='异步导出任务';

INSERT INTO `zsk_export_task` (`id`, `user_id`, `type`, `params`, `filename`, `file_path`, `status`, `total`, `processed`, `percent`, `error`, `processing_until`, `download_token`, `download_token_expire`, `create_time`, `update_time`, `finish_time`) VALUES ('1', '1', 'fitness_store_list', '[]', 'test.csv', 'E:\\M\\zsk\\runtime\\export\\task_1.csv', '2', '0', '0', '100', '', NULL, '', NULL, '2026-12-07 11:42:03', '2026-12-07 11:42:03', '2026-12-07 11:42:03');
INSERT INTO `zsk_export_task` (`id`, `user_id`, `type`, `params`, `filename`, `file_path`, `status`, `total`, `processed`, `percent`, `error`, `processing_until`, `download_token`, `download_token_expire`, `create_time`, `update_time`, `finish_time`) VALUES ('2', '1', 'content_csv', '[]', 'content.csv', 'E:\\M\\zsk\\runtime\\export\\task_2.csv', '2', '25', '25', '100', '', NULL, '', NULL, '2026-12-07 11:42:26', '2026-12-07 11:42:27', '2026-12-07 11:42:27');

DROP TABLE IF EXISTS `zsk_fitness_booking`;
CREATE TABLE `zsk_fitness_booking` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT COMMENT '主键',
  `coach_id` int(10) unsigned NOT NULL DEFAULT '0' COMMENT '教练ID',
  `member_id` int(10) unsigned NOT NULL DEFAULT '0' COMMENT '会员ID',
  `course_id` int(10) unsigned NOT NULL DEFAULT '0' COMMENT '课程类型ID（快照）',
  `performance_id` int(10) unsigned NOT NULL DEFAULT '0' COMMENT '绑定绩效记录ID（冲销占用判断）',
  `course_name` varchar(100) NOT NULL DEFAULT '' COMMENT '课程名称快照',
  `start_time` datetime NOT NULL DEFAULT '2026-01-01 00:00:00' COMMENT '预约开始时间（年月日 时分，秒固定为00）',
  `end_time` datetime NOT NULL DEFAULT '2026-01-01 01:00:00' COMMENT '预约结束时间（年月日 时分，秒固定为00）',
  `remark` varchar(255) NOT NULL DEFAULT '' COMMENT '备注',
  `create_time` datetime(6) DEFAULT NULL,
  `update_time` datetime(6) DEFAULT NULL,
  `delete_time` datetime(6) DEFAULT NULL COMMENT '取消时间，NULL=有效预约',
  PRIMARY KEY (`id`),
  KEY `idx_coach` (`coach_id`),
  KEY `idx_member` (`member_id`),
  KEY `idx_coach_time` (`coach_id`,`start_time`,`end_time`),
  KEY `idx_time` (`start_time`),
  KEY `idx_performance_id` (`performance_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='全民健身-预约课程记录';

DROP TABLE IF EXISTS `zsk_fitness_coach`;
CREATE TABLE `zsk_fitness_coach` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT COMMENT '主键',
  `user_id` int(10) unsigned NOT NULL DEFAULT '0' COMMENT '关联 zsk_user.id（前台登录账号）',
  `name` varchar(50) NOT NULL DEFAULT '' COMMENT '教练姓名',
  `mobile` varchar(20) NOT NULL DEFAULT '' COMMENT '档案手机号（可编辑，不回写 zsk_user）',
  `avatar` varchar(255) NOT NULL DEFAULT '' COMMENT '头像URL',
  `birth_date` date DEFAULT NULL COMMENT '出生日期',
  `bio` varchar(1000) NOT NULL DEFAULT '' COMMENT '个人介绍',
  `certificates` text COMMENT '证书照片URL列表（JSON数组）',
  `store_id` int(10) unsigned NOT NULL DEFAULT '0' COMMENT '绑定门店ID',
  `status` tinyint(1) NOT NULL DEFAULT '1' COMMENT '状态 1在职 2离职',
  `leave_time` datetime DEFAULT NULL COMMENT '离职时间',
  `create_time` datetime DEFAULT NULL,
  `update_time` datetime DEFAULT NULL,
  `delete_time` datetime DEFAULT NULL COMMENT '软删除时间',
  `mobile_key` varchar(20) GENERATED ALWAYS AS (if((`mobile` <> ''),`mobile`,NULL)) STORED COMMENT '档案手机号唯一键',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_user` (`user_id`),
  UNIQUE KEY `uk_mobile_key` (`mobile_key`),
  KEY `idx_store` (`store_id`),
  KEY `idx_status` (`status`),
  KEY `idx_name` (`name`),
  KEY `idx_delete` (`delete_time`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='全民健身-教练表';

DROP TABLE IF EXISTS `zsk_fitness_course_type`;
CREATE TABLE `zsk_fitness_course_type` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT COMMENT '主键',
  `store_id` int(10) unsigned NOT NULL DEFAULT '0' COMMENT '所属门店ID',
  `name` varchar(100) NOT NULL DEFAULT '' COMMENT '课程名称（课程类型）',
  `sort` int(11) NOT NULL DEFAULT '0' COMMENT '排序，越大越靠前',
  `create_time` datetime DEFAULT NULL,
  `update_time` datetime DEFAULT NULL,
  `delete_time` datetime DEFAULT NULL COMMENT '软删除时间',
  `active_name_key` varchar(150) GENERATED ALWAYS AS (if(isnull(`delete_time`),concat(cast(`store_id` as char charset utf8mb4),cast(0x3a as char charset utf8mb4),`name`),NULL)) STORED COMMENT '启用课程唯一键',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_active_name` (`active_name_key`),
  KEY `idx_store` (`store_id`,`sort`),
  KEY `idx_delete` (`delete_time`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='全民健身-门店课程类型';

DROP TABLE IF EXISTS `zsk_fitness_enterprise`;
CREATE TABLE `zsk_fitness_enterprise` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT COMMENT '主键',
  `name` varchar(100) NOT NULL DEFAULT '' COMMENT '企业名称',
  `intro` varchar(1000) NOT NULL DEFAULT '' COMMENT '企业介绍',
  `guild_name` varchar(100) NOT NULL DEFAULT '' COMMENT '公会名称',
  `guild_intro` varchar(1000) NOT NULL DEFAULT '' COMMENT '公会介绍',
  `store_id` int(10) unsigned NOT NULL DEFAULT '0' COMMENT '绑定门店ID（新增时必填）',
  `create_time` datetime DEFAULT NULL,
  `update_time` datetime DEFAULT NULL,
  `delete_time` datetime DEFAULT NULL COMMENT '软删除时间',
  PRIMARY KEY (`id`),
  KEY `idx_store` (`store_id`),
  KEY `idx_name` (`name`),
  KEY `idx_delete` (`delete_time`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='全民健身-企业表';

DROP TABLE IF EXISTS `zsk_fitness_lesson_consume`;
CREATE TABLE `zsk_fitness_lesson_consume` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT COMMENT '主键',
  `member_id` int(10) unsigned NOT NULL DEFAULT '0' COMMENT '会员ID',
  `booking_id` int(10) unsigned DEFAULT NULL COMMENT '关联预约ID，NULL=旧手工消课记录',
  `course_id` int(10) unsigned NOT NULL DEFAULT '0' COMMENT '课程类型ID（来自预约快照）',
  `performance_id` int(10) unsigned NOT NULL DEFAULT '0' COMMENT '绑定绩效记录ID（来自预约）',
  `course_name` varchar(100) NOT NULL DEFAULT '' COMMENT '课程名称快照',
  `store_id` int(10) unsigned NOT NULL DEFAULT '0' COMMENT '消课时会员绑定门店ID（已上课时归属快照）',
  `consume_date` datetime DEFAULT NULL COMMENT '上课日期时间（精确到秒）',
  `lessons` int(10) NOT NULL DEFAULT '0' COMMENT '本次消耗课时次数',
  `remark` varchar(255) NOT NULL DEFAULT '' COMMENT '备注',
  `create_time` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_booking` (`booking_id`),
  KEY `idx_member` (`member_id`),
  KEY `idx_store` (`store_id`),
  KEY `idx_date` (`consume_date`),
  KEY `idx_performance_id` (`performance_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='全民健身-消课记录';

DROP TABLE IF EXISTS `zsk_fitness_member`;
CREATE TABLE `zsk_fitness_member` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT COMMENT '主键',
  `user_id` int(10) unsigned NOT NULL DEFAULT '0' COMMENT '关联 zsk_user.id（前台登录账号）',
  `name` varchar(50) NOT NULL DEFAULT '' COMMENT '会员姓名',
  `mobile` varchar(20) NOT NULL DEFAULT '' COMMENT '档案手机号（可编辑，不回写 zsk_user）',
  `avatar` varchar(255) NOT NULL DEFAULT '' COMMENT '头像URL',
  `birth_date` date DEFAULT NULL COMMENT '出生日期',
  `bio` varchar(1000) NOT NULL DEFAULT '' COMMENT '个人介绍',
  `store_id` int(10) unsigned NOT NULL DEFAULT '0' COMMENT '绑定门店ID',
  `enterprise_id` int(10) unsigned NOT NULL DEFAULT '0' COMMENT '绑定企业ID，0为未绑定',
  `coach_id` int(10) unsigned NOT NULL DEFAULT '0' COMMENT '绑定教练ID，0为未绑定',
  `lesson_balance` int(10) NOT NULL DEFAULT '0' COMMENT '课时余额（按次数计，可为负仅由冲销产生）',
  `create_time` datetime DEFAULT NULL,
  `update_time` datetime DEFAULT NULL,
  `delete_time` datetime DEFAULT NULL COMMENT '软删除时间',
  `mobile_key` varchar(20) GENERATED ALWAYS AS (if((`mobile` <> ''),`mobile`,NULL)) STORED COMMENT '档案手机号唯一键',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_user` (`user_id`),
  UNIQUE KEY `uk_mobile_key` (`mobile_key`),
  KEY `idx_store` (`store_id`),
  KEY `idx_enterprise` (`enterprise_id`),
  KEY `idx_coach` (`coach_id`),
  KEY `idx_name` (`name`),
  KEY `idx_delete` (`delete_time`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='全民健身-会员（学员）表';

DROP TABLE IF EXISTS `zsk_fitness_member_card`;
CREATE TABLE `zsk_fitness_member_card` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT COMMENT '主键',
  `member_id` int(10) unsigned NOT NULL DEFAULT '0' COMMENT '会员ID',
  `store_id` int(10) unsigned NOT NULL DEFAULT '0' COMMENT '办理时学员绑定门店ID（业绩归属快照）',
  `card_date` datetime DEFAULT NULL COMMENT '选择日期（精确到秒，业绩归属日期）',
  `start_date` date DEFAULT NULL COMMENT '有效期开始日期',
  `end_date` date DEFAULT NULL COMMENT '有效期结束日期',
  `amount` decimal(12,2) NOT NULL DEFAULT '0.00' COMMENT '办卡金额（负数为冲销记录）',
  `reverse_of` int(10) unsigned NOT NULL DEFAULT '0' COMMENT '冲销的原记录ID，0为正常记录',
  `create_time` datetime DEFAULT NULL COMMENT '实际录入时间',
  `reverse_key` int(10) unsigned GENERATED ALWAYS AS (if((`reverse_of` > 0),`reverse_of`,NULL)) STORED COMMENT '冲销关系唯一键（重复冲销为NULL）',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_reverse_key` (`reverse_key`),
  KEY `idx_member` (`member_id`),
  KEY `idx_store_date` (`store_id`,`card_date`),
  KEY `idx_reverse` (`reverse_of`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='全民健身-会员卡记录（业绩流水只读）';

DROP TABLE IF EXISTS `zsk_fitness_member_coach`;
CREATE TABLE `zsk_fitness_member_coach` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT COMMENT '主键',
  `member_id` int(10) unsigned NOT NULL DEFAULT '0' COMMENT '会员（学员）ID',
  `coach_id` int(10) unsigned NOT NULL DEFAULT '0' COMMENT '教练ID',
  `create_time` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_member_coach` (`member_id`,`coach_id`),
  KEY `idx_coach` (`coach_id`),
  KEY `idx_member` (`member_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='全民健身-教练学员关联（一个学员可绑定多个教练）';

DROP TABLE IF EXISTS `zsk_fitness_performance`;
CREATE TABLE `zsk_fitness_performance` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT COMMENT '主键',
  `coach_id` int(10) unsigned NOT NULL DEFAULT '0' COMMENT '教练ID',
  `member_id` int(10) unsigned NOT NULL DEFAULT '0' COMMENT '学员ID（单选，必须为该教练名下已绑定学员）',
  `store_id` int(10) unsigned NOT NULL DEFAULT '0' COMMENT '记录时教练绑定门店ID（业绩归属快照）',
  `course_id` int(10) unsigned NOT NULL DEFAULT '0' COMMENT '课程类型ID（快照）',
  `course_name` varchar(100) NOT NULL DEFAULT '' COMMENT '课程名称快照',
  `perf_date` datetime DEFAULT NULL COMMENT '选择日期（精确到秒，业绩归属日期）',
  `amount` decimal(12,2) NOT NULL DEFAULT '0.00' COMMENT '卖课金额（负数为冲销记录）',
  `lessons` int(10) NOT NULL DEFAULT '0' COMMENT '给该学员增加的课时次数（负数为冲销记录）',
  `reverse_of` int(10) unsigned NOT NULL DEFAULT '0' COMMENT '冲销的原记录ID，0为正常记录',
  `create_time` datetime DEFAULT NULL COMMENT '实际录入时间',
  `reverse_key` int(10) unsigned GENERATED ALWAYS AS (if((`reverse_of` > 0),`reverse_of`,NULL)) STORED COMMENT '冲销关系唯一键（重复冲销为NULL）',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_reverse_key` (`reverse_key`),
  KEY `idx_coach` (`coach_id`),
  KEY `idx_member` (`member_id`),
  KEY `idx_store_date` (`store_id`,`perf_date`),
  KEY `idx_reverse` (`reverse_of`),
  KEY `idx_member_coach_course` (`member_id`,`coach_id`,`course_id`,`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='全民健身-教练绩效记录（业绩流水只读）';

DROP TABLE IF EXISTS `zsk_fitness_store`;
CREATE TABLE `zsk_fitness_store` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT COMMENT '主键',
  `name` varchar(100) NOT NULL DEFAULT '' COMMENT '门店名称',
  `address` varchar(255) NOT NULL DEFAULT '' COMMENT '门店地址',
  `status` tinyint(1) NOT NULL DEFAULT '1' COMMENT '状态 1启用 0停用',
  `sort` int(11) NOT NULL DEFAULT '0' COMMENT '排序，越大越靠前',
  `create_time` datetime DEFAULT NULL,
  `update_time` datetime DEFAULT NULL,
  `delete_time` datetime DEFAULT NULL COMMENT '软删除时间',
  PRIMARY KEY (`id`),
  KEY `idx_status` (`status`),
  KEY `idx_delete` (`delete_time`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='全民健身-门店表';

DROP TABLE IF EXISTS `zsk_open_app`;
CREATE TABLE `zsk_open_app` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT COMMENT '主键',
  `name` varchar(50) NOT NULL DEFAULT '' COMMENT '应用名称',
  `app_key` varchar(32) NOT NULL DEFAULT '' COMMENT '应用标识',
  `app_secret` varchar(64) NOT NULL DEFAULT '' COMMENT '应用密钥（签名用）',
  `allow_paths` varchar(500) NOT NULL DEFAULT '*' COMMENT '允许访问的路径，* 表示全部',
  `qps` int(10) unsigned NOT NULL DEFAULT '10' COMMENT '每秒请求上限',
  `status` tinyint(1) NOT NULL DEFAULT '1' COMMENT '状态 1启用 0禁用',
  `last_used_time` datetime DEFAULT NULL COMMENT '最近调用时间',
  `create_time` datetime DEFAULT NULL,
  `update_time` datetime DEFAULT NULL,
  `delete_time` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_app_key` (`app_key`),
  KEY `idx_status` (`status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='开放应用表';

DROP TABLE IF EXISTS `zsk_operation_log`;
CREATE TABLE `zsk_operation_log` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT COMMENT '主键',
  `admin_id` int(10) unsigned NOT NULL DEFAULT '0' COMMENT '管理员ID',
  `admin_name` varchar(50) NOT NULL DEFAULT '' COMMENT '管理员名称',
  `module` varchar(30) NOT NULL DEFAULT '' COMMENT '模块',
  `action` varchar(50) NOT NULL DEFAULT '' COMMENT '动作',
  `description` varchar(255) NOT NULL DEFAULT '' COMMENT '描述',
  `ip` varchar(45) NOT NULL DEFAULT '' COMMENT 'IP',
  `create_time` datetime DEFAULT NULL COMMENT '创建时间',
  PRIMARY KEY (`id`),
  KEY `idx_admin` (`admin_id`),
  KEY `idx_create` (`create_time`)
) ENGINE=InnoDB AUTO_INCREMENT=1512 DEFAULT CHARSET=utf8mb4 COMMENT='操作日志表';

INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1', '1', '超级管理员', 'system', 'init', '系统初始化完成', '127.0.0.1', '2026-10-22 09:00:51');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('2', '1', '超级管理员', 'content', 'publish', '发布内容：ThinkPHP 8 全新特性解析', '127.0.0.1', '2026-10-22 09:00:51');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('3', '2', '内容编辑', 'content', 'create', '创建内容：MySQL 索引优化实战（草稿）', '127.0.0.1', '2026-10-27 09:00:51');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('4', '1', '超级管理员', 'category', 'create', '创建分类：帮助文档', '127.0.0.1', '2026-10-25 09:00:51');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('5', '1', '超级管理员', 'auth', 'login', '账号 admin 登录成功', '127.0.0.1', '2026-10-28 09:30:32');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('6', '1', '超级管理员', 'auth', 'login', '账号 admin 登录成功', '127.0.0.1', '2026-10-28 09:30:47');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('7', '1', '超级管理员', 'auth', 'login', '账号 admin 登录成功', '127.0.0.1', '2026-10-28 09:30:57');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('8', '1', '超级管理员', 'auth', 'login', '账号 admin 登录成功', '127.0.0.1', '2026-10-28 09:31:14');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('9', '1', '超级管理员', 'auth', 'login', '账号 admin 登录成功', '127.0.0.1', '2026-10-28 09:31:25');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('10', '1', '超级管理员', 'auth', 'login', '账号 admin 登录成功', '127.0.0.1', '2026-10-28 09:33:18');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('11', '1', '超级管理员', 'content', 'create', '新增内容：接口自动化测试内容', '127.0.0.1', '2026-10-28 09:33:18');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('12', '1', '超级管理员', 'content', 'update', '编辑内容：接口自动化测试内容（已编辑）', '127.0.0.1', '2026-10-28 09:33:18');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('13', '1', '超级管理员', 'content', 'delete', '删除内容：接口自动化测试内容（已编辑）', '127.0.0.1', '2026-10-28 09:33:18');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('14', '1', '超级管理员', 'category', 'create', '新增分类：测试分类', '127.0.0.1', '2026-10-28 09:33:18');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('15', '1', '超级管理员', 'category', 'update', '编辑分类：测试分类（改）', '127.0.0.1', '2026-10-28 09:33:18');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('16', '1', '超级管理员', 'category', 'delete', '删除分类：测试分类（改）', '127.0.0.1', '2026-10-28 09:33:18');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('17', '1', '超级管理员', 'auth', 'logout', '退出登录', '127.0.0.1', '2026-10-28 09:33:18');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('18', '1', '超级管理员', 'auth', 'login', '账号 admin 登录成功', '127.0.0.1', '2026-10-28 09:33:46');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('19', '1', '超级管理员', 'content', 'create', '新增内容：接口自动化测试内容', '127.0.0.1', '2026-10-28 09:33:46');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('20', '1', '超级管理员', 'content', 'update', '编辑内容：接口自动化测试内容（已编辑）', '127.0.0.1', '2026-10-28 09:33:46');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('21', '1', '超级管理员', 'content', 'status', '将内容「接口自动化测试内容（已编辑）」设为已下架', '127.0.0.1', '2026-10-28 09:33:46');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('22', '1', '超级管理员', 'content', 'top', '置顶内容：接口自动化测试内容（已编辑）', '127.0.0.1', '2026-10-28 09:33:46');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('23', '1', '超级管理员', 'content', 'delete', '删除内容：接口自动化测试内容（已编辑）', '127.0.0.1', '2026-10-28 09:33:46');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('24', '1', '超级管理员', 'category', 'create', '新增分类：测试分类', '127.0.0.1', '2026-10-28 09:33:46');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('25', '1', '超级管理员', 'category', 'update', '编辑分类：测试分类（改）', '127.0.0.1', '2026-10-28 09:33:46');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('26', '1', '超级管理员', 'category', 'delete', '删除分类：测试分类（改）', '127.0.0.1', '2026-10-28 09:33:46');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('27', '1', '超级管理员', 'auth', 'logout', '退出登录', '127.0.0.1', '2026-10-28 09:33:46');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('28', '1', '超级管理员', 'auth', 'login', '账号 admin 登录成功', '127.0.0.1', '2026-10-28 09:42:00');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('29', '1', '超级管理员', 'auth', 'login', '账号 admin 登录成功', '127.0.0.1', '2026-10-28 09:56:36');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('30', '1', '超级管理员', 'auth', 'login', '账号 admin 登录成功', '127.0.0.1', '2026-10-28 09:56:44');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('31', '1', '超级管理员', 'auth', 'login', '账号 admin 登录成功', '127.0.0.1', '2026-10-28 09:56:50');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('32', '1', '超级管理员', 'content', 'create', '新增内容：接口自动化测试内容', '127.0.0.1', '2026-10-28 09:56:51');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('33', '1', '超级管理员', 'content', 'update', '编辑内容：接口自动化测试内容（已编辑）', '127.0.0.1', '2026-10-28 09:56:51');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('34', '1', '超级管理员', 'content', 'status', '将内容「接口自动化测试内容（已编辑）」设为已下架', '127.0.0.1', '2026-10-28 09:56:51');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('35', '1', '超级管理员', 'content', 'top', '置顶内容：接口自动化测试内容（已编辑）', '127.0.0.1', '2026-10-28 09:56:51');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('36', '1', '超级管理员', 'content', 'delete', '删除内容：接口自动化测试内容（已编辑）', '127.0.0.1', '2026-10-28 09:56:51');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('37', '1', '超级管理员', 'category', 'create', '新增分类：测试分类', '127.0.0.1', '2026-10-28 09:56:51');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('38', '1', '超级管理员', 'category', 'update', '编辑分类：测试分类（改）', '127.0.0.1', '2026-10-28 09:56:51');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('39', '1', '超级管理员', 'category', 'delete', '删除分类：测试分类（改）', '127.0.0.1', '2026-10-28 09:56:51');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('40', '1', '超级管理员', 'auth', 'logout', '退出登录', '127.0.0.1', '2026-10-28 09:56:52');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('41', '1', '超级管理员', 'auth', 'login', '账号 admin 登录成功', '127.0.0.1', '2026-10-28 09:58:01');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('42', '1', '超级管理员', 'content', 'top', '取消置顶内容：ThinkPHP 8 全新特性解析', '127.0.0.1', '2026-10-28 09:59:55');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('43', '1', '超级管理员', 'content', 'top', '置顶内容：新版编辑器功能预告', '127.0.0.1', '2026-10-28 09:59:56');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('44', '1', '超级管理员', 'content', 'top', '置顶内容：MySQL 索引优化实战（草稿）', '127.0.0.1', '2026-10-28 09:59:58');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('45', '1', '超级管理员', 'content', 'top', '取消置顶内容：MySQL 索引优化实战（草稿）', '127.0.0.1', '2026-10-28 09:59:59');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('46', '1', '超级管理员', 'content', 'top', '置顶内容：ThinkPHP 8 全新特性解析', '127.0.0.1', '2026-10-28 10:00:27');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('47', '1', '超级管理员', 'content', 'top', '取消置顶内容：新版编辑器功能预告', '127.0.0.1', '2026-10-28 10:00:32');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('48', '1', '超级管理员', 'content', 'status', '将内容「ThinkPHP 8 全新特性解析」设为草稿', '127.0.0.1', '2026-10-28 10:00:50');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('49', '1', '超级管理员', 'content', 'status', '将内容「ThinkPHP 8 全新特性解析」设为已发布', '127.0.0.1', '2026-10-28 10:00:51');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('50', '1', '超级管理员', 'content', 'status', '将内容「2026 年行业数字化趋势报告」设为草稿', '127.0.0.1', '2026-10-28 10:02:42');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('51', '1', '超级管理员', 'auth', 'logout', '退出登录', '127.0.0.1', '2026-10-28 10:03:14');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('52', '2', '内容编辑', 'auth', 'login', '账号 editor 登录成功', '127.0.0.1', '2026-10-28 10:03:25');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('53', '2', '内容编辑', 'auth', 'logout', '退出登录', '127.0.0.1', '2026-10-28 10:03:40');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('54', '1', '超级管理员', 'auth', 'login', '账号 admin 登录成功', '127.0.0.1', '2026-10-28 10:03:42');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('55', '1', '超级管理员', 'admin', 'status', '禁用管理员：editor', '127.0.0.1', '2026-10-28 10:03:57');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('56', '1', '超级管理员', 'admin', 'status', '启用管理员：editor', '127.0.0.1', '2026-10-28 10:03:58');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('57', '1', '超级管理员', 'admin', 'status', '禁用管理员：editor', '127.0.0.1', '2026-10-28 10:03:59');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('58', '1', '超级管理员', 'admin', 'status', '启用管理员：editor', '127.0.0.1', '2026-10-28 10:04:00');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('59', '1', '超级管理员', 'auth', 'logout', '退出登录', '127.0.0.1', '2026-10-28 10:33:20');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('60', '1', '超级管理员', 'auth', 'login', '账号 admin 登录成功', '127.0.0.1', '2026-10-28 10:33:23');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('61', '1', '超级管理员', 'auth', 'logout', '退出登录', '127.0.0.1', '2026-10-28 10:33:31');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('62', '1', '超级管理员', 'auth', 'login', '账号 admin 登录成功', '127.0.0.1', '2026-10-28 10:33:33');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('63', '1', '超级管理员', 'auth', 'logout', '退出登录', '127.0.0.1', '2026-10-28 10:40:02');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('64', '1', '超级管理员', 'auth', 'login', '账号 admin 登录成功', '127.0.0.1', '2026-10-28 10:40:05');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('65', '1', '超级管理员', 'auth', 'logout', '退出登录', '127.0.0.1', '2026-10-28 10:41:23');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('66', '1', '超级管理员', 'auth', 'login', '账号 admin 登录成功', '127.0.0.1', '2026-10-28 10:41:26');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('67', '1', '超级管理员', 'content', 'status', '将内容「2026 年行业数字化趋势报告」设为已发布', '127.0.0.1', '2026-10-28 11:21:47');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('68', '1', '超级管理员', 'auth', 'logout', '退出登录', '127.0.0.1', '2026-10-28 11:44:10');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('69', '1', '超级管理员', 'auth', 'login', '账号 admin 登录成功', '127.0.0.1', '2026-10-28 11:44:11');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('70', '1', '超级管理员', 'auth', 'logout', '退出登录', '127.0.0.1', '2026-10-28 11:47:17');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('71', '1', '超级管理员', 'auth', 'login', '账号 admin 登录成功', '127.0.0.1', '2026-10-28 11:47:19');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('72', '1', '超级管理员', 'auth', 'logout', '退出登录', '127.0.0.1', '2026-10-28 11:48:04');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('73', '2', '内容编辑', 'auth', 'login', '账号 editor 登录成功', '127.0.0.1', '2026-10-28 11:48:15');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('74', '2', '内容编辑', 'content', 'update', '编辑内容：ThinkPHP 8 全新特性解析', '127.0.0.1', '2026-10-28 11:48:31');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('75', '2', '内容编辑', 'content', 'update', '编辑内容：ThinkPHP 8 全新特性解析', '127.0.0.1', '2026-10-28 11:48:35');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('76', '2', '内容编辑', 'auth', 'logout', '退出登录', '127.0.0.1', '2026-10-28 11:49:47');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('77', '1', '超级管理员', 'auth', 'login', '账号 admin 登录成功', '127.0.0.1', '2026-10-28 11:49:50');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('78', '2', '内容编辑', 'auth', 'login', '账号 editor 登录成功', '127.0.0.1', '2026-10-28 11:54:57');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('79', '2', '内容编辑', 'content', 'update', '编辑内容：越权改置顶', '127.0.0.1', '2026-10-28 11:54:57');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('80', '2', '内容编辑', 'content', 'update', '编辑内容：正常编辑', '127.0.0.1', '2026-10-28 11:54:57');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('81', '2', '内容编辑', 'auth', 'login', '账号 editor 登录成功', '127.0.0.1', '2026-10-28 11:55:41');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('82', '2', '内容编辑', 'content', 'update', '编辑内容：正常编辑', '127.0.0.1', '2026-10-28 11:55:41');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('83', '1', '超级管理员', 'auth', 'logout', '退出登录', '127.0.0.1', '2026-10-28 11:56:42');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('84', '2', '内容编辑', 'auth', 'login', '账号 editor 登录成功', '127.0.0.1', '2026-10-28 11:56:49');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('85', '2', '内容编辑', 'content', 'update', '编辑内容：正常编辑', '127.0.0.1', '2026-10-28 11:57:00');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('86', '2', '内容编辑', 'content', 'update', '编辑内容：正常编辑', '127.0.0.1', '2026-10-28 11:57:11');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('87', '2', '内容编辑', 'auth', 'logout', '退出登录', '127.0.0.1', '2026-10-28 12:06:01');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('88', '1', '超级管理员', 'auth', 'login', '账号 admin 登录成功', '127.0.0.1', '2026-10-28 12:06:04');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('89', '2', '内容编辑', 'auth', 'login', '账号 editor 登录成功', '127.0.0.1', '2026-10-28 12:38:47');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('90', '1', '超级管理员', 'auth', 'login', '账号 admin 登录成功', '127.0.0.1', '2026-10-28 12:41:48');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('91', '1', '超级管理员', 'auth', 'logout', '退出登录', '127.0.0.1', '2026-10-28 12:44:29');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('92', '1', '超级管理员', 'auth', 'login', '账号 admin 登录成功', '127.0.0.1', '2026-10-28 12:44:36');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('93', '1', '超级管理员', 'auth', 'login', '账号 admin 登录成功', '127.0.0.1', '2026-10-28 16:18:33');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('94', '1', '超级管理员', 'content', 'top', '取消置顶内容：正常编辑', '127.0.0.1', '2026-10-28 17:40:21');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('95', '1', '超级管理员', 'content', 'top', '置顶内容：新版编辑器功能预告', '127.0.0.1', '2026-10-28 17:40:22');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('96', '1', '超级管理员', 'content', 'top', '取消置顶内容：新版编辑器功能预告', '127.0.0.1', '2026-10-28 17:40:31');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('97', '1', '超级管理员', 'auth', 'logout', '退出登录', '127.0.0.1', '2026-10-28 17:41:24');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('98', '1', '超级管理员', 'auth', 'login', '账号 admin 登录成功', '127.0.0.1', '2026-10-28 17:41:28');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('99', '1', '超级管理员', 'auth', 'logout', '退出登录', '127.0.0.1', '2026-10-28 18:28:33');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('100', '1', '超级管理员', 'auth', 'login', '账号 admin 登录成功', '127.0.0.1', '2026-10-28 18:29:43');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('101', '1', '超级管理员', 'auth', 'login', '账号 admin 登录成功', '127.0.0.1', '2026-10-28 20:20:47');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('102', '1', '超级管理员', 'auth', 'logout', '退出登录', '127.0.0.1', '2026-10-28 20:20:51');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('103', '1', '超级管理员', 'auth', 'login', '账号 admin 登录成功', '127.0.0.1', '2026-10-28 20:20:52');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('104', '1', '超级管理员', 'auth', 'logout', '退出登录', '127.0.0.1', '2026-10-28 21:19:17');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('105', '1', '超级管理员', 'auth', 'login', '账号 admin 登录成功', '127.0.0.1', '2026-10-28 21:19:21');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('106', '1', '超级管理员', 'auth', 'login', '账号 admin 登录成功', '127.0.0.1', '2026-10-28 22:24:25');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('107', '2', '内容编辑', 'auth', 'login', '账号 editor 登录成功', '127.0.0.1', '2026-10-28 22:24:34');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('108', '2', '内容编辑', 'auth', 'login', '账号 editor 登录成功', '127.0.0.1', '2026-10-28 22:25:20');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('109', '1', '超级管理员', 'auth', 'login', '账号 admin 登录成功', '127.0.0.1', '2026-10-28 22:28:52');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('110', '2', '内容编辑', 'auth', 'login', '账号 editor 登录成功', '127.0.0.1', '2026-10-28 22:28:52');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('111', '1', '超级管理员', 'auth', 'login', '账号 admin 登录成功', '127.0.0.1', '2026-10-28 22:29:19');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('112', '1', '超级管理员', 'content', 'create', '新增内容：接口自动化测试内容', '127.0.0.1', '2026-10-28 22:29:19');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('113', '1', '超级管理员', 'content', 'update', '编辑内容：接口自动化测试内容（已编辑）', '127.0.0.1', '2026-10-28 22:29:19');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('114', '1', '超级管理员', 'content', 'status', '将内容「接口自动化测试内容（已编辑）」设为已下架', '127.0.0.1', '2026-10-28 22:29:19');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('115', '1', '超级管理员', 'content', 'top', '置顶内容：接口自动化测试内容（已编辑）', '127.0.0.1', '2026-10-28 22:29:19');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('116', '1', '超级管理员', 'content', 'delete', '删除内容：接口自动化测试内容（已编辑）', '127.0.0.1', '2026-10-28 22:29:19');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('117', '1', '超级管理员', 'category', 'create', '新增分类：测试分类', '127.0.0.1', '2026-10-28 22:29:19');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('118', '1', '超级管理员', 'category', 'update', '编辑分类：测试分类（改）', '127.0.0.1', '2026-10-28 22:29:19');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('119', '1', '超级管理员', 'category', 'delete', '删除分类：测试分类（改）', '127.0.0.1', '2026-10-28 22:29:19');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('120', '1', '超级管理员', 'group', 'create', '新增用户组：测试运营组', '127.0.0.1', '2026-10-28 22:29:19');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('121', '1', '超级管理员', 'group', 'authorize', '分配用户组权限：测试运营组', '127.0.0.1', '2026-10-28 22:29:19');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('122', '1', '超级管理员', 'group', 'update', '编辑用户组：测试运营组（改）', '127.0.0.1', '2026-10-28 22:29:19');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('123', '1', '超级管理员', 'group', 'delete', '删除用户组：测试运营组（改）', '127.0.0.1', '2026-10-28 22:29:20');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('124', '2', '内容编辑', 'auth', 'login', '账号 editor 登录成功', '127.0.0.1', '2026-10-28 22:29:20');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('125', '1', '超级管理员', 'auth', 'logout', '退出登录', '127.0.0.1', '2026-10-28 22:29:20');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('126', '1', '超级管理员', 'auth', 'login', '账号 admin 登录成功', '127.0.0.1', '2026-10-28 22:29:42');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('127', '1', '超级管理员', 'auth', 'login', '账号 admin 登录成功', '127.0.0.1', '2026-10-28 23:14:38');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('128', '1', '超级管理员', 'auth', 'login', '账号 admin 登录成功', '127.0.0.1', '2026-10-28 23:14:38');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('129', '1', '超级管理员', 'auth', 'login', '账号 admin 登录成功', '127.0.0.1', '2026-10-28 23:17:50');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('130', '1', '超级管理员', 'auth', 'login', '账号 admin 登录成功', '127.0.0.1', '2026-10-28 23:18:10');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('131', '1', '超级管理员', 'content', 'create', '新增内容：接口自动化测试内容', '127.0.0.1', '2026-10-28 23:18:10');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('132', '1', '超级管理员', 'content', 'update', '编辑内容：接口自动化测试内容（已编辑）', '127.0.0.1', '2026-10-28 23:18:11');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('133', '1', '超级管理员', 'content', 'status', '将内容「接口自动化测试内容（已编辑）」设为已下架', '127.0.0.1', '2026-10-28 23:18:11');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('134', '1', '超级管理员', 'content', 'top', '置顶内容：接口自动化测试内容（已编辑）', '127.0.0.1', '2026-10-28 23:18:11');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('135', '1', '超级管理员', 'content', 'delete', '删除内容：接口自动化测试内容（已编辑）', '127.0.0.1', '2026-10-28 23:18:11');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('136', '1', '超级管理员', 'auth', 'login', '账号 admin 登录成功', '127.0.0.1', '2026-10-28 23:18:15');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('137', '1', '超级管理员', 'content', 'create', '新增内容：接口自动化测试内容', '127.0.0.1', '2026-10-28 23:18:15');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('138', '1', '超级管理员', 'content', 'update', '编辑内容：接口自动化测试内容（已编辑）', '127.0.0.1', '2026-10-28 23:18:15');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('139', '1', '超级管理员', 'content', 'status', '将内容「接口自动化测试内容（已编辑）」设为已下架', '127.0.0.1', '2026-10-28 23:18:15');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('140', '1', '超级管理员', 'content', 'top', '置顶内容：接口自动化测试内容（已编辑）', '127.0.0.1', '2026-10-28 23:18:15');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('141', '1', '超级管理员', 'content', 'delete', '删除内容：接口自动化测试内容（已编辑）', '127.0.0.1', '2026-10-28 23:18:16');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('142', '1', '超级管理员', 'category', 'create', '新增分类：测试分类', '127.0.0.1', '2026-10-28 23:18:16');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('143', '1', '超级管理员', 'category', 'update', '编辑分类：测试分类（改）', '127.0.0.1', '2026-10-28 23:18:16');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('144', '1', '超级管理员', 'category', 'delete', '删除分类：测试分类（改）', '127.0.0.1', '2026-10-28 23:18:16');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('145', '1', '超级管理员', 'group', 'create', '新增用户组：测试运营组', '127.0.0.1', '2026-10-28 23:18:16');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('146', '1', '超级管理员', 'group', 'authorize', '分配用户组权限：测试运营组', '127.0.0.1', '2026-10-28 23:18:16');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('147', '1', '超级管理员', 'group', 'update', '编辑用户组：测试运营组（改）', '127.0.0.1', '2026-10-28 23:18:16');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('148', '1', '超级管理员', 'group', 'delete', '删除用户组：测试运营组（改）', '127.0.0.1', '2026-10-28 23:18:16');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('149', '2', '内容编辑', 'auth', 'login', '账号 editor 登录成功', '127.0.0.1', '2026-10-28 23:18:17');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('150', '1', '超级管理员', 'auth', 'logout', '退出登录', '127.0.0.1', '2026-10-28 23:18:17');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('151', '1', '超级管理员', 'group', 'authorize', '分配用户组权限：超级管理员', '127.0.0.1', '2026-10-28 23:18:42');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('152', '1', '超级管理员', 'auth', 'login', '账号 admin 登录成功', '127.0.0.1', '2026-10-29 08:26:12');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('153', '1', '超级管理员', 'admin', 'update', '编辑管理员：admin', '127.0.0.1', '2026-10-29 08:27:59');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('154', '1', '超级管理员', 'admin', 'update', '编辑管理员：admin', '127.0.0.1', '2026-10-29 08:28:05');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('155', '1', '超级管理员', 'admin', 'update', '编辑管理员：editor', '127.0.0.1', '2026-10-29 08:28:12');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('156', '1', '超级管理员', 'admin', 'update', '编辑管理员：editor', '127.0.0.1', '2026-10-29 08:28:16');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('157', '1', '超级管理员', 'group', 'update', '编辑用户组：超管', '127.0.0.1', '2026-10-29 08:29:19');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('158', '1', '超级管理员', 'admin', 'update', '编辑管理员：admin', '127.0.0.1', '2026-10-29 08:29:45');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('159', '1', 'BOSS', 'admin', 'update', '编辑管理员：editor', '127.0.0.1', '2026-10-29 08:29:54');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('160', '1', 'BOSS', 'group', 'update', '编辑用户组：决策层', '127.0.0.1', '2026-10-29 08:32:06');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('161', '1', 'BOSS', 'auth', 'login', '账号 admin 登录成功', '127.0.0.1', '2026-10-29 08:38:18');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('162', '2', '小王', 'auth', 'login', '账号 editor 登录成功', '127.0.0.1', '2026-10-29 08:38:19');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('163', '1', 'BOSS', 'auth', 'logout', '退出登录', '127.0.0.1', '2026-10-29 08:38:19');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('164', '1', 'BOSS', 'auth', 'login', '账号 admin 登录成功', '127.0.0.1', '2026-10-29 08:39:38');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('165', '1', 'BOSS', 'content', 'create', '新增内容：接口自动化测试内容', '127.0.0.1', '2026-10-29 08:39:38');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('166', '1', 'BOSS', 'content', 'update', '编辑内容：接口自动化测试内容（已编辑）', '127.0.0.1', '2026-10-29 08:39:38');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('167', '1', 'BOSS', 'content', 'status', '将内容「接口自动化测试内容（已编辑）」设为已下架', '127.0.0.1', '2026-10-29 08:39:38');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('168', '1', 'BOSS', 'content', 'top', '置顶内容：接口自动化测试内容（已编辑）', '127.0.0.1', '2026-10-29 08:39:38');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('169', '1', 'BOSS', 'content', 'delete', '删除内容：接口自动化测试内容（已编辑）', '127.0.0.1', '2026-10-29 08:39:38');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('170', '1', 'BOSS', 'category', 'create', '新增分类：测试分类', '127.0.0.1', '2026-10-29 08:39:38');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('171', '1', 'BOSS', 'category', 'update', '编辑分类：测试分类（改）', '127.0.0.1', '2026-10-29 08:39:39');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('172', '1', 'BOSS', 'category', 'delete', '删除分类：测试分类（改）', '127.0.0.1', '2026-10-29 08:39:39');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('173', '1', 'BOSS', 'group', 'create', '新增用户组：测试运营组', '127.0.0.1', '2026-10-29 08:39:39');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('174', '1', 'BOSS', 'group', 'authorize', '分配用户组权限：测试运营组', '127.0.0.1', '2026-10-29 08:39:39');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('175', '1', 'BOSS', 'group', 'update', '编辑用户组：测试运营组（改）', '127.0.0.1', '2026-10-29 08:39:39');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('176', '1', 'BOSS', 'group', 'delete', '删除用户组：测试运营组（改）', '127.0.0.1', '2026-10-29 08:39:39');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('177', '2', '小王', 'auth', 'login', '账号 editor 登录成功', '127.0.0.1', '2026-10-29 08:39:39');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('178', '1', 'BOSS', 'group', 'create', '新增用户组：自动化测试组', '127.0.0.1', '2026-10-29 08:39:40');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('179', '1', 'BOSS', 'admin', 'create', '新增管理员：rbac_tester', '127.0.0.1', '2026-10-29 08:39:40');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('180', '3', 'RBAC测试账号', 'auth', 'login', '账号 rbac_tester 登录成功', '127.0.0.1', '2026-10-29 08:39:40');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('181', '1', 'BOSS', 'admin', 'delete', '删除管理员：rbac_tester', '127.0.0.1', '2026-10-29 08:39:40');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('182', '1', 'BOSS', 'auth', 'logout', '退出登录', '127.0.0.1', '2026-10-29 08:39:40');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('183', '1', 'BOSS', 'auth', 'login', '账号 admin 登录成功', '127.0.0.1', '2026-10-29 08:40:54');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('184', '1', 'BOSS', 'content', 'create', '新增内容：接口自动化测试内容', '127.0.0.1', '2026-10-29 08:40:54');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('185', '1', 'BOSS', 'content', 'update', '编辑内容：接口自动化测试内容（已编辑）', '127.0.0.1', '2026-10-29 08:40:54');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('186', '1', 'BOSS', 'content', 'status', '将内容「接口自动化测试内容（已编辑）」设为已下架', '127.0.0.1', '2026-10-29 08:40:54');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('187', '1', 'BOSS', 'content', 'top', '置顶内容：接口自动化测试内容（已编辑）', '127.0.0.1', '2026-10-29 08:40:54');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('188', '1', 'BOSS', 'content', 'delete', '删除内容：接口自动化测试内容（已编辑）', '127.0.0.1', '2026-10-29 08:40:54');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('189', '1', 'BOSS', 'category', 'create', '新增分类：测试分类', '127.0.0.1', '2026-10-29 08:40:54');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('190', '1', 'BOSS', 'category', 'update', '编辑分类：测试分类（改）', '127.0.0.1', '2026-10-29 08:40:54');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('191', '1', 'BOSS', 'category', 'delete', '删除分类：测试分类（改）', '127.0.0.1', '2026-10-29 08:40:55');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('192', '1', 'BOSS', 'group', 'create', '新增用户组：测试运营组', '127.0.0.1', '2026-10-29 08:40:55');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('193', '1', 'BOSS', 'group', 'authorize', '分配用户组权限：测试运营组', '127.0.0.1', '2026-10-29 08:40:55');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('194', '1', 'BOSS', 'group', 'update', '编辑用户组：测试运营组（改）', '127.0.0.1', '2026-10-29 08:40:55');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('195', '1', 'BOSS', 'group', 'delete', '删除用户组：测试运营组（改）', '127.0.0.1', '2026-10-29 08:40:55');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('196', '2', '小王', 'auth', 'login', '账号 editor 登录成功', '127.0.0.1', '2026-10-29 08:40:55');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('197', '1', 'BOSS', 'group', 'create', '新增用户组：自动化测试组', '127.0.0.1', '2026-10-29 08:40:56');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('198', '3', 'RBAC测试账号', 'auth', 'login', '账号 rbac_tester 登录成功', '127.0.0.1', '2026-10-29 08:40:56');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('199', '1', 'BOSS', 'group', 'delete', '删除用户组：自动化测试组', '127.0.0.1', '2026-10-29 08:40:56');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('200', '1', 'BOSS', 'auth', 'logout', '退出登录', '127.0.0.1', '2026-10-29 08:40:56');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('201', '1', 'BOSS', 'auth', 'login', '账号 admin 登录成功', '127.0.0.1', '2026-10-29 08:41:34');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('202', '1', 'BOSS', 'content', 'create', '新增内容：接口自动化测试内容', '127.0.0.1', '2026-10-29 08:41:34');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('203', '1', 'BOSS', 'content', 'update', '编辑内容：接口自动化测试内容（已编辑）', '127.0.0.1', '2026-10-29 08:41:34');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('204', '1', 'BOSS', 'content', 'status', '将内容「接口自动化测试内容（已编辑）」设为已下架', '127.0.0.1', '2026-10-29 08:41:34');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('205', '1', 'BOSS', 'content', 'top', '置顶内容：接口自动化测试内容（已编辑）', '127.0.0.1', '2026-10-29 08:41:34');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('206', '1', 'BOSS', 'content', 'delete', '删除内容：接口自动化测试内容（已编辑）', '127.0.0.1', '2026-10-29 08:41:34');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('207', '1', 'BOSS', 'category', 'create', '新增分类：测试分类', '127.0.0.1', '2026-10-29 08:41:35');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('208', '1', 'BOSS', 'category', 'update', '编辑分类：测试分类（改）', '127.0.0.1', '2026-10-29 08:41:35');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('209', '1', 'BOSS', 'category', 'delete', '删除分类：测试分类（改）', '127.0.0.1', '2026-10-29 08:41:35');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('210', '1', 'BOSS', 'group', 'create', '新增用户组：测试运营组', '127.0.0.1', '2026-10-29 08:41:35');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('211', '1', 'BOSS', 'group', 'authorize', '分配用户组权限：测试运营组', '127.0.0.1', '2026-10-29 08:41:35');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('212', '1', 'BOSS', 'group', 'update', '编辑用户组：测试运营组（改）', '127.0.0.1', '2026-10-29 08:41:35');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('213', '1', 'BOSS', 'group', 'delete', '删除用户组：测试运营组（改）', '127.0.0.1', '2026-10-29 08:41:35');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('214', '2', '小王', 'auth', 'login', '账号 editor 登录成功', '127.0.0.1', '2026-10-29 08:41:36');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('215', '1', 'BOSS', 'group', 'create', '新增用户组：自动化测试组1029084136', '127.0.0.1', '2026-10-29 08:41:36');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('216', '1', 'BOSS', 'admin', 'create', '新增管理员：rbac1029084136', '127.0.0.1', '2026-10-29 08:41:36');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('217', '4', 'RBAC测试账号', 'auth', 'login', '账号 rbac1029084136 登录成功', '127.0.0.1', '2026-10-29 08:41:36');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('218', '1', 'BOSS', 'admin', 'delete', '删除管理员：rbac1029084136', '127.0.0.1', '2026-10-29 08:41:36');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('219', '1', 'BOSS', 'group', 'delete', '删除用户组：自动化测试组1029084136', '127.0.0.1', '2026-10-29 08:41:36');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('220', '1', 'BOSS', 'auth', 'logout', '退出登录', '127.0.0.1', '2026-10-29 08:41:37');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('221', '1', 'BOSS', 'auth', 'login', '账号 admin 登录成功', '127.0.0.1', '2026-10-29 08:41:46');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('222', '2', '小王', 'auth', 'login', '账号 editor 登录成功', '127.0.0.1', '2026-10-29 08:41:47');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('223', '1', 'BOSS', 'auth', 'login', '账号 admin 登录成功', '127.0.0.1', '2026-10-29 08:43:29');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('224', '1', 'BOSS', 'group', 'update', '编辑用户组：超级管理员', '127.0.0.1', '2026-10-29 08:44:36');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('225', '1', 'BOSS', 'admin', 'update', '编辑管理员：admin', '127.0.0.1', '2026-10-29 08:46:53');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('226', '1', 'BOSS', 'auth', 'login', '账号 admin 登录成功', '127.0.0.1', '2026-10-29 08:51:02');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('227', '1', 'BOSS', 'admin', 'update', '编辑管理员：editor', '127.0.0.1', '2026-10-29 08:51:02');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('228', '2', '内容运营', 'auth', 'login', '账号 editor 登录成功', '127.0.0.1', '2026-10-29 08:51:02');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('229', '1', 'BOSS', 'auth', 'login', '账号 admin 登录成功', '127.0.0.1', '2026-10-29 08:51:42');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('230', '1', 'BOSS', 'content', 'create', '新增内容：接口自动化测试内容', '127.0.0.1', '2026-10-29 08:51:43');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('231', '1', 'BOSS', 'content', 'update', '编辑内容：接口自动化测试内容（已编辑）', '127.0.0.1', '2026-10-29 08:51:43');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('232', '1', 'BOSS', 'content', 'status', '将内容「接口自动化测试内容（已编辑）」设为已下架', '127.0.0.1', '2026-10-29 08:51:43');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('233', '1', 'BOSS', 'content', 'top', '置顶内容：接口自动化测试内容（已编辑）', '127.0.0.1', '2026-10-29 08:51:43');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('234', '1', 'BOSS', 'content', 'delete', '删除内容：接口自动化测试内容（已编辑）', '127.0.0.1', '2026-10-29 08:51:43');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('235', '1', 'BOSS', 'category', 'create', '新增分类：测试分类', '127.0.0.1', '2026-10-29 08:51:43');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('236', '1', 'BOSS', 'category', 'update', '编辑分类：测试分类（改）', '127.0.0.1', '2026-10-29 08:51:43');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('237', '1', 'BOSS', 'category', 'delete', '删除分类：测试分类（改）', '127.0.0.1', '2026-10-29 08:51:43');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('238', '1', 'BOSS', 'group', 'create', '新增用户组：测试运营组', '127.0.0.1', '2026-10-29 08:51:43');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('239', '1', 'BOSS', 'group', 'authorize', '分配用户组权限：测试运营组', '127.0.0.1', '2026-10-29 08:51:43');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('240', '1', 'BOSS', 'group', 'update', '编辑用户组：测试运营组（改）', '127.0.0.1', '2026-10-29 08:51:44');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('241', '1', 'BOSS', 'group', 'delete', '删除用户组：测试运营组（改）', '127.0.0.1', '2026-10-29 08:51:44');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('242', '2', '内容运营', 'auth', 'login', '账号 editor 登录成功', '127.0.0.1', '2026-10-29 08:51:44');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('243', '1', 'BOSS', 'group', 'create', '新增用户组：自动化测试组1029085144', '127.0.0.1', '2026-10-29 08:51:44');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('244', '1', 'BOSS', 'admin', 'create', '新增管理员：rbac1029085144', '127.0.0.1', '2026-10-29 08:51:44');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('245', '5', 'RBAC测试账号', 'auth', 'login', '账号 rbac1029085144 登录成功', '127.0.0.1', '2026-10-29 08:51:44');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('246', '1', 'BOSS', 'admin', 'delete', '删除管理员：rbac1029085144', '127.0.0.1', '2026-10-29 08:51:45');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('247', '1', 'BOSS', 'group', 'delete', '删除用户组：自动化测试组1029085144', '127.0.0.1', '2026-10-29 08:51:45');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('248', '1', 'BOSS', 'auth', 'logout', '退出登录', '127.0.0.1', '2026-10-29 08:51:45');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('249', '1', 'BOSS', 'auth', 'login', '账号 admin 登录成功', '127.0.0.1', '2026-10-29 08:55:50');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('250', '1', 'BOSS', 'content', 'create', '新增内容：接口自动化测试内容', '127.0.0.1', '2026-10-29 08:55:51');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('251', '1', 'BOSS', 'content', 'update', '编辑内容：接口自动化测试内容（已编辑）', '127.0.0.1', '2026-10-29 08:55:51');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('252', '1', 'BOSS', 'content', 'status', '将内容「接口自动化测试内容（已编辑）」设为已下架', '127.0.0.1', '2026-10-29 08:55:51');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('253', '1', 'BOSS', 'content', 'top', '置顶内容：接口自动化测试内容（已编辑）', '127.0.0.1', '2026-10-29 08:55:51');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('254', '1', 'BOSS', 'content', 'delete', '删除内容：接口自动化测试内容（已编辑）', '127.0.0.1', '2026-10-29 08:55:51');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('255', '1', 'BOSS', 'category', 'create', '新增分类：测试分类', '127.0.0.1', '2026-10-29 08:55:51');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('256', '1', 'BOSS', 'category', 'update', '编辑分类：测试分类（改）', '127.0.0.1', '2026-10-29 08:55:51');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('257', '1', 'BOSS', 'category', 'delete', '删除分类：测试分类（改）', '127.0.0.1', '2026-10-29 08:55:51');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('258', '1', 'BOSS', 'group', 'create', '新增用户组：测试运营组', '127.0.0.1', '2026-10-29 08:55:51');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('259', '1', 'BOSS', 'group', 'authorize', '分配用户组权限：测试运营组', '127.0.0.1', '2026-10-29 08:55:52');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('260', '1', 'BOSS', 'group', 'update', '编辑用户组：测试运营组（改）', '127.0.0.1', '2026-10-29 08:55:52');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('261', '1', 'BOSS', 'group', 'delete', '删除用户组：测试运营组（改）', '127.0.0.1', '2026-10-29 08:55:52');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('262', '2', '内容运营', 'auth', 'login', '账号 editor 登录成功', '127.0.0.1', '2026-10-29 08:55:52');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('263', '1', 'BOSS', 'group', 'create', '新增用户组：自动化测试组1029085552', '127.0.0.1', '2026-10-29 08:55:52');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('264', '1', 'BOSS', 'admin', 'create', '新增管理员：rbac1029085552', '127.0.0.1', '2026-10-29 08:55:52');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('265', '6', 'RBAC测试账号', 'auth', 'login', '账号 rbac1029085552 登录成功', '127.0.0.1', '2026-10-29 08:55:53');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('266', '1', 'BOSS', 'admin', 'delete', '删除管理员：rbac1029085552', '127.0.0.1', '2026-10-29 08:55:53');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('267', '1', 'BOSS', 'group', 'delete', '删除用户组：自动化测试组1029085552', '127.0.0.1', '2026-10-29 08:55:53');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('268', '1', 'BOSS', 'auth', 'logout', '退出登录', '127.0.0.1', '2026-10-29 08:55:53');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('269', '1', 'BOSS', 'auth', 'logout', '退出登录', '127.0.0.1', '2026-10-29 08:58:16');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('270', '1', 'BOSS', 'auth', 'login', '账号 admin 登录成功', '127.0.0.1', '2026-10-29 08:58:17');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('271', '1', 'BOSS', 'auth', 'login', '账号 admin 登录成功', '127.0.0.1', '2026-10-29 09:03:05');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('272', '1', 'BOSS', 'content', 'create', '新增内容：接口自动化测试内容', '127.0.0.1', '2026-10-29 09:03:06');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('273', '1', 'BOSS', 'content', 'update', '编辑内容：接口自动化测试内容（已编辑）', '127.0.0.1', '2026-10-29 09:03:06');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('274', '1', 'BOSS', 'content', 'status', '将内容「接口自动化测试内容（已编辑）」设为已下架', '127.0.0.1', '2026-10-29 09:03:06');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('275', '1', 'BOSS', 'content', 'top', '置顶内容：接口自动化测试内容（已编辑）', '127.0.0.1', '2026-10-29 09:03:06');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('276', '1', 'BOSS', 'content', 'delete', '删除内容：接口自动化测试内容（已编辑）', '127.0.0.1', '2026-10-29 09:03:06');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('277', '1', 'BOSS', 'category', 'create', '新增分类：测试分类', '127.0.0.1', '2026-10-29 09:03:06');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('278', '1', 'BOSS', 'category', 'update', '编辑分类：测试分类（改）', '127.0.0.1', '2026-10-29 09:03:06');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('279', '1', 'BOSS', 'category', 'delete', '删除分类：测试分类（改）', '127.0.0.1', '2026-10-29 09:03:07');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('280', '1', 'BOSS', 'group', 'create', '新增用户组：测试运营组', '127.0.0.1', '2026-10-29 09:03:07');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('281', '1', 'BOSS', 'group', 'authorize', '分配用户组权限：测试运营组', '127.0.0.1', '2026-10-29 09:03:07');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('282', '1', 'BOSS', 'group', 'update', '编辑用户组：测试运营组（改）', '127.0.0.1', '2026-10-29 09:03:07');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('283', '1', 'BOSS', 'group', 'delete', '删除用户组：测试运营组（改）', '127.0.0.1', '2026-10-29 09:03:07');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('284', '2', '内容运营', 'auth', 'login', '账号 editor 登录成功', '127.0.0.1', '2026-10-29 09:03:07');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('285', '1', 'BOSS', 'group', 'create', '新增用户组：自动化测试组1029090307', '127.0.0.1', '2026-10-29 09:03:07');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('286', '1', 'BOSS', 'admin', 'create', '新增管理员：rbac1029090307', '127.0.0.1', '2026-10-29 09:03:08');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('287', '7', 'RBAC测试账号', 'auth', 'login', '账号 rbac1029090307 登录成功', '127.0.0.1', '2026-10-29 09:03:08');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('288', '1', 'BOSS', 'admin', 'delete', '删除管理员：rbac1029090307', '127.0.0.1', '2026-10-29 09:03:08');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('289', '1', 'BOSS', 'group', 'delete', '删除用户组：自动化测试组1029090307', '127.0.0.1', '2026-10-29 09:03:08');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('290', '1', 'BOSS', 'auth', 'logout', '退出登录', '127.0.0.1', '2026-10-29 09:03:08');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('291', '1', 'BOSS', 'auth', 'login', '账号 admin 登录成功', '127.0.0.1', '2026-10-29 09:03:09');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('292', '1', 'BOSS', 'content', 'create', '新增内容：接口自动化测试内容', '127.0.0.1', '2026-10-29 09:03:09');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('293', '1', 'BOSS', 'content', 'update', '编辑内容：接口自动化测试内容（已编辑）', '127.0.0.1', '2026-10-29 09:03:09');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('294', '1', 'BOSS', 'content', 'status', '将内容「接口自动化测试内容（已编辑）」设为已下架', '127.0.0.1', '2026-10-29 09:03:09');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('295', '1', 'BOSS', 'content', 'top', '置顶内容：接口自动化测试内容（已编辑）', '127.0.0.1', '2026-10-29 09:03:09');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('296', '1', 'BOSS', 'content', 'delete', '删除内容：接口自动化测试内容（已编辑）', '127.0.0.1', '2026-10-29 09:03:09');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('297', '1', 'BOSS', 'category', 'create', '新增分类：测试分类', '127.0.0.1', '2026-10-29 09:03:10');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('298', '1', 'BOSS', 'category', 'update', '编辑分类：测试分类（改）', '127.0.0.1', '2026-10-29 09:03:10');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('299', '1', 'BOSS', 'category', 'delete', '删除分类：测试分类（改）', '127.0.0.1', '2026-10-29 09:03:10');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('300', '1', 'BOSS', 'group', 'create', '新增用户组：测试运营组', '127.0.0.1', '2026-10-29 09:03:10');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('301', '1', 'BOSS', 'group', 'authorize', '分配用户组权限：测试运营组', '127.0.0.1', '2026-10-29 09:03:10');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('302', '1', 'BOSS', 'group', 'update', '编辑用户组：测试运营组（改）', '127.0.0.1', '2026-10-29 09:03:10');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('303', '1', 'BOSS', 'group', 'delete', '删除用户组：测试运营组（改）', '127.0.0.1', '2026-10-29 09:03:10');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('304', '2', '内容运营', 'auth', 'login', '账号 editor 登录成功', '127.0.0.1', '2026-10-29 09:03:11');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('305', '1', 'BOSS', 'group', 'create', '新增用户组：自动化测试组1029090311', '127.0.0.1', '2026-10-29 09:03:11');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('306', '1', 'BOSS', 'admin', 'create', '新增管理员：rbac1029090311', '127.0.0.1', '2026-10-29 09:03:11');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('307', '8', 'RBAC测试账号', 'auth', 'login', '账号 rbac1029090311 登录成功', '127.0.0.1', '2026-10-29 09:03:11');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('308', '1', 'BOSS', 'admin', 'delete', '删除管理员：rbac1029090311', '127.0.0.1', '2026-10-29 09:03:11');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('309', '1', 'BOSS', 'group', 'delete', '删除用户组：自动化测试组1029090311', '127.0.0.1', '2026-10-29 09:03:11');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('310', '1', 'BOSS', 'auth', 'logout', '退出登录', '127.0.0.1', '2026-10-29 09:03:11');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('311', '1', 'BOSS', 'auth', 'login', '账号 admin 登录成功', '127.0.0.1', '2026-10-29 09:03:19');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('312', '1', 'BOSS', 'content', 'create', '新增内容：接口自动化测试内容', '127.0.0.1', '2026-10-29 09:03:20');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('313', '1', 'BOSS', 'content', 'update', '编辑内容：接口自动化测试内容（已编辑）', '127.0.0.1', '2026-10-29 09:03:20');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('314', '1', 'BOSS', 'content', 'status', '将内容「接口自动化测试内容（已编辑）」设为已下架', '127.0.0.1', '2026-10-29 09:03:20');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('315', '1', 'BOSS', 'content', 'top', '置顶内容：接口自动化测试内容（已编辑）', '127.0.0.1', '2026-10-29 09:03:20');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('316', '1', 'BOSS', 'content', 'delete', '删除内容：接口自动化测试内容（已编辑）', '127.0.0.1', '2026-10-29 09:03:20');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('317', '1', 'BOSS', 'category', 'create', '新增分类：测试分类', '127.0.0.1', '2026-10-29 09:03:20');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('318', '1', 'BOSS', 'category', 'update', '编辑分类：测试分类（改）', '127.0.0.1', '2026-10-29 09:03:20');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('319', '1', 'BOSS', 'category', 'delete', '删除分类：测试分类（改）', '127.0.0.1', '2026-10-29 09:03:20');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('320', '1', 'BOSS', 'group', 'create', '新增用户组：测试运营组', '127.0.0.1', '2026-10-29 09:03:21');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('321', '1', 'BOSS', 'group', 'authorize', '分配用户组权限：测试运营组', '127.0.0.1', '2026-10-29 09:03:21');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('322', '1', 'BOSS', 'group', 'update', '编辑用户组：测试运营组（改）', '127.0.0.1', '2026-10-29 09:03:21');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('323', '1', 'BOSS', 'group', 'delete', '删除用户组：测试运营组（改）', '127.0.0.1', '2026-10-29 09:03:21');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('324', '2', '内容运营', 'auth', 'login', '账号 editor 登录成功', '127.0.0.1', '2026-10-29 09:03:21');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('325', '1', 'BOSS', 'group', 'create', '新增用户组：自动化测试组1029090321', '127.0.0.1', '2026-10-29 09:03:22');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('326', '1', 'BOSS', 'admin', 'create', '新增管理员：rbac1029090321', '127.0.0.1', '2026-10-29 09:03:22');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('327', '9', 'RBAC测试账号', 'auth', 'login', '账号 rbac1029090321 登录成功', '127.0.0.1', '2026-10-29 09:03:22');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('328', '1', 'BOSS', 'admin', 'delete', '删除管理员：rbac1029090321', '127.0.0.1', '2026-10-29 09:03:22');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('329', '1', 'BOSS', 'group', 'delete', '删除用户组：自动化测试组1029090321', '127.0.0.1', '2026-10-29 09:03:22');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('330', '1', 'BOSS', 'auth', 'logout', '退出登录', '127.0.0.1', '2026-10-29 09:03:23');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('331', '1', 'BOSS', 'auth', 'login', '账号 admin 登录成功', '127.0.0.1', '2026-10-29 09:07:19');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('332', '1', 'BOSS', 'content', 'create', '新增内容：接口自动化测试内容', '127.0.0.1', '2026-10-29 09:07:20');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('333', '1', 'BOSS', 'content', 'update', '编辑内容：接口自动化测试内容（已编辑）', '127.0.0.1', '2026-10-29 09:07:20');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('334', '1', 'BOSS', 'content', 'status', '将内容「接口自动化测试内容（已编辑）」设为已下架', '127.0.0.1', '2026-10-29 09:07:20');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('335', '1', 'BOSS', 'content', 'top', '置顶内容：接口自动化测试内容（已编辑）', '127.0.0.1', '2026-10-29 09:07:20');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('336', '1', 'BOSS', 'content', 'delete', '删除内容：接口自动化测试内容（已编辑）', '127.0.0.1', '2026-10-29 09:07:20');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('337', '1', 'BOSS', 'category', 'create', '新增分类：测试分类', '127.0.0.1', '2026-10-29 09:07:20');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('338', '1', 'BOSS', 'category', 'update', '编辑分类：测试分类（改）', '127.0.0.1', '2026-10-29 09:07:20');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('339', '1', 'BOSS', 'category', 'delete', '删除分类：测试分类（改）', '127.0.0.1', '2026-10-29 09:07:20');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('340', '1', 'BOSS', 'group', 'create', '新增用户组：测试运营组', '127.0.0.1', '2026-10-29 09:07:20');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('341', '1', 'BOSS', 'group', 'authorize', '分配用户组权限：测试运营组', '127.0.0.1', '2026-10-29 09:07:21');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('342', '1', 'BOSS', 'group', 'update', '编辑用户组：测试运营组（改）', '127.0.0.1', '2026-10-29 09:07:21');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('343', '1', 'BOSS', 'group', 'delete', '删除用户组：测试运营组（改）', '127.0.0.1', '2026-10-29 09:07:21');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('344', '2', '内容运营', 'auth', 'login', '账号 editor 登录成功', '127.0.0.1', '2026-10-29 09:07:21');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('345', '1', 'BOSS', 'group', 'create', '新增用户组：自动化测试组1029090721', '127.0.0.1', '2026-10-29 09:07:21');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('346', '1', 'BOSS', 'admin', 'create', '新增管理员：rbac1029090721', '127.0.0.1', '2026-10-29 09:07:21');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('347', '10', 'RBAC测试账号', 'auth', 'login', '账号 rbac1029090721 登录成功', '127.0.0.1', '2026-10-29 09:07:22');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('348', '1', 'BOSS', 'admin', 'delete', '删除管理员：rbac1029090721', '127.0.0.1', '2026-10-29 09:07:22');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('349', '1', 'BOSS', 'group', 'delete', '删除用户组：自动化测试组1029090721', '127.0.0.1', '2026-10-29 09:07:22');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('350', '1', 'BOSS', 'auth', 'logout', '退出登录', '127.0.0.1', '2026-10-29 09:07:23');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('351', '1', 'BOSS', 'auth', 'login', '账号 admin 登录成功', '127.0.0.1', '2026-10-29 09:07:39');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('352', '1', 'BOSS', 'content', 'create', '新增内容：接口自动化测试内容', '127.0.0.1', '2026-10-29 09:07:39');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('353', '1', 'BOSS', 'content', 'update', '编辑内容：接口自动化测试内容（已编辑）', '127.0.0.1', '2026-10-29 09:07:39');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('354', '1', 'BOSS', 'content', 'status', '将内容「接口自动化测试内容（已编辑）」设为已下架', '127.0.0.1', '2026-10-29 09:07:39');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('355', '1', 'BOSS', 'content', 'top', '置顶内容：接口自动化测试内容（已编辑）', '127.0.0.1', '2026-10-29 09:07:39');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('356', '1', 'BOSS', 'content', 'delete', '删除内容：接口自动化测试内容（已编辑）', '127.0.0.1', '2026-10-29 09:07:40');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('357', '1', 'BOSS', 'category', 'create', '新增分类：测试分类', '127.0.0.1', '2026-10-29 09:07:40');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('358', '1', 'BOSS', 'category', 'update', '编辑分类：测试分类（改）', '127.0.0.1', '2026-10-29 09:07:40');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('359', '1', 'BOSS', 'category', 'delete', '删除分类：测试分类（改）', '127.0.0.1', '2026-10-29 09:07:40');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('360', '1', 'BOSS', 'group', 'create', '新增用户组：测试运营组', '127.0.0.1', '2026-10-29 09:07:40');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('361', '1', 'BOSS', 'group', 'authorize', '分配用户组权限：测试运营组', '127.0.0.1', '2026-10-29 09:07:40');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('362', '1', 'BOSS', 'group', 'update', '编辑用户组：测试运营组（改）', '127.0.0.1', '2026-10-29 09:07:40');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('363', '1', 'BOSS', 'group', 'delete', '删除用户组：测试运营组（改）', '127.0.0.1', '2026-10-29 09:07:40');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('364', '2', '内容运营', 'auth', 'login', '账号 editor 登录成功', '127.0.0.1', '2026-10-29 09:07:41');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('365', '1', 'BOSS', 'group', 'create', '新增用户组：自动化测试组1029090741', '127.0.0.1', '2026-10-29 09:07:41');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('366', '1', 'BOSS', 'admin', 'create', '新增管理员：rbac1029090741', '127.0.0.1', '2026-10-29 09:07:41');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('367', '11', 'RBAC测试账号', 'auth', 'login', '账号 rbac1029090741 登录成功', '127.0.0.1', '2026-10-29 09:07:41');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('368', '1', 'BOSS', 'admin', 'delete', '删除管理员：rbac1029090741', '127.0.0.1', '2026-10-29 09:07:42');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('369', '1', 'BOSS', 'group', 'delete', '删除用户组：自动化测试组1029090741', '127.0.0.1', '2026-10-29 09:07:42');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('370', '1', 'BOSS', 'auth', 'logout', '退出登录', '127.0.0.1', '2026-10-29 09:07:42');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('371', '1', 'BOSS', 'auth', 'login', '账号 admin 登录成功', '127.0.0.1', '2026-10-29 09:07:42');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('372', '1', 'BOSS', 'content', 'create', '新增内容：接口自动化测试内容', '127.0.0.1', '2026-10-29 09:07:43');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('373', '1', 'BOSS', 'content', 'update', '编辑内容：接口自动化测试内容（已编辑）', '127.0.0.1', '2026-10-29 09:07:43');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('374', '1', 'BOSS', 'content', 'status', '将内容「接口自动化测试内容（已编辑）」设为已下架', '127.0.0.1', '2026-10-29 09:07:43');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('375', '1', 'BOSS', 'content', 'top', '置顶内容：接口自动化测试内容（已编辑）', '127.0.0.1', '2026-10-29 09:07:43');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('376', '1', 'BOSS', 'content', 'delete', '删除内容：接口自动化测试内容（已编辑）', '127.0.0.1', '2026-10-29 09:07:43');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('377', '1', 'BOSS', 'category', 'create', '新增分类：测试分类', '127.0.0.1', '2026-10-29 09:07:43');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('378', '1', 'BOSS', 'category', 'update', '编辑分类：测试分类（改）', '127.0.0.1', '2026-10-29 09:07:44');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('379', '1', 'BOSS', 'category', 'delete', '删除分类：测试分类（改）', '127.0.0.1', '2026-10-29 09:07:44');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('380', '1', 'BOSS', 'group', 'create', '新增用户组：测试运营组', '127.0.0.1', '2026-10-29 09:07:44');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('381', '1', 'BOSS', 'group', 'authorize', '分配用户组权限：测试运营组', '127.0.0.1', '2026-10-29 09:07:44');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('382', '1', 'BOSS', 'group', 'update', '编辑用户组：测试运营组（改）', '127.0.0.1', '2026-10-29 09:07:44');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('383', '1', 'BOSS', 'group', 'delete', '删除用户组：测试运营组（改）', '127.0.0.1', '2026-10-29 09:07:44');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('384', '2', '内容运营', 'auth', 'login', '账号 editor 登录成功', '127.0.0.1', '2026-10-29 09:07:44');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('385', '1', 'BOSS', 'group', 'create', '新增用户组：自动化测试组1029090745', '127.0.0.1', '2026-10-29 09:07:45');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('386', '1', 'BOSS', 'admin', 'create', '新增管理员：rbac1029090745', '127.0.0.1', '2026-10-29 09:07:45');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('387', '12', 'RBAC测试账号', 'auth', 'login', '账号 rbac1029090745 登录成功', '127.0.0.1', '2026-10-29 09:07:45');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('388', '1', 'BOSS', 'admin', 'delete', '删除管理员：rbac1029090745', '127.0.0.1', '2026-10-29 09:07:45');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('389', '1', 'BOSS', 'group', 'delete', '删除用户组：自动化测试组1029090745', '127.0.0.1', '2026-10-29 09:07:45');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('390', '1', 'BOSS', 'auth', 'logout', '退出登录', '127.0.0.1', '2026-10-29 09:07:46');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('391', '1', 'BOSS', 'auth', 'logout', '退出登录', '127.0.0.1', '2026-10-29 09:09:38');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('392', '1', 'BOSS', 'auth', 'login', '账号 admin 登录成功', '127.0.0.1', '2026-10-29 09:09:40');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('393', '1', 'BOSS', 'admin', 'update', '编辑管理员：editor', '127.0.0.1', '2026-10-29 09:10:48');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('394', '1', 'BOSS', 'admin', 'update', '编辑管理员：editor', '127.0.0.1', '2026-10-29 09:10:52');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('395', '1', 'BOSS', 'auth', 'login', '账号 admin 登录成功', '127.0.0.1', '2026-10-29 09:14:26');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('396', '1', 'BOSS', 'content', 'create', '新增内容：接口自动化测试内容', '127.0.0.1', '2026-10-29 09:14:27');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('397', '1', 'BOSS', 'content', 'update', '编辑内容：接口自动化测试内容（已编辑）', '127.0.0.1', '2026-10-29 09:14:27');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('398', '1', 'BOSS', 'content', 'status', '将内容「接口自动化测试内容（已编辑）」设为已下架', '127.0.0.1', '2026-10-29 09:14:27');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('399', '1', 'BOSS', 'content', 'top', '置顶内容：接口自动化测试内容（已编辑）', '127.0.0.1', '2026-10-29 09:14:27');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('400', '1', 'BOSS', 'content', 'delete', '删除内容：接口自动化测试内容（已编辑）', '127.0.0.1', '2026-10-29 09:14:27');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('401', '1', 'BOSS', 'category', 'create', '新增分类：测试分类', '127.0.0.1', '2026-10-29 09:14:27');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('402', '1', 'BOSS', 'category', 'update', '编辑分类：测试分类（改）', '127.0.0.1', '2026-10-29 09:14:27');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('403', '1', 'BOSS', 'category', 'delete', '删除分类：测试分类（改）', '127.0.0.1', '2026-10-29 09:14:27');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('404', '1', 'BOSS', 'group', 'create', '新增用户组：测试运营组', '127.0.0.1', '2026-10-29 09:14:27');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('405', '1', 'BOSS', 'group', 'authorize', '分配用户组权限：测试运营组', '127.0.0.1', '2026-10-29 09:14:28');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('406', '1', 'BOSS', 'group', 'update', '编辑用户组：测试运营组（改）', '127.0.0.1', '2026-10-29 09:14:28');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('407', '1', 'BOSS', 'group', 'delete', '删除用户组：测试运营组（改）', '127.0.0.1', '2026-10-29 09:14:28');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('408', '2', '内容运营', 'auth', 'login', '账号 editor 登录成功', '127.0.0.1', '2026-10-29 09:14:28');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('409', '1', 'BOSS', 'group', 'create', '新增用户组：自动化测试组1029091428', '127.0.0.1', '2026-10-29 09:14:28');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('410', '1', 'BOSS', 'admin', 'create', '新增管理员：rbac1029091428', '127.0.0.1', '2026-10-29 09:14:28');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('411', '13', 'RBAC测试账号', 'auth', 'login', '账号 rbac1029091428 登录成功', '127.0.0.1', '2026-10-29 09:14:29');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('412', '1', 'BOSS', 'admin', 'delete', '删除管理员：rbac1029091428', '127.0.0.1', '2026-10-29 09:14:29');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('413', '1', 'BOSS', 'group', 'delete', '删除用户组：自动化测试组1029091428', '127.0.0.1', '2026-10-29 09:14:29');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('414', '1', 'BOSS', 'auth', 'logout', '退出登录', '127.0.0.1', '2026-10-29 09:14:30');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('415', '1', 'BOSS', 'auth', 'login', '账号 admin 登录成功', '127.0.0.1', '2026-10-29 09:14:30');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('416', '1', 'BOSS', 'content', 'create', '新增内容：接口自动化测试内容', '127.0.0.1', '2026-10-29 09:14:30');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('417', '1', 'BOSS', 'content', 'update', '编辑内容：接口自动化测试内容（已编辑）', '127.0.0.1', '2026-10-29 09:14:30');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('418', '1', 'BOSS', 'content', 'status', '将内容「接口自动化测试内容（已编辑）」设为已下架', '127.0.0.1', '2026-10-29 09:14:30');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('419', '1', 'BOSS', 'content', 'top', '置顶内容：接口自动化测试内容（已编辑）', '127.0.0.1', '2026-10-29 09:14:30');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('420', '1', 'BOSS', 'content', 'delete', '删除内容：接口自动化测试内容（已编辑）', '127.0.0.1', '2026-10-29 09:14:31');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('421', '1', 'BOSS', 'category', 'create', '新增分类：测试分类', '127.0.0.1', '2026-10-29 09:14:31');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('422', '1', 'BOSS', 'category', 'update', '编辑分类：测试分类（改）', '127.0.0.1', '2026-10-29 09:14:31');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('423', '1', 'BOSS', 'category', 'delete', '删除分类：测试分类（改）', '127.0.0.1', '2026-10-29 09:14:31');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('424', '1', 'BOSS', 'group', 'create', '新增用户组：测试运营组', '127.0.0.1', '2026-10-29 09:14:31');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('425', '1', 'BOSS', 'group', 'authorize', '分配用户组权限：测试运营组', '127.0.0.1', '2026-10-29 09:14:31');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('426', '1', 'BOSS', 'group', 'update', '编辑用户组：测试运营组（改）', '127.0.0.1', '2026-10-29 09:14:31');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('427', '1', 'BOSS', 'group', 'delete', '删除用户组：测试运营组（改）', '127.0.0.1', '2026-10-29 09:14:31');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('428', '2', '内容运营', 'auth', 'login', '账号 editor 登录成功', '127.0.0.1', '2026-10-29 09:14:32');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('429', '1', 'BOSS', 'group', 'create', '新增用户组：自动化测试组1029091432', '127.0.0.1', '2026-10-29 09:14:32');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('430', '1', 'BOSS', 'admin', 'create', '新增管理员：rbac1029091432', '127.0.0.1', '2026-10-29 09:14:32');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('431', '14', 'RBAC测试账号', 'auth', 'login', '账号 rbac1029091432 登录成功', '127.0.0.1', '2026-10-29 09:14:32');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('432', '1', 'BOSS', 'admin', 'delete', '删除管理员：rbac1029091432', '127.0.0.1', '2026-10-29 09:14:33');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('433', '1', 'BOSS', 'group', 'delete', '删除用户组：自动化测试组1029091432', '127.0.0.1', '2026-10-29 09:14:33');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('434', '1', 'BOSS', 'auth', 'logout', '退出登录', '127.0.0.1', '2026-10-29 09:14:33');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('435', '1', 'BOSS', 'auth', 'login', '账号 admin 登录成功', '127.0.0.1', '2026-10-29 09:24:37');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('436', '1', 'BOSS', 'content', 'create', '新增内容：接口自动化测试内容', '127.0.0.1', '2026-10-29 09:24:38');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('437', '1', 'BOSS', 'content', 'update', '编辑内容：接口自动化测试内容（已编辑）', '127.0.0.1', '2026-10-29 09:24:38');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('438', '1', 'BOSS', 'content', 'status', '将内容「接口自动化测试内容（已编辑）」设为已下架', '127.0.0.1', '2026-10-29 09:24:38');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('439', '1', 'BOSS', 'content', 'top', '置顶内容：接口自动化测试内容（已编辑）', '127.0.0.1', '2026-10-29 09:24:38');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('440', '1', 'BOSS', 'content', 'delete', '删除内容：接口自动化测试内容（已编辑）', '127.0.0.1', '2026-10-29 09:24:38');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('441', '1', 'BOSS', 'category', 'create', '新增分类：测试分类', '127.0.0.1', '2026-10-29 09:24:39');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('442', '1', 'BOSS', 'category', 'update', '编辑分类：测试分类（改）', '127.0.0.1', '2026-10-29 09:24:39');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('443', '1', 'BOSS', 'category', 'delete', '删除分类：测试分类（改）', '127.0.0.1', '2026-10-29 09:24:39');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('444', '1', 'BOSS', 'group', 'create', '新增用户组：测试运营组', '127.0.0.1', '2026-10-29 09:24:39');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('445', '1', 'BOSS', 'group', 'authorize', '分配用户组权限：测试运营组', '127.0.0.1', '2026-10-29 09:24:39');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('446', '1', 'BOSS', 'group', 'update', '编辑用户组：测试运营组（改）', '127.0.0.1', '2026-10-29 09:24:39');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('447', '1', 'BOSS', 'group', 'delete', '删除用户组：测试运营组（改）', '127.0.0.1', '2026-10-29 09:24:39');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('448', '2', '内容运营', 'auth', 'login', '账号 editor 登录成功', '127.0.0.1', '2026-10-29 09:24:40');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('449', '1', 'BOSS', 'group', 'create', '新增用户组：自动化测试组1029092440', '127.0.0.1', '2026-10-29 09:24:40');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('450', '1', 'BOSS', 'admin', 'create', '新增管理员：rbac1029092440', '127.0.0.1', '2026-10-29 09:24:40');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('451', '15', 'RBAC测试账号', 'auth', 'login', '账号 rbac1029092440 登录成功', '127.0.0.1', '2026-10-29 09:24:40');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('452', '1', 'BOSS', 'admin', 'delete', '删除管理员：rbac1029092440', '127.0.0.1', '2026-10-29 09:24:41');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('453', '1', 'BOSS', 'group', 'delete', '删除用户组：自动化测试组1029092440', '127.0.0.1', '2026-10-29 09:24:41');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('454', '1', 'BOSS', 'auth', 'logout', '退出登录', '127.0.0.1', '2026-10-29 09:24:41');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('455', '1', 'BOSS', 'auth', 'login', '账号 admin 登录成功', '127.0.0.1', '2026-10-29 09:28:14');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('456', '1', 'BOSS', 'content', 'create', '新增内容：接口自动化测试内容', '127.0.0.1', '2026-10-29 09:28:15');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('457', '1', 'BOSS', 'content', 'update', '编辑内容：接口自动化测试内容（已编辑）', '127.0.0.1', '2026-10-29 09:28:15');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('458', '1', 'BOSS', 'content', 'status', '将内容「接口自动化测试内容（已编辑）」设为已下架', '127.0.0.1', '2026-10-29 09:28:15');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('459', '1', 'BOSS', 'content', 'top', '置顶内容：接口自动化测试内容（已编辑）', '127.0.0.1', '2026-10-29 09:28:15');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('460', '1', 'BOSS', 'content', 'delete', '删除内容：接口自动化测试内容（已编辑）', '127.0.0.1', '2026-10-29 09:28:15');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('461', '1', 'BOSS', 'category', 'create', '新增分类：测试分类', '127.0.0.1', '2026-10-29 09:28:15');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('462', '1', 'BOSS', 'category', 'update', '编辑分类：测试分类（改）', '127.0.0.1', '2026-10-29 09:28:16');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('463', '1', 'BOSS', 'category', 'delete', '删除分类：测试分类（改）', '127.0.0.1', '2026-10-29 09:28:16');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('464', '1', 'BOSS', 'group', 'create', '新增用户组：测试运营组', '127.0.0.1', '2026-10-29 09:28:16');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('465', '1', 'BOSS', 'group', 'authorize', '分配用户组权限：测试运营组', '127.0.0.1', '2026-10-29 09:28:16');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('466', '1', 'BOSS', 'group', 'update', '编辑用户组：测试运营组（改）', '127.0.0.1', '2026-10-29 09:28:16');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('467', '1', 'BOSS', 'group', 'delete', '删除用户组：测试运营组（改）', '127.0.0.1', '2026-10-29 09:28:16');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('468', '2', '内容运营', 'auth', 'login', '账号 editor 登录成功', '127.0.0.1', '2026-10-29 09:28:17');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('469', '1', 'BOSS', 'group', 'create', '新增用户组：自动化测试组1029092817', '127.0.0.1', '2026-10-29 09:28:17');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('470', '1', 'BOSS', 'admin', 'create', '新增管理员：rbac1029092817', '127.0.0.1', '2026-10-29 09:28:17');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('471', '16', 'RBAC测试账号', 'auth', 'login', '账号 rbac1029092817 登录成功', '127.0.0.1', '2026-10-29 09:28:17');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('472', '1', 'BOSS', 'admin', 'delete', '删除管理员：rbac1029092817', '127.0.0.1', '2026-10-29 09:28:17');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('473', '1', 'BOSS', 'group', 'delete', '删除用户组：自动化测试组1029092817', '127.0.0.1', '2026-10-29 09:28:18');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('474', '1', 'BOSS', 'auth', 'logout', '退出登录', '127.0.0.1', '2026-10-29 09:28:18');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('475', '1', 'BOSS', 'group', 'status', '禁用用户组：内容运营', '127.0.0.1', '2026-10-29 09:30:33');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('476', '1', 'BOSS', 'group', 'status', '启用用户组：内容运营', '127.0.0.1', '2026-10-29 09:30:35');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('477', '1', 'BOSS', 'auth', 'login', '账号 admin 登录成功', '127.0.0.1', '2026-10-29 09:34:38');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('478', '1', 'BOSS', 'content', 'create', '新增内容：接口自动化测试内容', '127.0.0.1', '2026-10-29 09:34:38');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('479', '1', 'BOSS', 'content', 'update', '编辑内容：接口自动化测试内容（已编辑）', '127.0.0.1', '2026-10-29 09:34:39');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('480', '1', 'BOSS', 'content', 'status', '将内容「接口自动化测试内容（已编辑）」设为已下架', '127.0.0.1', '2026-10-29 09:34:39');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('481', '1', 'BOSS', 'content', 'top', '置顶内容：接口自动化测试内容（已编辑）', '127.0.0.1', '2026-10-29 09:34:39');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('482', '1', 'BOSS', 'content', 'delete', '删除内容：接口自动化测试内容（已编辑）', '127.0.0.1', '2026-10-29 09:34:39');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('483', '1', 'BOSS', 'category', 'create', '新增分类：测试分类', '127.0.0.1', '2026-10-29 09:34:39');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('484', '1', 'BOSS', 'category', 'update', '编辑分类：测试分类（改）', '127.0.0.1', '2026-10-29 09:34:39');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('485', '1', 'BOSS', 'category', 'delete', '删除分类：测试分类（改）', '127.0.0.1', '2026-10-29 09:34:39');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('486', '1', 'BOSS', 'group', 'create', '新增用户组：测试运营组', '127.0.0.1', '2026-10-29 09:34:39');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('487', '1', 'BOSS', 'group', 'authorize', '分配用户组权限：测试运营组', '127.0.0.1', '2026-10-29 09:34:39');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('488', '1', 'BOSS', 'group', 'update', '编辑用户组：测试运营组（改）', '127.0.0.1', '2026-10-29 09:34:39');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('489', '1', 'BOSS', 'group', 'delete', '删除用户组：测试运营组（改）', '127.0.0.1', '2026-10-29 09:34:40');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('490', '2', '内容运营', 'auth', 'login', '账号 editor 登录成功', '127.0.0.1', '2026-10-29 09:34:40');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('491', '1', 'BOSS', 'group', 'create', '新增用户组：自动化测试组1029093440', '127.0.0.1', '2026-10-29 09:34:40');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('492', '1', 'BOSS', 'admin', 'create', '新增管理员：rbac1029093440', '127.0.0.1', '2026-10-29 09:34:40');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('493', '17', 'RBAC测试账号', 'auth', 'login', '账号 rbac1029093440 登录成功', '127.0.0.1', '2026-10-29 09:34:40');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('494', '1', 'BOSS', 'admin', 'delete', '删除管理员：rbac1029093440', '127.0.0.1', '2026-10-29 09:34:41');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('495', '1', 'BOSS', 'group', 'delete', '删除用户组：自动化测试组1029093440', '127.0.0.1', '2026-10-29 09:34:41');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('496', '1', 'BOSS', 'auth', 'logout', '退出登录', '127.0.0.1', '2026-10-29 09:34:41');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('497', '1', 'BOSS', 'auth', 'logout', '退出登录', '127.0.0.1', '2026-10-29 09:45:25');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('498', '2', '内容运营', 'auth', 'login', '账号 editor 登录成功', '127.0.0.1', '2026-10-29 09:45:28');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('499', '2', '内容运营', 'auth', 'logout', '退出登录', '127.0.0.1', '2026-10-29 09:47:12');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('500', '1', 'BOSS', 'auth', 'login', '账号 admin 登录成功', '127.0.0.1', '2026-10-29 09:47:14');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('501', '1', 'BOSS', 'permission', 'status', '禁用权限菜单：系统管理', '127.0.0.1', '2026-10-29 09:47:22');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('502', '1', 'BOSS', 'permission', 'status', '禁用权限菜单：操作日志', '127.0.0.1', '2026-10-29 09:48:17');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('503', '1', 'BOSS', 'group', 'status', '禁用用户组：内容运营', '127.0.0.1', '2026-10-29 09:48:44');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('504', '1', 'BOSS', 'auth', 'logout', '退出登录', '127.0.0.1', '2026-10-29 09:48:50');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('505', '2', '内容运营', 'auth', 'login', '账号 editor 登录成功', '127.0.0.1', '2026-10-29 09:48:53');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('506', '2', '内容运营', 'auth', 'logout', '退出登录', '127.0.0.1', '2026-10-29 09:49:00');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('507', '1', 'BOSS', 'auth', 'login', '账号 admin 登录成功', '127.0.0.1', '2026-10-29 09:49:02');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('508', '1', 'BOSS', 'group', 'status', '启用用户组：内容运营', '127.0.0.1', '2026-10-29 09:49:06');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('509', '1', 'BOSS', 'auth', 'login', '账号 admin 登录成功', '127.0.0.1', '2026-10-29 09:52:17');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('510', '1', 'BOSS', 'permission', 'status', '禁用权限菜单：批量删除', '127.0.0.1', '2026-10-29 09:52:18');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('511', '1', 'BOSS', 'auth', 'login', '账号 admin 登录成功', '127.0.0.1', '2026-10-29 09:53:06');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('512', '1', 'BOSS', 'permission', 'status', '启用权限菜单：批量删除', '127.0.0.1', '2026-10-29 09:53:07');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('513', '1', 'BOSS', 'auth', 'login', '账号 admin 登录成功', '127.0.0.1', '2026-10-29 09:55:53');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('514', '2', '内容运营', 'auth', 'login', '账号 editor 登录成功', '127.0.0.1', '2026-10-29 09:55:53');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('515', '1', 'BOSS', 'permission', 'status', '禁用权限菜单：置顶操作', '127.0.0.1', '2026-10-29 09:55:53');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('516', '2', '内容运营', 'auth', 'login', '账号 editor 登录成功', '127.0.0.1', '2026-10-29 09:55:53');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('517', '1', 'BOSS', 'permission', 'status', '启用权限菜单：置顶操作', '127.0.0.1', '2026-10-29 09:55:54');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('518', '2', '内容运营', 'auth', 'login', '账号 editor 登录成功', '127.0.0.1', '2026-10-29 09:55:54');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('519', '1', 'BOSS', 'auth', 'login', '账号 admin 登录成功', '127.0.0.1', '2026-10-29 09:57:41');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('520', '1', 'BOSS', 'permission', 'status', '禁用权限菜单：置顶操作', '127.0.0.1', '2026-10-29 09:57:41');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('521', '2', '内容运营', 'auth', 'login', '账号 editor 登录成功', '127.0.0.1', '2026-10-29 09:57:41');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('522', '1', 'BOSS', 'permission', 'status', '启用权限菜单：置顶操作', '127.0.0.1', '2026-10-29 09:57:41');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('523', '2', '内容运营', 'auth', 'login', '账号 editor 登录成功', '127.0.0.1', '2026-10-29 09:57:42');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('524', '1', 'BOSS', 'auth', 'login', '账号 admin 登录成功', '127.0.0.1', '2026-10-29 09:57:51');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('525', '1', 'BOSS', 'content', 'create', '新增内容：接口自动化测试内容', '127.0.0.1', '2026-10-29 09:57:52');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('526', '1', 'BOSS', 'content', 'update', '编辑内容：接口自动化测试内容（已编辑）', '127.0.0.1', '2026-10-29 09:57:52');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('527', '1', 'BOSS', 'content', 'status', '将内容「接口自动化测试内容（已编辑）」设为已下架', '127.0.0.1', '2026-10-29 09:57:52');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('528', '1', 'BOSS', 'content', 'top', '置顶内容：接口自动化测试内容（已编辑）', '127.0.0.1', '2026-10-29 09:57:52');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('529', '1', 'BOSS', 'content', 'delete', '删除内容：接口自动化测试内容（已编辑）', '127.0.0.1', '2026-10-29 09:57:52');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('530', '1', 'BOSS', 'category', 'create', '新增分类：测试分类', '127.0.0.1', '2026-10-29 09:57:53');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('531', '1', 'BOSS', 'category', 'update', '编辑分类：测试分类（改）', '127.0.0.1', '2026-10-29 09:57:53');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('532', '1', 'BOSS', 'category', 'delete', '删除分类：测试分类（改）', '127.0.0.1', '2026-10-29 09:57:53');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('533', '1', 'BOSS', 'group', 'create', '新增用户组：测试运营组', '127.0.0.1', '2026-10-29 09:57:53');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('534', '1', 'BOSS', 'group', 'authorize', '分配用户组权限：测试运营组', '127.0.0.1', '2026-10-29 09:57:53');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('535', '1', 'BOSS', 'group', 'update', '编辑用户组：测试运营组（改）', '127.0.0.1', '2026-10-29 09:57:53');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('536', '1', 'BOSS', 'group', 'delete', '删除用户组：测试运营组（改）', '127.0.0.1', '2026-10-29 09:57:53');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('537', '2', '内容运营', 'auth', 'login', '账号 editor 登录成功', '127.0.0.1', '2026-10-29 09:57:54');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('538', '1', 'BOSS', 'group', 'create', '新增用户组：自动化测试组1029095754', '127.0.0.1', '2026-10-29 09:57:54');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('539', '1', 'BOSS', 'admin', 'create', '新增管理员：rbac1029095754', '127.0.0.1', '2026-10-29 09:57:54');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('540', '18', 'RBAC测试账号', 'auth', 'login', '账号 rbac1029095754 登录成功', '127.0.0.1', '2026-10-29 09:57:54');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('541', '1', 'BOSS', 'admin', 'delete', '删除管理员：rbac1029095754', '127.0.0.1', '2026-10-29 09:57:54');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('542', '1', 'BOSS', 'group', 'delete', '删除用户组：自动化测试组1029095754', '127.0.0.1', '2026-10-29 09:57:55');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('543', '1', 'BOSS', 'auth', 'logout', '退出登录', '127.0.0.1', '2026-10-29 09:57:55');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('544', '1', 'BOSS', 'auth', 'login', '账号 admin 登录成功', '127.0.0.1', '2026-10-29 09:57:55');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('545', '1', 'BOSS', 'content', 'create', '新增内容：接口自动化测试内容', '127.0.0.1', '2026-10-29 09:57:56');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('546', '1', 'BOSS', 'content', 'update', '编辑内容：接口自动化测试内容（已编辑）', '127.0.0.1', '2026-10-29 09:57:56');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('547', '1', 'BOSS', 'content', 'status', '将内容「接口自动化测试内容（已编辑）」设为已下架', '127.0.0.1', '2026-10-29 09:57:56');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('548', '1', 'BOSS', 'content', 'top', '置顶内容：接口自动化测试内容（已编辑）', '127.0.0.1', '2026-10-29 09:57:56');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('549', '1', 'BOSS', 'content', 'delete', '删除内容：接口自动化测试内容（已编辑）', '127.0.0.1', '2026-10-29 09:57:56');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('550', '1', 'BOSS', 'category', 'create', '新增分类：测试分类', '127.0.0.1', '2026-10-29 09:57:56');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('551', '1', 'BOSS', 'category', 'update', '编辑分类：测试分类（改）', '127.0.0.1', '2026-10-29 09:57:56');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('552', '1', 'BOSS', 'category', 'delete', '删除分类：测试分类（改）', '127.0.0.1', '2026-10-29 09:57:56');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('553', '1', 'BOSS', 'group', 'create', '新增用户组：测试运营组', '127.0.0.1', '2026-10-29 09:57:56');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('554', '1', 'BOSS', 'group', 'authorize', '分配用户组权限：测试运营组', '127.0.0.1', '2026-10-29 09:57:57');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('555', '1', 'BOSS', 'group', 'update', '编辑用户组：测试运营组（改）', '127.0.0.1', '2026-10-29 09:57:57');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('556', '1', 'BOSS', 'group', 'delete', '删除用户组：测试运营组（改）', '127.0.0.1', '2026-10-29 09:57:57');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('557', '2', '内容运营', 'auth', 'login', '账号 editor 登录成功', '127.0.0.1', '2026-10-29 09:57:57');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('558', '1', 'BOSS', 'group', 'create', '新增用户组：自动化测试组1029095757', '127.0.0.1', '2026-10-29 09:57:57');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('559', '1', 'BOSS', 'admin', 'create', '新增管理员：rbac1029095757', '127.0.0.1', '2026-10-29 09:57:57');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('560', '19', 'RBAC测试账号', 'auth', 'login', '账号 rbac1029095757 登录成功', '127.0.0.1', '2026-10-29 09:57:58');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('561', '1', 'BOSS', 'admin', 'delete', '删除管理员：rbac1029095757', '127.0.0.1', '2026-10-29 09:57:58');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('562', '1', 'BOSS', 'group', 'delete', '删除用户组：自动化测试组1029095757', '127.0.0.1', '2026-10-29 09:57:58');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('563', '1', 'BOSS', 'auth', 'logout', '退出登录', '127.0.0.1', '2026-10-29 09:57:58');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('564', '1', 'BOSS', 'permission', 'status', '禁用权限菜单：查看列表', '127.0.0.1', '2026-10-29 10:25:05');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('565', '1', 'BOSS', 'permission', 'status', '启用权限菜单：查看列表', '127.0.0.1', '2026-10-29 10:25:06');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('566', '1', 'BOSS', 'auth', 'login', '账号 admin 登录成功', '127.0.0.1', '2026-10-29 12:27:09');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('567', '1', 'BOSS', 'auth', 'login', '账号 admin 登录成功', '127.0.0.1', '2026-10-29 12:27:42');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('568', '1', 'BOSS', 'auth', 'login', '账号 admin 登录成功', '127.0.0.1', '2026-10-29 15:53:00');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('569', '1', 'BOSS', 'permission', 'status', '禁用权限菜单：数据看板', '127.0.0.1', '2026-10-29 15:53:12');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('570', '1', 'BOSS', 'auth', 'logout', '退出登录', '127.0.0.1', '2026-10-29 15:53:24');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('571', '2', '内容运营', 'auth', 'login', '账号 editor 登录成功', '127.0.0.1', '2026-10-29 15:53:28');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('572', '2', '内容运营', 'auth', 'logout', '退出登录', '127.0.0.1', '2026-10-29 15:53:46');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('573', '1', 'BOSS', 'auth', 'login', '账号 admin 登录成功', '127.0.0.1', '2026-10-29 15:53:48');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('574', '1', 'BOSS', 'permission', 'status', '启用权限菜单：数据看板', '127.0.0.1', '2026-10-29 15:54:05');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('575', '1', 'BOSS', 'admin', 'create', '新增管理员：uiq', '127.0.0.1', '2026-10-29 17:35:29');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('576', '1', 'BOSS', 'auth', 'logout', '退出登录', '127.0.0.1', '2026-10-29 17:35:45');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('577', '3', 'adsf', 'auth', 'login', '账号 uiq 登录成功', '127.0.0.1', '2026-10-29 17:35:49');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('578', '3', 'adsf', 'auth', 'logout', '退出登录', '127.0.0.1', '2026-10-29 17:36:03');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('579', '1', 'BOSS', 'auth', 'login', '账号 admin 登录成功', '127.0.0.1', '2026-10-29 17:36:06');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('580', '1', 'BOSS', 'admin', 'delete', '删除管理员：uiq', '127.0.0.1', '2026-10-29 17:36:13');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('581', '1', 'BOSS', 'auth', 'login', '账号 admin 登录成功', '127.0.0.1', '2026-10-29 17:38:13');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('582', '1', 'BOSS', 'content', 'create', '新增内容：接口自动化测试内容', '127.0.0.1', '2026-10-29 17:38:13');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('583', '1', 'BOSS', 'content', 'update', '编辑内容：接口自动化测试内容（已编辑）', '127.0.0.1', '2026-10-29 17:38:14');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('584', '1', 'BOSS', 'content', 'status', '将内容「接口自动化测试内容（已编辑）」设为已下架', '127.0.0.1', '2026-10-29 17:38:14');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('585', '1', 'BOSS', 'content', 'top', '置顶内容：接口自动化测试内容（已编辑）', '127.0.0.1', '2026-10-29 17:38:14');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('586', '1', 'BOSS', 'content', 'delete', '删除内容：接口自动化测试内容（已编辑）', '127.0.0.1', '2026-10-29 17:38:14');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('587', '1', 'BOSS', 'category', 'create', '新增分类：测试分类', '127.0.0.1', '2026-10-29 17:38:14');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('588', '1', 'BOSS', 'category', 'update', '编辑分类：测试分类（改）', '127.0.0.1', '2026-10-29 17:38:14');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('589', '1', 'BOSS', 'category', 'delete', '删除分类：测试分类（改）', '127.0.0.1', '2026-10-29 17:38:14');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('590', '1', 'BOSS', 'group', 'create', '新增用户组：测试运营组', '127.0.0.1', '2026-10-29 17:38:14');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('591', '1', 'BOSS', 'group', 'authorize', '分配用户组权限：测试运营组', '127.0.0.1', '2026-10-29 17:38:15');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('592', '1', 'BOSS', 'group', 'update', '编辑用户组：测试运营组（改）', '127.0.0.1', '2026-10-29 17:38:15');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('593', '1', 'BOSS', 'group', 'delete', '删除用户组：测试运营组（改）', '127.0.0.1', '2026-10-29 17:38:15');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('594', '2', '内容运营', 'auth', 'login', '账号 editor 登录成功', '127.0.0.1', '2026-10-29 17:38:15');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('595', '1', 'BOSS', 'group', 'create', '新增用户组：自动化测试组1029173815', '127.0.0.1', '2026-10-29 17:38:15');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('596', '1', 'BOSS', 'admin', 'create', '新增管理员：rbac1029173815', '127.0.0.1', '2026-10-29 17:38:16');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('597', '1', 'BOSS', 'group', 'create', '新增用户组：禁用组1029173815', '127.0.0.1', '2026-10-29 17:38:16');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('598', '1', 'BOSS', 'group', 'delete', '删除用户组：禁用组1029173815', '127.0.0.1', '2026-10-29 17:38:16');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('599', '4', 'RBAC测试账号', 'auth', 'login', '账号 rbac1029173815 登录成功', '127.0.0.1', '2026-10-29 17:38:16');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('600', '1', 'BOSS', 'admin', 'delete', '删除管理员：rbac1029173815', '127.0.0.1', '2026-10-29 17:38:16');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('601', '1', 'BOSS', 'group', 'delete', '删除用户组：自动化测试组1029173815', '127.0.0.1', '2026-10-29 17:38:17');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('602', '1', 'BOSS', 'auth', 'logout', '退出登录', '127.0.0.1', '2026-10-29 17:38:17');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('603', '1', 'BOSS', 'auth', 'login', '账号 admin 登录成功', '127.0.0.1', '2026-10-29 17:38:38');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('604', '1', 'BOSS', 'content', 'create', '新增内容：接口自动化测试内容', '127.0.0.1', '2026-10-29 17:38:39');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('605', '1', 'BOSS', 'content', 'update', '编辑内容：接口自动化测试内容（已编辑）', '127.0.0.1', '2026-10-29 17:38:39');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('606', '1', 'BOSS', 'content', 'status', '将内容「接口自动化测试内容（已编辑）」设为已下架', '127.0.0.1', '2026-10-29 17:38:39');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('607', '1', 'BOSS', 'content', 'top', '置顶内容：接口自动化测试内容（已编辑）', '127.0.0.1', '2026-10-29 17:38:39');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('608', '1', 'BOSS', 'content', 'delete', '删除内容：接口自动化测试内容（已编辑）', '127.0.0.1', '2026-10-29 17:38:39');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('609', '1', 'BOSS', 'category', 'create', '新增分类：测试分类', '127.0.0.1', '2026-10-29 17:38:39');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('610', '1', 'BOSS', 'category', 'update', '编辑分类：测试分类（改）', '127.0.0.1', '2026-10-29 17:38:39');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('611', '1', 'BOSS', 'category', 'delete', '删除分类：测试分类（改）', '127.0.0.1', '2026-10-29 17:38:40');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('612', '1', 'BOSS', 'group', 'create', '新增用户组：测试运营组', '127.0.0.1', '2026-10-29 17:38:40');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('613', '1', 'BOSS', 'group', 'authorize', '分配用户组权限：测试运营组', '127.0.0.1', '2026-10-29 17:38:40');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('614', '1', 'BOSS', 'group', 'update', '编辑用户组：测试运营组（改）', '127.0.0.1', '2026-10-29 17:38:40');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('615', '1', 'BOSS', 'group', 'delete', '删除用户组：测试运营组（改）', '127.0.0.1', '2026-10-29 17:38:40');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('616', '2', '内容运营', 'auth', 'login', '账号 editor 登录成功', '127.0.0.1', '2026-10-29 17:38:40');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('617', '1', 'BOSS', 'group', 'create', '新增用户组：自动化测试组1029173841', '127.0.0.1', '2026-10-29 17:38:41');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('618', '1', 'BOSS', 'admin', 'create', '新增管理员：rbac1029173841', '127.0.0.1', '2026-10-29 17:38:41');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('619', '1', 'BOSS', 'group', 'create', '新增用户组：禁用组1029173841', '127.0.0.1', '2026-10-29 17:38:41');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('620', '1', 'BOSS', 'group', 'delete', '删除用户组：禁用组1029173841', '127.0.0.1', '2026-10-29 17:38:41');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('621', '5', 'RBAC测试账号', 'auth', 'login', '账号 rbac1029173841 登录成功', '127.0.0.1', '2026-10-29 17:38:41');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('622', '1', 'BOSS', 'admin', 'delete', '删除管理员：rbac1029173841', '127.0.0.1', '2026-10-29 17:38:42');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('623', '1', 'BOSS', 'group', 'delete', '删除用户组：自动化测试组1029173841', '127.0.0.1', '2026-10-29 17:38:42');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('624', '1', 'BOSS', 'auth', 'logout', '退出登录', '127.0.0.1', '2026-10-29 17:38:42');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('625', '1', 'BOSS', 'auth', 'login', '账号 admin 登录成功', '127.0.0.1', '2026-10-29 17:38:43');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('626', '1', 'BOSS', 'content', 'create', '新增内容：接口自动化测试内容', '127.0.0.1', '2026-10-29 17:38:43');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('627', '1', 'BOSS', 'content', 'update', '编辑内容：接口自动化测试内容（已编辑）', '127.0.0.1', '2026-10-29 17:38:43');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('628', '1', 'BOSS', 'content', 'status', '将内容「接口自动化测试内容（已编辑）」设为已下架', '127.0.0.1', '2026-10-29 17:38:43');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('629', '1', 'BOSS', 'content', 'top', '置顶内容：接口自动化测试内容（已编辑）', '127.0.0.1', '2026-10-29 17:38:43');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('630', '1', 'BOSS', 'content', 'delete', '删除内容：接口自动化测试内容（已编辑）', '127.0.0.1', '2026-10-29 17:38:43');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('631', '1', 'BOSS', 'category', 'create', '新增分类：测试分类', '127.0.0.1', '2026-10-29 17:38:44');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('632', '1', 'BOSS', 'category', 'update', '编辑分类：测试分类（改）', '127.0.0.1', '2026-10-29 17:38:44');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('633', '1', 'BOSS', 'category', 'delete', '删除分类：测试分类（改）', '127.0.0.1', '2026-10-29 17:38:44');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('634', '1', 'BOSS', 'group', 'create', '新增用户组：测试运营组', '127.0.0.1', '2026-10-29 17:38:44');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('635', '1', 'BOSS', 'group', 'authorize', '分配用户组权限：测试运营组', '127.0.0.1', '2026-10-29 17:38:44');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('636', '1', 'BOSS', 'group', 'update', '编辑用户组：测试运营组（改）', '127.0.0.1', '2026-10-29 17:38:44');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('637', '1', 'BOSS', 'group', 'delete', '删除用户组：测试运营组（改）', '127.0.0.1', '2026-10-29 17:38:44');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('638', '2', '内容运营', 'auth', 'login', '账号 editor 登录成功', '127.0.0.1', '2026-10-29 17:38:45');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('639', '1', 'BOSS', 'group', 'create', '新增用户组：自动化测试组1029173845', '127.0.0.1', '2026-10-29 17:38:45');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('640', '1', 'BOSS', 'admin', 'create', '新增管理员：rbac1029173845', '127.0.0.1', '2026-10-29 17:38:45');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('641', '1', 'BOSS', 'group', 'create', '新增用户组：禁用组1029173845', '127.0.0.1', '2026-10-29 17:38:45');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('642', '1', 'BOSS', 'group', 'delete', '删除用户组：禁用组1029173845', '127.0.0.1', '2026-10-29 17:38:46');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('643', '6', 'RBAC测试账号', 'auth', 'login', '账号 rbac1029173845 登录成功', '127.0.0.1', '2026-10-29 17:38:46');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('644', '1', 'BOSS', 'admin', 'delete', '删除管理员：rbac1029173845', '127.0.0.1', '2026-10-29 17:38:46');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('645', '1', 'BOSS', 'group', 'delete', '删除用户组：自动化测试组1029173845', '127.0.0.1', '2026-10-29 17:38:46');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('646', '1', 'BOSS', 'auth', 'logout', '退出登录', '127.0.0.1', '2026-10-29 17:38:47');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('647', '1', 'BOSS', 'auth', 'login', '账号 admin 登录成功', '127.0.0.1', '2026-10-29 22:04:56');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('648', '1', 'BOSS', 'auth', 'login', '账号 admin 登录成功', '127.0.0.1', '2026-10-29 22:37:53');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('649', '1', 'BOSS', 'content', 'create', '新增内容：XSS 冒烟 223753', '127.0.0.1', '2026-10-29 22:37:54');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('650', '1', 'BOSS', 'content', 'copy', '复制内容：XSS 冒烟 副本', '127.0.0.1', '2026-10-29 22:37:54');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('651', '1', 'BOSS', 'content', 'export', '导出内容 1 篇', '127.0.0.1', '2026-10-29 22:37:54');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('652', '1', 'BOSS', 'content', 'export', '导出内容 1 篇', '127.0.0.1', '2026-10-29 22:37:54');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('653', '1', 'BOSS', 'content', 'delete', '删除内容：XSS 冒烟', '127.0.0.1', '2026-10-29 22:37:54');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('654', '1', 'BOSS', 'content', 'force-delete', '彻底删除内容：XSS 冒烟', '127.0.0.1', '2026-10-29 22:37:54');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('655', '1', 'BOSS', 'content', 'delete', '删除内容：XSS 冒烟 副本', '127.0.0.1', '2026-10-29 22:37:54');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('656', '1', 'BOSS', 'content', 'force-delete', '彻底删除内容：XSS 冒烟 副本', '127.0.0.1', '2026-10-29 22:37:54');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('657', '1', 'BOSS', 'auth', 'login', '账号 admin 登录成功', '127.0.0.1', '2026-10-29 22:39:17');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('658', '1', 'BOSS', 'content', 'export', '导出内容 1 篇', '127.0.0.1', '2026-10-29 22:39:17');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('659', '1', 'BOSS', 'auth', 'login', '账号 admin 登录成功', '127.0.0.1', '2026-10-29 22:40:54');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('660', '1', 'BOSS', 'content', 'create', '新增内容：XSS 冒烟 224054', '127.0.0.1', '2026-10-29 22:40:54');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('661', '1', 'BOSS', 'content', 'copy', '复制内容：XSS 冒烟 副本', '127.0.0.1', '2026-10-29 22:40:54');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('662', '1', 'BOSS', 'content', 'export', '导出内容 1 篇', '127.0.0.1', '2026-10-29 22:40:55');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('663', '1', 'BOSS', 'content', 'export', '导出内容 1 篇', '127.0.0.1', '2026-10-29 22:40:55');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('664', '1', 'BOSS', 'content', 'import', '导入内容 1 篇', '127.0.0.1', '2026-10-29 22:40:55');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('665', '1', 'BOSS', 'tag', 'create', '新增标签：冒烟标签224055', '127.0.0.1', '2026-10-29 22:40:55');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('666', '1', 'BOSS', 'tag', 'delete', '删除标签：冒烟标签224055', '127.0.0.1', '2026-10-29 22:40:55');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('667', '1', 'BOSS', 'content', 'delete', '删除内容：XSS 冒烟', '127.0.0.1', '2026-10-29 22:40:55');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('668', '1', 'BOSS', 'content', 'restore', '恢复内容：XSS 冒烟', '127.0.0.1', '2026-10-29 22:40:55');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('669', '1', 'BOSS', 'content', 'delete', '删除内容：XSS 冒烟', '127.0.0.1', '2026-10-29 22:40:55');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('670', '1', 'BOSS', 'content', 'force-delete', '彻底删除内容：XSS 冒烟', '127.0.0.1', '2026-10-29 22:40:55');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('671', '1', 'BOSS', 'content', 'delete', '删除内容：XSS 冒烟 副本', '127.0.0.1', '2026-10-29 22:40:55');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('672', '1', 'BOSS', 'content', 'force-delete', '彻底删除内容：XSS 冒烟 副本', '127.0.0.1', '2026-10-29 22:40:55');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('673', '1', 'BOSS', 'content', 'delete', '删除内容：冒烟导入-224055', '127.0.0.1', '2026-10-29 22:40:55');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('674', '1', 'BOSS', 'content', 'force-delete', '彻底删除内容：冒烟导入-224055', '127.0.0.1', '2026-10-29 22:40:55');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('675', '1', 'BOSS', 'auth', 'login', '账号 admin 登录成功', '127.0.0.1', '2026-10-29 22:41:22');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('676', '1', 'BOSS', 'attachment', 'upload', '上传图片：smoke.png', '127.0.0.1', '2026-10-29 22:41:23');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('677', '1', 'BOSS', 'content', 'create', '新增内容：XSS 冒烟 224123', '127.0.0.1', '2026-10-29 22:41:23');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('678', '1', 'BOSS', 'content', 'copy', '复制内容：XSS 冒烟 副本', '127.0.0.1', '2026-10-29 22:41:23');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('679', '1', 'BOSS', 'content', 'export', '导出内容 1 篇', '127.0.0.1', '2026-10-29 22:41:23');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('680', '1', 'BOSS', 'content', 'export', '导出内容 1 篇', '127.0.0.1', '2026-10-29 22:41:23');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('681', '1', 'BOSS', 'content', 'import', '导入内容 1 篇', '127.0.0.1', '2026-10-29 22:41:23');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('682', '1', 'BOSS', 'tag', 'create', '新增标签：冒烟标签224123', '127.0.0.1', '2026-10-29 22:41:23');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('683', '1', 'BOSS', 'tag', 'delete', '删除标签：冒烟标签224123', '127.0.0.1', '2026-10-29 22:41:23');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('684', '1', 'BOSS', 'content', 'delete', '删除内容：XSS 冒烟', '127.0.0.1', '2026-10-29 22:41:23');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('685', '1', 'BOSS', 'content', 'restore', '恢复内容：XSS 冒烟', '127.0.0.1', '2026-10-29 22:41:23');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('686', '1', 'BOSS', 'content', 'delete', '删除内容：XSS 冒烟', '127.0.0.1', '2026-10-29 22:41:23');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('687', '1', 'BOSS', 'content', 'force-delete', '彻底删除内容：XSS 冒烟', '127.0.0.1', '2026-10-29 22:41:23');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('688', '1', 'BOSS', 'content', 'delete', '删除内容：XSS 冒烟 副本', '127.0.0.1', '2026-10-29 22:41:23');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('689', '1', 'BOSS', 'content', 'force-delete', '彻底删除内容：XSS 冒烟 副本', '127.0.0.1', '2026-10-29 22:41:23');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('690', '1', 'BOSS', 'attachment', 'delete', '删除素材：smoke.png', '127.0.0.1', '2026-10-29 22:41:23');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('691', '1', 'BOSS', 'content', 'delete', '删除内容：冒烟导入-224123', '127.0.0.1', '2026-10-29 22:41:23');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('692', '1', 'BOSS', 'content', 'force-delete', '彻底删除内容：冒烟导入-224123', '127.0.0.1', '2026-10-29 22:41:23');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('693', '1', 'BOSS', 'content', 'copy', '复制内容：新版编辑器功能预告 副本', '127.0.0.1', '2026-10-29 22:47:27');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('694', '1', 'BOSS', 'content', 'delete', '删除内容：新版编辑器功能预告 副本', '127.0.0.1', '2026-10-29 22:47:31');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('695', '1', 'BOSS', 'content', 'save-template', '将内容「新版编辑器功能预告」设为模板', '127.0.0.1', '2026-10-29 22:47:33');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('696', '1', 'BOSS', 'content', 'cancel-template', '取消模板：新版编辑器功能预告', '127.0.0.1', '2026-10-29 22:47:48');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('697', '1', 'BOSS', 'auth', 'login', '账号 admin 登录成功', '127.0.0.1', '2026-10-29 22:48:11');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('698', '1', 'BOSS', 'attachment', 'upload', '上传图片：ref.png', '127.0.0.1', '2026-10-29 22:48:11');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('699', '1', 'BOSS', 'content', 'create', '新增内容：引用保护 224811', '127.0.0.1', '2026-10-29 22:48:11');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('700', '1', 'BOSS', 'content', 'delete', '删除内容：引用保护 224811', '127.0.0.1', '2026-10-29 22:48:11');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('701', '1', 'BOSS', 'content', 'force-delete', '彻底删除内容：引用保护 224811', '127.0.0.1', '2026-10-29 22:48:11');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('702', '1', 'BOSS', 'attachment', 'delete', '删除素材：ref.png', '127.0.0.1', '2026-10-29 22:48:11');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('703', '1', 'BOSS', 'content', 'create', '新增内容：模板源 224811', '127.0.0.1', '2026-10-29 22:48:11');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('704', '1', 'BOSS', 'content', 'save-template', '将内容「模板源 224811」设为模板', '127.0.0.1', '2026-10-29 22:48:12');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('705', '1', 'BOSS', 'content', 'use-template', '用模板「模板源 224811」新建内容', '127.0.0.1', '2026-10-29 22:48:12');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('706', '1', 'BOSS', 'content', 'cancel-template', '取消模板：模板源 224811', '127.0.0.1', '2026-10-29 22:48:12');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('707', '1', 'BOSS', 'content', 'delete', '删除内容：模板源 224811', '127.0.0.1', '2026-10-29 22:48:12');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('708', '1', 'BOSS', 'content', 'force-delete', '彻底删除内容：模板源 224811', '127.0.0.1', '2026-10-29 22:48:12');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('709', '1', 'BOSS', 'content', 'delete', '删除内容：来自模板 224811', '127.0.0.1', '2026-10-29 22:48:12');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('710', '1', 'BOSS', 'content', 'force-delete', '彻底删除内容：来自模板 224811', '127.0.0.1', '2026-10-29 22:48:12');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('711', '1', 'BOSS', 'auth', 'login', '账号 admin 登录成功', '127.0.0.1', '2026-10-29 22:49:57');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('712', '1', 'BOSS', 'content', 'create', '新增内容：标签筛选测试 224957', '127.0.0.1', '2026-10-29 22:49:57');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('713', '1', 'BOSS', 'content', 'delete', '删除内容：标签筛选测试 224957', '127.0.0.1', '2026-10-29 22:49:57');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('714', '1', 'BOSS', 'content', 'force-delete', '彻底删除内容：标签筛选测试 224957', '127.0.0.1', '2026-10-29 22:49:57');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('715', '1', 'BOSS', 'auth', 'login', '账号 admin 登录成功', '127.0.0.1', '2026-10-29 22:50:50');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('716', '1', 'BOSS', 'content', 'create', '新增内容：标签筛选测试 225050', '127.0.0.1', '2026-10-29 22:50:50');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('717', '1', 'BOSS', 'content', 'delete', '删除内容：标签筛选测试 225050', '127.0.0.1', '2026-10-29 22:50:50');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('718', '1', 'BOSS', 'content', 'force-delete', '彻底删除内容：标签筛选测试 225050', '127.0.0.1', '2026-10-29 22:50:50');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('719', '1', 'BOSS', 'auth', 'login', '账号 admin 登录成功', '127.0.0.1', '2026-10-29 22:51:08');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('720', '1', 'BOSS', 'attachment', 'upload', '上传图片：ref.png', '127.0.0.1', '2026-10-29 22:51:08');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('721', '1', 'BOSS', 'content', 'create', '新增内容：引用保护 225108', '127.0.0.1', '2026-10-29 22:51:08');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('722', '1', 'BOSS', 'content', 'delete', '删除内容：引用保护 225108', '127.0.0.1', '2026-10-29 22:51:08');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('723', '1', 'BOSS', 'content', 'force-delete', '彻底删除内容：引用保护 225108', '127.0.0.1', '2026-10-29 22:51:08');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('724', '1', 'BOSS', 'attachment', 'delete', '删除素材：ref.png', '127.0.0.1', '2026-10-29 22:51:08');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('725', '1', 'BOSS', 'content', 'create', '新增内容：模板源 225108', '127.0.0.1', '2026-10-29 22:51:08');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('726', '1', 'BOSS', 'content', 'save-template', '将内容「模板源 225108」设为模板', '127.0.0.1', '2026-10-29 22:51:08');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('727', '1', 'BOSS', 'content', 'use-template', '用模板「模板源 225108」新建内容', '127.0.0.1', '2026-10-29 22:51:08');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('728', '1', 'BOSS', 'content', 'cancel-template', '取消模板：模板源 225108', '127.0.0.1', '2026-10-29 22:51:08');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('729', '1', 'BOSS', 'content', 'delete', '删除内容：模板源 225108', '127.0.0.1', '2026-10-29 22:51:08');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('730', '1', 'BOSS', 'content', 'force-delete', '彻底删除内容：模板源 225108', '127.0.0.1', '2026-10-29 22:51:08');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('731', '1', 'BOSS', 'content', 'delete', '删除内容：来自模板 225108', '127.0.0.1', '2026-10-29 22:51:08');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('732', '1', 'BOSS', 'content', 'force-delete', '彻底删除内容：来自模板 225108', '127.0.0.1', '2026-10-29 22:51:08');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('733', '1', 'BOSS', 'auth', 'login', '账号 admin 登录成功', '127.0.0.1', '2026-10-29 22:54:24');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('734', '1', 'BOSS', 'content', 'export', '导出内容 12 篇', '127.0.0.1', '2026-10-29 22:54:25');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('735', '1', 'BOSS', 'attachment', 'upload', '上传图片：perm.png', '127.0.0.1', '2026-10-29 22:54:25');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('736', '1', 'BOSS', 'attachment', 'delete', '删除素材：perm.png', '127.0.0.1', '2026-10-29 22:54:25');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('737', '2', '内容运营', 'auth', 'login', '账号 editor 登录成功', '127.0.0.1', '2026-10-29 22:54:25');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('738', '2', '内容运营', 'content', 'export', '导出内容 12 篇', '127.0.0.1', '2026-10-29 22:54:25');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('739', '2', '内容运营', 'attachment', 'upload', '上传图片：perm.png', '127.0.0.1', '2026-10-29 22:54:25');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('740', '2', '内容运营', 'attachment', 'delete', '删除素材：perm.png', '127.0.0.1', '2026-10-29 22:54:25');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('741', '7', '权限回归临时账号', 'auth', 'login', '账号 perm_viewer 登录成功', '127.0.0.1', '2026-10-29 22:56:09');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('742', '1', 'BOSS', 'auth', 'login', '账号 admin 登录成功', '127.0.0.1', '2026-10-30 09:49:23');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('743', '1', 'BOSS', 'content', 'create', '新增内容：净化回归 094923', '127.0.0.1', '2026-10-30 09:49:23');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('744', '1', 'BOSS', 'content', 'export', '导出内容 1 篇', '127.0.0.1', '2026-10-30 09:49:23');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('745', '1', 'BOSS', 'content', 'delete', '删除内容：净化回归 094923', '127.0.0.1', '2026-10-30 09:49:23');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('746', '1', 'BOSS', 'content', 'force-delete', '彻底删除内容：净化回归 094923', '127.0.0.1', '2026-10-30 09:49:23');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('747', '1', 'BOSS', 'auth', 'login', '账号 admin 登录成功', '127.0.0.1', '2026-10-30 09:50:17');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('748', '1', 'BOSS', 'auth', 'login', '账号 admin 登录成功', '127.0.0.1', '2026-10-30 09:51:53');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('749', '1', 'BOSS', 'content', 'force-delete', '彻底删除内容：新版编辑器功能预告 副本', '127.0.0.1', '2026-10-30 09:51:54');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('750', '1', 'BOSS', 'auth', 'logout', '退出登录', '127.0.0.1', '2026-10-30 10:10:57');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('751', '1', 'BOSS', 'auth', 'login', '账号 admin 登录成功', '127.0.0.1', '2026-10-30 10:11:00');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('752', '2', '内容运营', 'auth', 'login', '账号 editor 登录成功', '127.0.0.1', '2026-10-30 10:14:07');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('753', '1', 'BOSS', 'auth', 'login', '账号 admin 登录成功', '127.0.0.1', '2026-10-30 10:22:48');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('754', '1', 'BOSS', 'content', 'create', '新增内容：接口自动化测试内容', '127.0.0.1', '2026-10-30 10:22:48');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('755', '1', 'BOSS', 'content', 'update', '编辑内容：接口自动化测试内容（已编辑）', '127.0.0.1', '2026-10-30 10:22:49');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('756', '1', 'BOSS', 'content', 'status', '将内容「接口自动化测试内容（已编辑）」设为已下架', '127.0.0.1', '2026-10-30 10:22:49');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('757', '1', 'BOSS', 'content', 'top', '置顶内容：接口自动化测试内容（已编辑）', '127.0.0.1', '2026-10-30 10:22:49');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('758', '1', 'BOSS', 'content', 'delete', '删除内容：接口自动化测试内容（已编辑）', '127.0.0.1', '2026-10-30 10:22:49');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('759', '1', 'BOSS', 'category', 'create', '新增分类：测试分类', '127.0.0.1', '2026-10-30 10:22:49');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('760', '1', 'BOSS', 'category', 'update', '编辑分类：测试分类（改）', '127.0.0.1', '2026-10-30 10:22:49');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('761', '1', 'BOSS', 'category', 'delete', '删除分类：测试分类（改）', '127.0.0.1', '2026-10-30 10:22:49');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('762', '1', 'BOSS', 'group', 'create', '新增用户组：测试运营组', '127.0.0.1', '2026-10-30 10:22:49');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('763', '1', 'BOSS', 'group', 'authorize', '分配用户组权限：测试运营组', '127.0.0.1', '2026-10-30 10:22:49');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('764', '1', 'BOSS', 'group', 'update', '编辑用户组：测试运营组（改）', '127.0.0.1', '2026-10-30 10:22:50');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('765', '1', 'BOSS', 'group', 'delete', '删除用户组：测试运营组（改）', '127.0.0.1', '2026-10-30 10:22:50');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('766', '2', '内容运营', 'auth', 'login', '账号 editor 登录成功', '127.0.0.1', '2026-10-30 10:22:50');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('767', '1', 'BOSS', 'group', 'create', '新增用户组：自动化测试组1030102250', '127.0.0.1', '2026-10-30 10:22:50');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('768', '1', 'BOSS', 'admin', 'create', '新增管理员：rbac1030102250', '127.0.0.1', '2026-10-30 10:22:50');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('769', '1', 'BOSS', 'group', 'create', '新增用户组：禁用组1030102250', '127.0.0.1', '2026-10-30 10:22:51');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('770', '1', 'BOSS', 'group', 'delete', '删除用户组：禁用组1030102250', '127.0.0.1', '2026-10-30 10:22:51');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('771', '8', 'RBAC测试账号', 'auth', 'login', '账号 rbac1030102250 登录成功', '127.0.0.1', '2026-10-30 10:22:51');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('772', '1', 'BOSS', 'admin', 'delete', '删除管理员：rbac1030102250', '127.0.0.1', '2026-10-30 10:22:51');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('773', '1', 'BOSS', 'group', 'delete', '删除用户组：自动化测试组1030102250', '127.0.0.1', '2026-10-30 10:22:51');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('774', '1', 'BOSS', 'auth', 'logout', '退出登录', '127.0.0.1', '2026-10-30 10:22:52');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('775', '1', 'BOSS', 'auth', 'login', '账号 admin 登录成功', '127.0.0.1', '2026-10-30 10:22:52');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('776', '2', '内容运营', 'auth', 'login', '账号 editor 登录成功', '127.0.0.1', '2026-10-30 10:22:52');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('777', '1', 'BOSS', 'auth', 'login', '账号 admin 登录成功', '127.0.0.1', '2026-10-30 10:24:01');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('778', '1', 'BOSS', 'auth', 'login', '账号 admin 登录成功', '127.0.0.1', '2026-10-30 10:29:47');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('779', '1', 'BOSS', 'content', 'save-template', '将内容「新版编辑器功能预告」设为模板', '127.0.0.1', '2026-10-30 10:34:03');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('780', '1', 'BOSS', 'content', 'cancel-template', '取消模板：新版编辑器功能预告', '127.0.0.1', '2026-10-30 10:34:05');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('781', '1', 'BOSS', 'attachment', 'upload', '上传图片：16比9.png', '127.0.0.1', '2026-10-30 10:34:44');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('782', '1', 'BOSS', 'attachment', 'delete', '删除素材：16比9.png', '127.0.0.1', '2026-10-30 10:35:10');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('783', '1', 'BOSS', 'attachment', 'upload', '上传图片：16比9.png', '127.0.0.1', '2026-10-30 10:35:14');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('784', '1', 'BOSS', 'attachment', 'upload', '上传图片：16比9.png', '127.0.0.1', '2026-10-30 10:35:49');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('785', '1', 'BOSS', 'content', 'update', '编辑内容：新版编辑器功能预告', '127.0.0.1', '2026-10-30 10:35:55');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('786', '1', 'BOSS', 'content', 'update', '编辑内容：新版编辑器功能预告', '127.0.0.1', '2026-10-30 10:36:00');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('787', '1', 'BOSS', 'attachment', 'delete', '删除素材：16比9.png', '127.0.0.1', '2026-10-30 10:36:08');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('788', '1', 'BOSS', 'attachment', 'delete', '删除素材：16比9.png', '127.0.0.1', '2026-10-30 10:36:09');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('789', '1', 'BOSS', 'content', 'copy', '复制内容：新版编辑器功能预告 副本', '127.0.0.1', '2026-10-30 10:37:02');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('790', '1', 'BOSS', 'content', 'delete', '删除内容：新版编辑器功能预告 副本', '127.0.0.1', '2026-10-30 10:37:04');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('791', '1', 'BOSS', 'content', 'export', '导出内容 1 篇', '127.0.0.1', '2026-10-30 10:37:34');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('792', '1', 'BOSS', 'auth', 'login', '账号 admin 登录成功', '127.0.0.1', '2026-10-30 11:06:25');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('793', '1', 'BOSS', 'content', 'export', '导出内容 12 篇', '127.0.0.1', '2026-10-30 11:06:26');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('794', '1', 'BOSS', 'content', 'export', '导出内容 12 篇', '127.0.0.1', '2026-10-30 11:06:26');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('795', '1', 'BOSS', 'auth', 'login', '账号 admin 登录成功', '127.0.0.1', '2026-10-30 11:07:35');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('796', '1', 'BOSS', 'content', 'create', '新增内容：回归临时内容', '127.0.0.1', '2026-10-30 11:07:35');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('797', '1', 'BOSS', 'content', 'copy', '复制内容：回归临时内容 副本', '127.0.0.1', '2026-10-30 11:07:35');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('798', '1', 'BOSS', 'content', 'export', '导出内容 1 篇', '127.0.0.1', '2026-10-30 11:07:35');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('799', '1', 'BOSS', 'content', 'export', '导出内容 1 篇', '127.0.0.1', '2026-10-30 11:07:35');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('800', '1', 'BOSS', 'content', 'delete', '删除内容：回归临时内容', '127.0.0.1', '2026-10-30 11:07:35');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('801', '1', 'BOSS', 'content', 'force-delete', '彻底删除内容：回归临时内容', '127.0.0.1', '2026-10-30 11:07:35');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('802', '1', 'BOSS', 'content', 'delete', '删除内容：回归临时内容 副本', '127.0.0.1', '2026-10-30 11:07:35');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('803', '1', 'BOSS', 'content', 'force-delete', '彻底删除内容：回归临时内容 副本', '127.0.0.1', '2026-10-30 11:07:35');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('804', '1', 'BOSS', 'auth', 'logout', '退出登录', '127.0.0.1', '2026-10-30 11:23:14');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('805', '1', 'BOSS', 'auth', 'login', '账号 admin 登录成功', '127.0.0.1', '2026-10-30 11:23:15');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('806', '1', 'BOSS', 'content', 'export', '导出内容 12 篇', '127.0.0.1', '2026-10-30 11:23:36');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('807', '1', 'BOSS', 'content', 'export', '导出内容 12 篇', '127.0.0.1', '2026-10-30 11:23:45');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('808', '1', 'BOSS', 'content', 'copy', '复制内容：新版编辑器功能预告 副本', '127.0.0.1', '2026-10-30 11:23:56');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('809', '1', 'BOSS', 'content', 'copy', '复制内容：新版编辑器功能预告 副本 副本', '127.0.0.1', '2026-10-30 11:24:03');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('810', '1', 'BOSS', 'content', 'delete', '删除内容：新版编辑器功能预告 副本 副本', '127.0.0.1', '2026-10-30 11:24:04');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('811', '1', 'BOSS', 'content', 'delete', '删除内容：新版编辑器功能预告 副本', '127.0.0.1', '2026-10-30 11:24:06');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('812', '1', 'BOSS', 'auth', 'logout', '退出登录', '127.0.0.1', '2026-10-30 11:26:46');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('813', '1', 'BOSS', 'auth', 'login', '账号 admin 登录成功', '127.0.0.1', '2026-10-30 11:26:47');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('814', '1', 'BOSS', 'attachment', 'upload', '上传图片：16比9.png', '127.0.0.1', '2026-10-30 11:32:36');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('815', '1', 'BOSS', 'content', 'update', '编辑内容：新版编辑器功能预告', '127.0.0.1', '2026-10-30 11:32:38');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('816', '1', 'BOSS', 'content', 'delete', '删除内容：新版编辑器功能预告', '127.0.0.1', '2026-10-30 11:32:46');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('817', '1', 'BOSS', 'attachment', 'upload', '上传图片：16比9.png', '127.0.0.1', '2026-10-30 11:33:32');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('818', '1', 'BOSS', 'attachment', 'upload', '上传图片：16比9.png', '127.0.0.1', '2026-10-30 11:37:25');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('819', '1', 'BOSS', 'attachment', 'delete', '删除素材：16比9.png', '127.0.0.1', '2026-10-30 11:37:33');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('820', '1', 'BOSS', 'attachment', 'delete', '删除素材：16比9.png', '127.0.0.1', '2026-10-30 11:37:34');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('821', '1', 'BOSS', 'content', 'restore', '恢复内容：新版编辑器功能预告', '127.0.0.1', '2026-10-30 11:37:49');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('822', '1', 'BOSS', 'content', 'update', '编辑内容：新版编辑器功能预告', '127.0.0.1', '2026-10-30 11:37:56');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('823', '1', 'BOSS', 'attachment', 'upload', '上传图片：16比9.png', '127.0.0.1', '2026-10-30 11:38:07');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('824', '1', 'BOSS', 'content', 'update', '编辑内容：新版编辑器功能预告', '127.0.0.1', '2026-10-30 11:38:09');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('825', '1', 'BOSS', 'attachment', 'delete', '删除素材：16比9.png', '127.0.0.1', '2026-10-30 11:38:15');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('826', '1', 'BOSS', 'content', 'update', '编辑内容：新版编辑器功能预告', '127.0.0.1', '2026-10-30 12:13:28');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('827', '1', 'BOSS', 'auth', 'login', '账号 admin 登录成功', '127.0.0.1', '2026-10-30 12:16:33');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('828', '1', 'BOSS', 'auth', 'login', '账号 admin 登录成功', '127.0.0.1', '2026-10-30 12:16:48');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('829', '1', 'BOSS', 'attachment', 'upload', '上传图片：test.png', '127.0.0.1', '2026-10-30 12:16:48');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('830', '1', 'BOSS', 'attachment', 'upload', '上传图片：9比16.png', '127.0.0.1', '2026-10-30 12:17:51');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('831', '1', 'BOSS', 'attachment', 'upload', '上传图片：16比9.png', '127.0.0.1', '2026-10-30 12:17:51');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('832', '1', 'BOSS', 'content', 'update', '编辑内容：新版编辑器功能预告', '127.0.0.1', '2026-10-30 12:17:56');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('833', '1', 'BOSS', 'attachment', 'delete', '删除素材：16比9.png', '127.0.0.1', '2026-10-30 12:18:59');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('834', '1', 'BOSS', 'auth', 'login', '账号 admin 登录成功', '127.0.0.1', '2026-10-30 12:20:24');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('835', '1', 'BOSS', 'attachment', 'folder-create', '新增素材分组：回归测试分组', '127.0.0.1', '2026-10-30 12:20:24');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('836', '1', 'BOSS', 'attachment', 'folder-rename', '重命名素材分组：回归测试分组 → 回归测试分组v2', '127.0.0.1', '2026-10-30 12:20:24');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('837', '1', 'BOSS', 'attachment', 'folder-delete', '删除素材分组：回归测试分组v2', '127.0.0.1', '2026-10-30 12:20:24');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('838', '1', 'BOSS', 'auth', 'login', '账号 admin 登录成功', '127.0.0.1', '2026-10-30 12:22:43');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('839', '1', 'BOSS', 'auth', 'login', '账号 admin 登录成功', '127.0.0.1', '2026-10-30 12:23:01');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('840', '2', '内容运营', 'auth', 'login', '账号 editor 登录成功', '127.0.0.1', '2026-10-30 12:24:11');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('841', '2', '内容运营', 'attachment', 'folder-create', '新增素材分组：editor回归分组', '127.0.0.1', '2026-10-30 12:24:11');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('842', '2', '内容运营', 'attachment', 'folder-rename', '重命名素材分组：editor回归分组 → editor分组v2', '127.0.0.1', '2026-10-30 12:24:11');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('843', '2', '内容运营', 'attachment', 'folder-delete', '删除素材分组：editor分组v2', '127.0.0.1', '2026-10-30 12:24:11');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('844', '2', '内容运营', 'auth', 'login', '账号 editor 登录成功', '127.0.0.1', '2026-10-30 12:25:56');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('845', '2', '内容运营', 'attachment', 'upload', '上传图片：test.png', '127.0.0.1', '2026-10-30 12:25:56');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('846', '2', '内容运营', 'attachment', 'delete', '删除素材：test.png', '127.0.0.1', '2026-10-30 12:25:56');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('847', '2', '内容运营', 'auth', 'login', '账号 editor 登录成功', '127.0.0.1', '2026-10-30 12:27:58');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('848', '2', '内容运营', 'attachment', 'upload', '上传图片：t2.png', '127.0.0.1', '2026-10-30 12:27:58');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('849', '2', '内容运营', 'attachment', 'move', '将 1 个素材移动到分组：default', '127.0.0.1', '2026-10-30 12:27:58');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('850', '2', '内容运营', 'attachment', 'move', '将 0 个素材移动到分组：default', '127.0.0.1', '2026-10-30 12:27:58');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('851', '2', '内容运营', 'attachment', 'delete', '删除素材：t2.png', '127.0.0.1', '2026-10-30 12:27:58');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('852', '1', 'BOSS', 'auth', 'login', '账号 admin 登录成功', '127.0.0.1', '2026-10-30 12:29:12');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('853', '1', 'BOSS', 'admin', 'create', '新增管理员：readonly_probe', '127.0.0.1', '2026-10-30 12:29:12');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('854', '9', '只读探针', 'auth', 'login', '账号 readonly_probe 登录成功', '127.0.0.1', '2026-10-30 12:29:12');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('855', '1', 'BOSS', 'admin', 'delete', '删除管理员：readonly_probe', '127.0.0.1', '2026-10-30 12:29:13');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('856', '1', 'BOSS', 'auth', 'logout', '退出登录', '127.0.0.1', '2026-10-30 12:37:24');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('857', '1', 'BOSS', 'auth', 'login', '账号 admin 登录成功', '127.0.0.1', '2026-10-30 12:37:25');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('858', '1', 'BOSS', 'attachment', 'upload', '上传图片：16比9.png', '127.0.0.1', '2026-10-30 12:37:45');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('859', '1', 'BOSS', 'content', 'create', '新增内容：是否', '127.0.0.1', '2026-10-30 12:38:23');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('860', '1', 'BOSS', 'attachment', 'upload', '上传图片：9比16.png', '127.0.0.1', '2026-10-30 12:38:53');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('861', '1', 'BOSS', 'attachment', 'upload', '上传图片：16比9.png', '127.0.0.1', '2026-10-30 12:45:35');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('862', '1', 'BOSS', 'attachment', 'upload', '上传图片：9比16.png', '127.0.0.1', '2026-10-30 12:46:43');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('863', '1', 'BOSS', 'content', 'update', '编辑内容：是否', '127.0.0.1', '2026-10-30 12:46:48');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('864', '1', 'BOSS', 'content', 'update', '编辑内容：是否', '127.0.0.1', '2026-10-30 12:47:16');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('865', '1', 'BOSS', 'content', 'update', '编辑内容：是否', '127.0.0.1', '2026-10-30 12:55:01');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('866', '1', 'BOSS', 'content', 'update', '编辑内容：是否', '127.0.0.1', '2026-10-30 12:55:15');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('867', '1', 'BOSS', 'content', 'update', '编辑内容：MySQL 索引优化实战（草稿）', '127.0.0.1', '2026-10-30 12:56:20');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('868', '1', 'BOSS', 'content', 'update', '编辑内容：快速上手：三步搭建内容站点', '127.0.0.1', '2026-10-30 12:56:45');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('869', '1', 'BOSS', 'content', 'update', '编辑内容：是否', '127.0.0.1', '2026-10-30 12:58:00');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('870', '1', 'BOSS', 'auth', 'login', '账号 admin 登录成功', '127.0.0.1', '2026-10-30 13:03:24');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('871', '1', 'BOSS', 'auth', 'login', '账号 admin 登录成功', '127.0.0.1', '2026-10-30 13:04:06');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('872', '1', 'BOSS', 'content', 'create', '新增内容：版本回归-原', '127.0.0.1', '2026-10-30 13:04:06');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('873', '1', 'BOSS', 'content', 'update', '编辑内容：版本回归-改', '127.0.0.1', '2026-10-30 13:04:06');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('874', '1', 'BOSS', 'auth', 'login', '账号 admin 登录成功', '127.0.0.1', '2026-10-30 13:04:27');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('875', '1', 'BOSS', 'content', 'create', '新增内容：版本回归-原', '127.0.0.1', '2026-10-30 13:04:27');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('876', '1', 'BOSS', 'content', 'update', '编辑内容：版本回归-改', '127.0.0.1', '2026-10-30 13:04:27');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('877', '1', 'BOSS', 'auth', 'login', '账号 admin 登录成功', '127.0.0.1', '2026-10-30 13:05:04');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('878', '1', 'BOSS', 'content', 'create', '新增内容：版本回归-原', '127.0.0.1', '2026-10-30 13:05:04');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('879', '1', 'BOSS', 'content', 'update', '编辑内容：版本回归-改', '127.0.0.1', '2026-10-30 13:05:05');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('880', '1', 'BOSS', 'content', 'rollback', '将内容「版本回归-改」回滚到版本 1', '127.0.0.1', '2026-10-30 13:05:05');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('881', '1', 'BOSS', 'content', 'delete', '删除内容：版本回归-原', '127.0.0.1', '2026-10-30 13:05:05');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('882', '1', 'BOSS', 'content', 'force-delete', '彻底删除内容：版本回归-原', '127.0.0.1', '2026-10-30 13:05:05');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('883', '1', 'BOSS', 'content', 'update', '编辑内容：是否', '127.0.0.1', '2026-10-30 13:07:19');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('884', '1', 'BOSS', 'content', 'rollback', '将内容「是否」回滚到版本 7', '127.0.0.1', '2026-10-30 13:07:38');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('885', '1', 'BOSS', 'content', 'rollback', '将内容「是否」回滚到版本 8', '127.0.0.1', '2026-10-30 13:08:00');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('886', '1', 'BOSS', 'content', 'rollback', '将内容「是否」回滚到版本 9', '127.0.0.1', '2026-10-30 13:08:09');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('887', '1', 'BOSS', 'auth', 'login', '账号 admin 登录成功', '127.0.0.1', '2026-10-30 13:18:48');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('888', '1', 'BOSS', 'content', 'create', '新增内容：版本下线冒烟', '127.0.0.1', '2026-10-30 13:18:48');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('889', '1', 'BOSS', 'content', 'update', '编辑内容：版本下线冒烟-改', '127.0.0.1', '2026-10-30 13:18:48');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('890', '1', 'BOSS', 'content', 'delete', '删除内容：版本下线冒烟-自动保存', '127.0.0.1', '2026-10-30 13:18:48');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('891', '1', 'BOSS', 'content', 'force-delete', '彻底删除内容：版本下线冒烟-自动保存', '127.0.0.1', '2026-10-30 13:18:48');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('892', '1', 'BOSS', 'auth', 'login', '账号 admin 登录成功', '127.0.0.1', '2026-10-30 13:26:37');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('893', '1', 'BOSS', 'content', 'create', '新增内容：删列后冒烟', '127.0.0.1', '2026-10-30 13:26:37');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('894', '1', 'BOSS', 'content', 'update', '编辑内容：删列后冒烟-改', '127.0.0.1', '2026-10-30 13:26:37');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('895', '1', 'BOSS', 'content', 'copy', '复制内容：删列后冒烟-副本', '127.0.0.1', '2026-10-30 13:26:37');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('896', '1', 'BOSS', 'content', 'delete', '删除内容：删列后冒烟-自动保存', '127.0.0.1', '2026-10-30 13:26:37');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('897', '1', 'BOSS', 'content', 'restore', '恢复内容：删列后冒烟-自动保存', '127.0.0.1', '2026-10-30 13:26:37');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('898', '1', 'BOSS', 'content', 'delete', '删除内容：删列后冒烟-自动保存', '127.0.0.1', '2026-10-30 13:26:37');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('899', '1', 'BOSS', 'content', 'force-delete', '彻底删除内容：删列后冒烟-自动保存', '127.0.0.1', '2026-10-30 13:26:37');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('900', '1', 'BOSS', 'content', 'delete', '删除内容：删列后冒烟-副本', '127.0.0.1', '2026-10-30 13:26:37');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('901', '1', 'BOSS', 'content', 'force-delete', '彻底删除内容：删列后冒烟-副本', '127.0.0.1', '2026-10-30 13:26:37');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('902', '1', 'BOSS', 'content', 'update', '编辑内容：是否', '127.0.0.1', '2026-10-30 13:32:29');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('903', '1', 'BOSS', 'group', 'authorize', '分配用户组权限：内容运营', '127.0.0.1', '2026-10-30 13:33:13');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('904', '1', 'BOSS', 'group', 'authorize', '分配用户组权限：只读访客', '127.0.0.1', '2026-10-30 13:33:24');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('905', '1', 'BOSS', 'auth', 'login', '账号 admin 登录成功', '127.0.0.1', '2026-10-30 13:48:31');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('906', '1', 'BOSS', 'auth', 'logout', '退出登录', '127.0.0.1', '2026-10-30 14:13:46');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('907', '1', 'BOSS', 'auth', 'login', '账号 admin 登录成功', '127.0.0.1', '2026-10-30 14:13:47');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('908', '1', 'BOSS', 'auth', 'login', '账号 admin 登录成功', '127.0.0.1', '2026-10-30 17:33:37');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('909', '1', 'BOSS', 'content', 'copy', '复制内容：版本回归-改 副本', '127.0.0.1', '2026-10-30 17:34:40');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('910', '1', 'BOSS', 'content', 'copy', '复制内容：版本回归-改 副本 副本', '127.0.0.1', '2026-10-30 17:34:41');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('911', '1', 'BOSS', 'content', 'delete', '删除内容：版本回归-改 副本 副本', '127.0.0.1', '2026-10-30 17:34:42');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('912', '1', 'BOSS', 'content', 'delete', '删除内容：版本回归-改 副本', '127.0.0.1', '2026-10-30 17:34:43');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('913', '1', 'BOSS', 'attachment', 'delete', '删除素材：test.png', '127.0.0.1', '2026-10-30 17:34:53');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('914', '1', 'BOSS', 'auth', 'login', '账号 admin 登录成功', '127.0.0.1', '2026-10-30 17:51:17');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('915', '1', 'BOSS', 'category', 'create', '新增分类：人工智能', '127.0.0.1', '2026-10-30 17:51:17');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('916', '1', 'BOSS', 'category', 'create', '新增分类：互联网', '127.0.0.1', '2026-10-30 17:51:17');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('917', '1', 'BOSS', 'category', 'create', '新增分类：医疗健康', '127.0.0.1', '2026-10-30 17:51:17');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('918', '1', 'BOSS', 'category', 'create', '新增分类：民生服务', '127.0.0.1', '2026-10-30 17:51:17');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('919', '1', 'BOSS', 'category', 'create', '新增分类：数字经济', '127.0.0.1', '2026-10-30 17:51:17');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('920', '1', 'BOSS', 'category', 'create', '新增分类：前沿科技', '127.0.0.1', '2026-10-30 17:51:17');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('921', '1', 'BOSS', 'attachment', 'upload', '上传图片：ai-datacenter.png', '127.0.0.1', '2026-10-30 17:51:18');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('922', '1', 'BOSS', 'attachment', 'upload', '上传图片：internet-city.png', '127.0.0.1', '2026-10-30 17:51:19');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('923', '1', 'BOSS', 'attachment', 'upload', '上传图片：smart-hospital.png', '127.0.0.1', '2026-10-30 17:51:19');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('924', '1', 'BOSS', 'attachment', 'upload', '上传图片：elder-care.png', '127.0.0.1', '2026-10-30 17:51:19');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('925', '1', 'BOSS', 'attachment', 'upload', '上传图片：digital-economy.png', '127.0.0.1', '2026-10-30 17:51:19');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('926', '1', 'BOSS', 'attachment', 'upload', '上传图片：ai-robot.png', '127.0.0.1', '2026-10-30 17:51:19');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('927', '1', 'BOSS', 'attachment', 'upload', '上传文件：ai-compute-tour.mp4', '127.0.0.1', '2026-10-30 17:51:19');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('928', '1', 'BOSS', 'attachment', 'upload', '上传文件：smart-hospital-tour.mp4', '127.0.0.1', '2026-10-30 17:51:19');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('929', '1', 'BOSS', 'content', 'create', '新增内容：国产大模型进入\"落地年\"：竞争焦点从参数规模转向场景深度', '127.0.0.1', '2026-10-30 17:51:19');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('930', '1', 'BOSS', 'content', 'create', '新增内容：AI 制药提速：一款候选药物的研发周期到底能压缩多少', '127.0.0.1', '2026-10-30 17:51:19');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('931', '1', 'BOSS', 'content', 'create', '新增内容：平台经济常态化监管下的三条新增长曲线', '127.0.0.1', '2026-10-30 17:51:19');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('932', '1', 'BOSS', 'content', 'create', '新增内容：卫星互联网加速组网，\"空天地一体\"还有多远', '127.0.0.1', '2026-10-30 17:51:19');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('933', '1', 'BOSS', 'content', 'create', '新增内容：智慧医院建设进入深水区：从挂号到诊疗的全流程再造', '127.0.0.1', '2026-10-30 17:51:19');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('934', '1', 'BOSS', 'content', 'create', '新增内容：县域医共体如何让优质医疗资源真正下沉', '127.0.0.1', '2026-10-30 17:51:19');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('935', '1', 'BOSS', 'content', 'create', '新增内容：智慧养老试点观察：技术如何接住服务的\"最后一公里\"', '127.0.0.1', '2026-10-30 17:51:19');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('936', '1', 'BOSS', 'content', 'create', '新增内容：城市更新中的\"15分钟生活圈\"：从规划图走到日常烟火', '127.0.0.1', '2026-10-30 17:51:19');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('937', '1', 'BOSS', 'content', 'create', '新增内容：数据要素市场化：从\"有数据\"到\"用数据\"的跨越', '127.0.0.1', '2026-10-30 17:51:19');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('938', '1', 'BOSS', 'content', 'create', '新增内容：具身智能走向产线：人形机器人的第一份\"正式工作\"', '127.0.0.1', '2026-10-30 17:51:19');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('939', '1', 'BOSS', 'auth', 'login', '账号 admin 登录成功', '127.0.0.1', '2026-10-30 17:53:07');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('940', '1', 'BOSS', 'content', 'update', '编辑内容：国产大模型进入\"落地年\"：竞争焦点从参数规模转向场景深度', '127.0.0.1', '2026-10-30 17:53:07');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('941', '1', 'BOSS', 'content', 'update', '编辑内容：AI 制药提速：一款候选药物的研发周期到底能压缩多少', '127.0.0.1', '2026-10-30 17:53:07');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('942', '1', 'BOSS', 'content', 'update', '编辑内容：平台经济常态化监管下的三条新增长曲线', '127.0.0.1', '2026-10-30 17:53:07');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('943', '1', 'BOSS', 'content', 'update', '编辑内容：卫星互联网加速组网，\"空天地一体\"还有多远', '127.0.0.1', '2026-10-30 17:53:07');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('944', '1', 'BOSS', 'content', 'update', '编辑内容：智慧医院建设进入深水区：从挂号到诊疗的全流程再造', '127.0.0.1', '2026-10-30 17:53:07');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('945', '1', 'BOSS', 'content', 'update', '编辑内容：县域医共体如何让优质医疗资源真正下沉', '127.0.0.1', '2026-10-30 17:53:07');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('946', '1', 'BOSS', 'content', 'update', '编辑内容：智慧养老试点观察：技术如何接住服务的\"最后一公里\"', '127.0.0.1', '2026-10-30 17:53:07');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('947', '1', 'BOSS', 'content', 'update', '编辑内容：城市更新中的\"15分钟生活圈\"：从规划图走到日常烟火', '127.0.0.1', '2026-10-30 17:53:07');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('948', '1', 'BOSS', 'content', 'update', '编辑内容：数据要素市场化：从\"有数据\"到\"用数据\"的跨越', '127.0.0.1', '2026-10-30 17:53:07');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('949', '1', 'BOSS', 'content', 'update', '编辑内容：具身智能走向产线：人形机器人的第一份\"正式工作\"', '127.0.0.1', '2026-10-30 17:53:08');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('950', '1', 'BOSS', 'auth', 'login', '账号 admin 登录成功', '127.0.0.1', '2026-10-30 17:54:25');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('951', '1', 'BOSS', 'auth', 'login', '账号 admin 登录成功', '127.0.0.1', '2026-10-30 17:55:17');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('952', '1', 'BOSS', 'content', 'update', '编辑内容：卫星互联网加速组网，\"空天地一体\"还有多远', '127.0.0.1', '2026-10-30 17:55:17');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('953', '1', 'BOSS', 'content', 'update', '编辑内容：城市更新中的\"15分钟生活圈\"：从规划图走到日常烟火', '127.0.0.1', '2026-10-30 17:55:17');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('954', '1', 'BOSS', 'auth', 'login', '账号 admin 登录成功', '127.0.0.1', '2026-10-30 17:59:06');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('955', '1', 'BOSS', 'content', 'update', '编辑内容：国产大模型进入\"落地年\"：竞争焦点从参数规模转向场景深度', '127.0.0.1', '2026-10-30 17:59:07');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('956', '1', 'BOSS', 'content', 'update', '编辑内容：AI 制药提速：一款候选药物的研发周期到底能压缩多少', '127.0.0.1', '2026-10-30 17:59:07');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('957', '1', 'BOSS', 'content', 'update', '编辑内容：AI 制药提速：一款候选药物的研发周期到底能压缩多少', '127.0.0.1', '2026-10-30 17:59:07');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('958', '1', 'BOSS', 'content', 'create', '新增内容：临时-发布时间回归', '127.0.0.1', '2026-10-30 17:59:07');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('959', '1', 'BOSS', 'content', 'update', '编辑内容：临时-发布时间回归', '127.0.0.1', '2026-10-30 17:59:07');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('960', '1', 'BOSS', 'content', 'delete', '删除内容：临时-发布时间回归', '127.0.0.1', '2026-10-30 17:59:07');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('961', '1', 'BOSS', 'auth', 'login', '账号 admin 登录成功', '127.0.0.1', '2026-10-30 18:01:18');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('962', '1', 'BOSS', 'content', 'update', '编辑内容：国产大模型进入\"落地年\"：竞争焦点从参数规模转向场景深度', '127.0.0.1', '2026-10-30 18:01:18');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('963', '1', 'BOSS', 'content', 'update', '编辑内容：AI 制药提速：一款候选药物的研发周期到底能压缩多少', '127.0.0.1', '2026-10-30 18:01:18');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('964', '1', 'BOSS', 'content', 'update', '编辑内容：平台经济常态化监管下的三条新增长曲线', '127.0.0.1', '2026-10-30 18:01:18');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('965', '1', 'BOSS', 'content', 'update', '编辑内容：卫星互联网加速组网，\"空天地一体\"还有多远', '127.0.0.1', '2026-10-30 18:01:18');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('966', '1', 'BOSS', 'content', 'update', '编辑内容：智慧医院建设进入深水区：从挂号到诊疗的全流程再造', '127.0.0.1', '2026-10-30 18:01:18');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('967', '1', 'BOSS', 'content', 'update', '编辑内容：县域医共体如何让优质医疗资源真正下沉', '127.0.0.1', '2026-10-30 18:01:18');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('968', '1', 'BOSS', 'content', 'update', '编辑内容：智慧养老试点观察：技术如何接住服务的\"最后一公里\"', '127.0.0.1', '2026-10-30 18:01:18');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('969', '1', 'BOSS', 'content', 'update', '编辑内容：城市更新中的\"15分钟生活圈\"：从规划图走到日常烟火', '127.0.0.1', '2026-10-30 18:01:18');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('970', '1', 'BOSS', 'content', 'update', '编辑内容：数据要素市场化：从\"有数据\"到\"用数据\"的跨越', '127.0.0.1', '2026-10-30 18:01:18');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('971', '1', 'BOSS', 'content', 'update', '编辑内容：具身智能走向产线：人形机器人的第一份\"正式工作\"', '127.0.0.1', '2026-10-30 18:01:18');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('972', '1', 'BOSS', 'auth', 'login', '账号 admin 登录成功', '127.0.0.1', '2026-10-30 18:02:23');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('973', '1', 'BOSS', 'attachment', 'delete', '删除素材：16比9.png', '127.0.0.1', '2026-10-30 19:08:32');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('974', '1', 'BOSS', 'attachment', 'delete', '删除素材：9比16.png', '127.0.0.1', '2026-10-30 19:08:38');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('975', '1', 'BOSS', 'attachment', 'delete', '删除素材：16比9.png', '127.0.0.1', '2026-10-30 19:08:39');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('976', '1', 'BOSS', 'attachment', 'batch-delete', '批量删除素材 3 个', '127.0.0.1', '2026-10-30 19:08:44');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('977', '1', 'BOSS', 'auth', 'login', '账号 admin 登录成功', '127.0.0.1', '2026-10-30 19:38:05');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('978', '1', 'BOSS', 'content', 'top', '取消置顶内容：智慧医院建设进入深水区：从挂号到诊疗的全流程再造', '127.0.0.1', '2026-10-30 19:41:07');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('979', '1', 'BOSS', 'content', 'top', '置顶内容：具身智能走向产线：人形机器人的第一份\"正式工作\"', '127.0.0.1', '2026-10-30 19:41:14');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('980', '1', 'BOSS', 'content', 'top', '取消置顶内容：具身智能走向产线：人形机器人的第一份\"正式工作\"', '127.0.0.1', '2026-10-30 19:41:18');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('981', '1', 'BOSS', 'content', 'top', '置顶内容：城市更新中的\"15分钟生活圈\"：从规划图走到日常烟火', '127.0.0.1', '2026-10-30 19:41:21');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('982', '1', 'BOSS', 'content', 'top', '取消置顶内容：城市更新中的\"15分钟生活圈\"：从规划图走到日常烟火', '127.0.0.1', '2026-10-30 19:41:23');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('983', '1', 'BOSS', 'content', 'top', '置顶内容：具身智能走向产线：人形机器人的第一份\"正式工作\"', '127.0.0.1', '2026-10-30 19:41:25');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('984', '1', 'BOSS', 'category', 'status', '禁用分类：人工智能', '127.0.0.1', '2026-10-30 19:49:41');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('985', '1', 'BOSS', 'category', 'status', '启用分类：人工智能', '127.0.0.1', '2026-10-30 19:49:42');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('986', '1', 'BOSS', 'category', 'status', '禁用分类：人工智能', '127.0.0.1', '2026-10-30 19:49:46');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('987', '1', 'BOSS', 'category', 'status', '启用分类：人工智能', '127.0.0.1', '2026-10-30 19:49:58');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('988', '1', 'BOSS', 'category', 'status', '禁用分类：人工智能', '127.0.0.1', '2026-10-30 19:50:08');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('989', '1', 'BOSS', 'category', 'status', '启用分类：人工智能', '127.0.0.1', '2026-10-30 19:50:37');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('990', '1', 'BOSS', 'auth', 'login', '账号 admin 登录成功', '127.0.0.1', '2026-10-30 19:54:06');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('991', '1', 'BOSS', 'category', 'create', '新增分类：临时-空分类', '127.0.0.1', '2026-10-30 19:54:06');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('992', '1', 'BOSS', 'category', 'delete', '删除分类：临时-空分类', '127.0.0.1', '2026-10-30 19:54:06');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('993', '1', 'BOSS', 'auth', 'login', '账号 admin 登录成功', '127.0.0.1', '2026-10-30 19:58:29');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('994', '1', 'BOSS', 'auth', 'login', '账号 admin 登录成功', '127.0.0.1', '2026-10-30 19:59:30');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('995', '1', 'BOSS', 'category', 'create', '新增分类：临时-空分类', '127.0.0.1', '2026-10-30 19:59:30');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('996', '1', 'BOSS', 'category', 'delete', '删除分类：临时-空分类', '127.0.0.1', '2026-10-30 19:59:30');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('997', '1', 'BOSS', 'auth', 'login', '账号 admin 登录成功', '127.0.0.1', '2026-10-30 20:07:00');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('998', '1', 'BOSS', 'category', 'status', '禁用分类：前沿科技', '127.0.0.1', '2026-10-30 20:07:00');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('999', '1', 'BOSS', 'content', 'update', '编辑内容：具身智能走向产线：人形机器人的第一份\"正式工作\"', '127.0.0.1', '2026-10-30 20:07:00');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1000', '1', 'BOSS', 'category', 'status', '启用分类：前沿科技', '127.0.0.1', '2026-10-30 20:07:01');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1001', '1', 'BOSS', 'category', 'status', '禁用分类：人工智能', '127.0.0.1', '2026-10-30 20:17:28');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1002', '1', 'BOSS', 'category', 'status', '启用分类：人工智能', '127.0.0.1', '2026-10-30 20:17:39');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1003', '1', 'BOSS', 'auth', 'login', '账号 admin 登录成功', '127.0.0.1', '2026-10-30 22:33:58');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1004', '1', 'BOSS', 'auth', 'login', '账号 admin 登录成功', '127.0.0.1', '2026-10-31 08:43:50');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1005', '1', 'BOSS', 'auth', 'logout', '退出登录', '127.0.0.1', '2026-10-31 08:43:56');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1006', '1', 'BOSS', 'auth', 'login', '账号 admin 登录成功', '127.0.0.1', '2026-10-31 08:43:58');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1007', '1', 'BOSS', 'tag', 'update', '编辑标签：机器人', '127.0.0.1', '2026-10-31 09:12:41');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1008', '1', 'BOSS', 'tag', 'update', '编辑标签：机器人', '127.0.0.1', '2026-10-31 09:12:55');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1009', '1', 'BOSS', 'tag', 'update', '编辑标签：智慧城市', '127.0.0.1', '2026-10-31 09:13:49');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1010', '1', 'BOSS', 'tag', 'update', '编辑标签：智慧城市', '127.0.0.1', '2026-10-31 09:14:41');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1011', '10', '探针管理员', 'auth', 'login', '账号 probe_admin_1031093852 登录成功', '127.0.0.1', '2026-10-31 09:38:53');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1012', '11', '探针管理员', 'auth', 'login', '账号 probe_admin_1031093937 登录成功', '127.0.0.1', '2026-10-31 09:39:37');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1013', '12', '开放API探针管理员', 'auth', 'login', '账号 probe_open_admin_1031101047 登录成功', '127.0.0.1', '2026-10-31 10:10:48');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1014', '12', '开放API探针管理员', 'open', 'create', '新增开放应用：探针应用_1031101047', '127.0.0.1', '2026-10-31 10:10:48');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1015', '12', '开放API探针管理员', 'open', 'rotate', '轮换开放应用密钥 #3', '127.0.0.1', '2026-10-31 10:10:48');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1016', '12', '开放API探针管理员', 'open', 'update', '编辑开放应用 #3', '127.0.0.1', '2026-10-31 10:10:48');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1017', '13', '开放API探针管理员', 'auth', 'login', '账号 probe_open_admin_1031101145 登录成功', '127.0.0.1', '2026-10-31 10:11:45');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1018', '13', '开放API探针管理员', 'open', 'create', '新增开放应用：探针应用_1031101145', '127.0.0.1', '2026-10-31 10:11:46');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1019', '13', '开放API探针管理员', 'open', 'rotate', '轮换开放应用密钥 #4', '127.0.0.1', '2026-10-31 10:11:46');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1020', '13', '开放API探针管理员', 'open', 'update', '编辑开放应用 #4', '127.0.0.1', '2026-10-31 10:11:46');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1021', '14', '后台管理探针', 'auth', 'login', '账号 probe_mgr_1031103951 登录成功', '127.0.0.1', '2026-10-31 10:39:51');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1022', '14', '后台管理探针', 'user', 'update', '编辑用户 #17', '127.0.0.1', '2026-10-31 10:39:52');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1023', '14', '后台管理探针', 'user', 'status', '禁用用户 #17', '127.0.0.1', '2026-10-31 10:39:52');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1024', '14', '后台管理探针', 'user', 'status', '启用用户 #17', '127.0.0.1', '2026-10-31 10:39:52');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1025', '14', '后台管理探针', 'user', 'reset-password', '重置用户密码 #17', '127.0.0.1', '2026-10-31 10:39:52');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1026', '14', '后台管理探针', 'user', 'points', '调整用户积分 #17：+50', '127.0.0.1', '2026-10-31 10:39:52');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1027', '14', '后台管理探针', 'user', 'exp', '调整用户经验 #17：+200', '127.0.0.1', '2026-10-31 10:39:52');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1028', '14', '后台管理探针', 'level', 'create', '新增等级 Lv.9', '127.0.0.1', '2026-10-31 10:39:52');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1029', '14', '后台管理探针', 'level', 'update', '编辑等级 #13', '127.0.0.1', '2026-10-31 10:39:52');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1030', '14', '后台管理探针', 'points', 'rule', '更新积分规则，1 项', '127.0.0.1', '2026-10-31 10:39:52');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1031', '14', '后台管理探针', 'points', 'rule', '更新积分规则，1 项', '127.0.0.1', '2026-10-31 10:39:52');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1032', '14', '后台管理探针', 'comment', 'audit', '通过评论 #7', '127.0.0.1', '2026-10-31 10:39:52');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1033', '14', '后台管理探针', 'comment', 'audit', '驳回评论 #7', '127.0.0.1', '2026-10-31 10:39:52');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1034', '14', '后台管理探针', 'comment', 'config', '更新评论配置', '127.0.0.1', '2026-10-31 10:39:52');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1035', '14', '后台管理探针', 'comment', 'config', '更新评论配置', '127.0.0.1', '2026-10-31 10:39:52');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1036', '14', '后台管理探针', 'comment', 'sensitive-word', '新增敏感词 1 个', '127.0.0.1', '2026-10-31 10:39:52');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1037', '14', '后台管理探针', 'comment', 'sensitive-word', '删除敏感词 #31', '127.0.0.1', '2026-10-31 10:39:52');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1038', '14', '后台管理探针', 'report', 'handle', '处理举报 #2', '127.0.0.1', '2026-10-31 10:39:52');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1039', '15', '探针管理员', 'auth', 'login', '账号 probe_admin_1031104444 登录成功', '127.0.0.1', '2026-10-31 10:44:44');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1040', '16', '开放API探针管理员', 'auth', 'login', '账号 probe_open_admin_1031104445 登录成功', '127.0.0.1', '2026-10-31 10:44:45');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1041', '16', '开放API探针管理员', 'open', 'create', '新增开放应用：探针应用_1031104445', '127.0.0.1', '2026-10-31 10:44:45');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1042', '16', '开放API探针管理员', 'open', 'rotate', '轮换开放应用密钥 #6', '127.0.0.1', '2026-10-31 10:44:45');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1043', '16', '开放API探针管理员', 'open', 'update', '编辑开放应用 #6', '127.0.0.1', '2026-10-31 10:44:45');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1044', '17', '后台管理探针', 'auth', 'login', '账号 probe_mgr_1031104449 登录成功', '127.0.0.1', '2026-10-31 10:44:49');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1045', '17', '后台管理探针', 'user', 'update', '编辑用户 #24', '127.0.0.1', '2026-10-31 10:44:49');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1046', '17', '后台管理探针', 'user', 'status', '禁用用户 #24', '127.0.0.1', '2026-10-31 10:44:49');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1047', '17', '后台管理探针', 'user', 'status', '启用用户 #24', '127.0.0.1', '2026-10-31 10:44:49');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1048', '17', '后台管理探针', 'user', 'reset-password', '重置用户密码 #24', '127.0.0.1', '2026-10-31 10:44:49');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1049', '17', '后台管理探针', 'user', 'points', '调整用户积分 #24：+50', '127.0.0.1', '2026-10-31 10:44:49');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1050', '17', '后台管理探针', 'user', 'exp', '调整用户经验 #24：+200', '127.0.0.1', '2026-10-31 10:44:49');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1051', '17', '后台管理探针', 'level', 'create', '新增等级 Lv.9', '127.0.0.1', '2026-10-31 10:44:50');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1052', '17', '后台管理探针', 'level', 'update', '编辑等级 #14', '127.0.0.1', '2026-10-31 10:44:50');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1053', '17', '后台管理探针', 'points', 'rule', '更新积分规则，1 项', '127.0.0.1', '2026-10-31 10:44:50');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1054', '17', '后台管理探针', 'points', 'rule', '更新积分规则，1 项', '127.0.0.1', '2026-10-31 10:44:50');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1055', '17', '后台管理探针', 'comment', 'audit', '通过评论 #14', '127.0.0.1', '2026-10-31 10:44:50');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1056', '17', '后台管理探针', 'comment', 'audit', '驳回评论 #14', '127.0.0.1', '2026-10-31 10:44:50');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1057', '17', '后台管理探针', 'comment', 'config', '更新评论配置', '127.0.0.1', '2026-10-31 10:44:50');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1058', '17', '后台管理探针', 'comment', 'config', '更新评论配置', '127.0.0.1', '2026-10-31 10:44:50');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1059', '17', '后台管理探针', 'comment', 'sensitive-word', '新增敏感词 1 个', '127.0.0.1', '2026-10-31 10:44:50');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1060', '17', '后台管理探针', 'comment', 'sensitive-word', '删除敏感词 #32', '127.0.0.1', '2026-10-31 10:44:50');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1061', '17', '后台管理探针', 'report', 'handle', '处理举报 #4', '127.0.0.1', '2026-10-31 10:44:50');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1062', '1', 'BOSS', 'auth', 'login', '账号 admin 登录成功', '127.0.0.1', '2026-10-31 11:24:29');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1063', '1', 'BOSS', 'level', 'recalculate', '重算用户等级，调整 0 人', '127.0.0.1', '2026-10-31 11:25:31');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1064', '18', '诊断', 'auth', 'login', '账号 diag_1031112918 登录成功', '127.0.0.1', '2026-10-31 11:29:18');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1065', '18', '诊断', 'comment', 'config', '更新评论配置', '127.0.0.1', '2026-10-31 11:29:18');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1066', '18', '诊断', 'points', 'rule', '更新积分规则，1 项', '127.0.0.1', '2026-10-31 11:29:18');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1067', '19', '诊断-运营', 'auth', 'login', '账号 diag_op_1031113112 登录成功', '127.0.0.1', '2026-10-31 11:31:12');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1068', '20', '诊断-运营', 'auth', 'login', '账号 diag_op_1031113204 登录成功', '127.0.0.1', '2026-10-31 11:32:05');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1069', '20', '诊断-运营', 'comment', 'config', '更新评论配置', '127.0.0.1', '2026-10-31 11:32:05');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1070', '20', '诊断-运营', 'points', 'rule', '更新积分规则，1 项', '127.0.0.1', '2026-10-31 11:32:05');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1071', '21', '诊断-运营', 'auth', 'login', '账号 diag_op_1031113359 登录成功', '127.0.0.1', '2026-10-31 11:33:59');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1072', '21', '诊断-运营', 'comment', 'config', '更新评论配置', '127.0.0.1', '2026-10-31 11:33:59');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1073', '21', '诊断-运营', 'points', 'rule', '更新积分规则，1 项', '127.0.0.1', '2026-10-31 11:33:59');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1074', '22', '探针管理员', 'auth', 'login', '账号 probe_admin_1031113415 登录成功', '127.0.0.1', '2026-10-31 11:34:15');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1075', '23', '开放API探针管理员', 'auth', 'login', '账号 probe_open_admin_1031113416 登录成功', '127.0.0.1', '2026-10-31 11:34:16');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1076', '23', '开放API探针管理员', 'open', 'create', '新增开放应用：探针应用_1031113416', '127.0.0.1', '2026-10-31 11:34:16');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1077', '23', '开放API探针管理员', 'open', 'rotate', '轮换开放应用密钥 #8', '127.0.0.1', '2026-10-31 11:34:16');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1078', '23', '开放API探针管理员', 'open', 'update', '编辑开放应用 #8', '127.0.0.1', '2026-10-31 11:34:16');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1079', '24', '后台管理探针', 'auth', 'login', '账号 probe_mgr_1031113419 登录成功', '127.0.0.1', '2026-10-31 11:34:19');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1080', '24', '后台管理探针', 'user', 'update', '编辑用户 #31', '127.0.0.1', '2026-10-31 11:34:19');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1081', '24', '后台管理探针', 'user', 'status', '禁用用户 #31', '127.0.0.1', '2026-10-31 11:34:19');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1082', '24', '后台管理探针', 'user', 'status', '启用用户 #31', '127.0.0.1', '2026-10-31 11:34:20');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1083', '24', '后台管理探针', 'user', 'reset-password', '重置用户密码 #31', '127.0.0.1', '2026-10-31 11:34:20');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1084', '24', '后台管理探针', 'user', 'points', '调整用户积分 #31：+50', '127.0.0.1', '2026-10-31 11:34:20');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1085', '24', '后台管理探针', 'user', 'exp', '调整用户经验 #31：+200', '127.0.0.1', '2026-10-31 11:34:20');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1086', '24', '后台管理探针', 'level', 'create', '新增等级 Lv.9', '127.0.0.1', '2026-10-31 11:34:20');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1087', '24', '后台管理探针', 'level', 'update', '编辑等级 #15', '127.0.0.1', '2026-10-31 11:34:20');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1088', '24', '后台管理探针', 'points', 'rule', '更新积分规则，1 项', '127.0.0.1', '2026-10-31 11:34:20');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1089', '24', '后台管理探针', 'points', 'rule', '更新积分规则，1 项', '127.0.0.1', '2026-10-31 11:34:20');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1090', '24', '后台管理探针', 'comment', 'audit', '通过评论 #21', '127.0.0.1', '2026-10-31 11:34:20');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1091', '24', '后台管理探针', 'comment', 'audit', '驳回评论 #21', '127.0.0.1', '2026-10-31 11:34:20');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1092', '24', '后台管理探针', 'comment', 'config', '更新评论配置', '127.0.0.1', '2026-10-31 11:34:20');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1093', '24', '后台管理探针', 'comment', 'config', '更新评论配置', '127.0.0.1', '2026-10-31 11:34:20');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1094', '24', '后台管理探针', 'comment', 'sensitive-word', '新增敏感词 1 个', '127.0.0.1', '2026-10-31 11:34:20');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1095', '24', '后台管理探针', 'comment', 'sensitive-word', '删除敏感词 #33', '127.0.0.1', '2026-10-31 11:34:20');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1096', '24', '后台管理探针', 'report', 'handle', '处理举报 #6', '127.0.0.1', '2026-10-31 11:34:20');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1097', '25', '后台管理探针', 'auth', 'login', '账号 probe_mgr_1031114951 登录成功', '127.0.0.1', '2026-10-31 11:49:51');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1098', '25', '后台管理探针', 'user', 'create', '新增用户 #33：mgr_new_1031114951', '127.0.0.1', '2026-10-31 11:49:52');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1099', '25', '后台管理探针', 'user', 'create', '新增用户 #34：mgr_new2_1031114951', '127.0.0.1', '2026-10-31 11:49:52');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1100', '25', '后台管理探针', 'user', 'create', '新增用户 #35：mgr_new3_1031114951', '127.0.0.1', '2026-10-31 11:49:52');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1101', '25', '后台管理探针', 'user', 'update', '编辑用户 #32', '127.0.0.1', '2026-10-31 11:49:52');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1102', '25', '后台管理探针', 'user', 'status', '禁用用户 #32', '127.0.0.1', '2026-10-31 11:49:52');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1103', '25', '后台管理探针', 'user', 'status', '启用用户 #32', '127.0.0.1', '2026-10-31 11:49:52');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1104', '25', '后台管理探针', 'user', 'reset-password', '重置用户密码 #32', '127.0.0.1', '2026-10-31 11:49:52');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1105', '25', '后台管理探针', 'user', 'points', '调整用户积分 #32：+50', '127.0.0.1', '2026-10-31 11:49:52');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1106', '25', '后台管理探针', 'user', 'exp', '调整用户经验 #32：+200', '127.0.0.1', '2026-10-31 11:49:52');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1107', '25', '后台管理探针', 'level', 'create', '新增等级 Lv.9', '127.0.0.1', '2026-10-31 11:49:52');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1108', '25', '后台管理探针', 'level', 'update', '编辑等级 #16', '127.0.0.1', '2026-10-31 11:49:52');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1109', '25', '后台管理探针', 'points', 'rule', '更新积分规则，1 项', '127.0.0.1', '2026-10-31 11:49:52');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1110', '25', '后台管理探针', 'points', 'rule', '更新积分规则，1 项', '127.0.0.1', '2026-10-31 11:49:52');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1111', '25', '后台管理探针', 'comment', 'audit', '通过评论 #22', '127.0.0.1', '2026-10-31 11:49:52');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1112', '25', '后台管理探针', 'comment', 'audit', '驳回评论 #22', '127.0.0.1', '2026-10-31 11:49:52');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1113', '25', '后台管理探针', 'comment', 'config', '更新评论配置', '127.0.0.1', '2026-10-31 11:49:53');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1114', '25', '后台管理探针', 'comment', 'config', '更新评论配置', '127.0.0.1', '2026-10-31 11:49:53');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1115', '25', '后台管理探针', 'comment', 'sensitive-word', '新增敏感词 1 个', '127.0.0.1', '2026-10-31 11:49:53');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1116', '25', '后台管理探针', 'comment', 'sensitive-word', '删除敏感词 #34', '127.0.0.1', '2026-10-31 11:49:53');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1117', '25', '后台管理探针', 'report', 'handle', '处理举报 #7', '127.0.0.1', '2026-10-31 11:49:53');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1118', '26', '探针管理员', 'auth', 'login', '账号 probe_admin_1031115118 登录成功', '127.0.0.1', '2026-10-31 11:51:18');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1119', '27', '开放API探针管理员', 'auth', 'login', '账号 probe_open_admin_1031115119 登录成功', '127.0.0.1', '2026-10-31 11:51:19');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1120', '27', '开放API探针管理员', 'open', 'create', '新增开放应用：探针应用_1031115119', '127.0.0.1', '2026-10-31 11:51:19');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1121', '27', '开放API探针管理员', 'open', 'rotate', '轮换开放应用密钥 #10', '127.0.0.1', '2026-10-31 11:51:19');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1122', '27', '开放API探针管理员', 'open', 'update', '编辑开放应用 #10', '127.0.0.1', '2026-10-31 11:51:19');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1123', '28', '后台管理探针', 'auth', 'login', '账号 probe_mgr_1031115122 登录成功', '127.0.0.1', '2026-10-31 11:51:22');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1124', '28', '后台管理探针', 'user', 'create', '新增用户 #43：mgr_new_1031115122', '127.0.0.1', '2026-10-31 11:51:23');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1125', '28', '后台管理探针', 'user', 'create', '新增用户 #44：mgr_new2_1031115122', '127.0.0.1', '2026-10-31 11:51:23');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1126', '28', '后台管理探针', 'user', 'create', '新增用户 #45：mgr_new3_1031115122', '127.0.0.1', '2026-10-31 11:51:23');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1127', '28', '后台管理探针', 'user', 'update', '编辑用户 #42', '127.0.0.1', '2026-10-31 11:51:23');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1128', '28', '后台管理探针', 'user', 'status', '禁用用户 #42', '127.0.0.1', '2026-10-31 11:51:23');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1129', '28', '后台管理探针', 'user', 'status', '启用用户 #42', '127.0.0.1', '2026-10-31 11:51:23');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1130', '28', '后台管理探针', 'user', 'reset-password', '重置用户密码 #42', '127.0.0.1', '2026-10-31 11:51:23');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1131', '28', '后台管理探针', 'user', 'points', '调整用户积分 #42：+50', '127.0.0.1', '2026-10-31 11:51:23');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1132', '28', '后台管理探针', 'user', 'exp', '调整用户经验 #42：+200', '127.0.0.1', '2026-10-31 11:51:23');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1133', '28', '后台管理探针', 'level', 'create', '新增等级 Lv.9', '127.0.0.1', '2026-10-31 11:51:23');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1134', '28', '后台管理探针', 'level', 'update', '编辑等级 #17', '127.0.0.1', '2026-10-31 11:51:23');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1135', '28', '后台管理探针', 'points', 'rule', '更新积分规则，1 项', '127.0.0.1', '2026-10-31 11:51:23');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1136', '28', '后台管理探针', 'points', 'rule', '更新积分规则，1 项', '127.0.0.1', '2026-10-31 11:51:23');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1137', '28', '后台管理探针', 'comment', 'audit', '通过评论 #29', '127.0.0.1', '2026-10-31 11:51:24');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1138', '28', '后台管理探针', 'comment', 'audit', '驳回评论 #29', '127.0.0.1', '2026-10-31 11:51:24');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1139', '28', '后台管理探针', 'comment', 'config', '更新评论配置', '127.0.0.1', '2026-10-31 11:51:24');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1140', '28', '后台管理探针', 'comment', 'config', '更新评论配置', '127.0.0.1', '2026-10-31 11:51:24');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1141', '28', '后台管理探针', 'comment', 'sensitive-word', '新增敏感词 1 个', '127.0.0.1', '2026-10-31 11:51:24');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1142', '28', '后台管理探针', 'comment', 'sensitive-word', '删除敏感词 #35', '127.0.0.1', '2026-10-31 11:51:24');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1143', '28', '后台管理探针', 'report', 'handle', '处理举报 #9', '127.0.0.1', '2026-10-31 11:51:24');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1144', '29', '探针管理员', 'auth', 'login', '账号 probe_admin_1031115905 登录成功', '127.0.0.1', '2026-10-31 11:59:05');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1145', '30', '开放API探针管理员', 'auth', 'login', '账号 probe_open_admin_1031115905 登录成功', '127.0.0.1', '2026-10-31 11:59:06');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1146', '30', '开放API探针管理员', 'open', 'create', '新增开放应用：探针应用_1031115905', '127.0.0.1', '2026-10-31 11:59:06');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1147', '30', '开放API探针管理员', 'open', 'rotate', '轮换开放应用密钥 #12', '127.0.0.1', '2026-10-31 11:59:06');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1148', '30', '开放API探针管理员', 'open', 'update', '编辑开放应用 #12', '127.0.0.1', '2026-10-31 11:59:06');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1149', '31', '后台管理探针', 'auth', 'login', '账号 probe_mgr_1031115908 登录成功', '127.0.0.1', '2026-10-31 11:59:09');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1150', '31', '后台管理探针', 'user', 'create', '新增用户 #53：mgr_new_1031115908', '127.0.0.1', '2026-10-31 11:59:09');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1151', '31', '后台管理探针', 'user', 'create', '新增用户 #54：mgr_new2_1031115908', '127.0.0.1', '2026-10-31 11:59:09');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1152', '31', '后台管理探针', 'user', 'create', '新增用户 #55：mgr_new3_1031115908', '127.0.0.1', '2026-10-31 11:59:09');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1153', '31', '后台管理探针', 'user', 'update', '编辑用户 #52', '127.0.0.1', '2026-10-31 11:59:09');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1154', '31', '后台管理探针', 'user', 'status', '禁用用户 #52', '127.0.0.1', '2026-10-31 11:59:09');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1155', '31', '后台管理探针', 'user', 'status', '启用用户 #52', '127.0.0.1', '2026-10-31 11:59:09');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1156', '31', '后台管理探针', 'user', 'reset-password', '重置用户密码 #52', '127.0.0.1', '2026-10-31 11:59:09');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1157', '31', '后台管理探针', 'user', 'points', '调整用户积分 #52：+50', '127.0.0.1', '2026-10-31 11:59:09');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1158', '31', '后台管理探针', 'user', 'exp', '调整用户经验 #52：+200', '127.0.0.1', '2026-10-31 11:59:09');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1159', '31', '后台管理探针', 'level', 'create', '新增等级 Lv.9', '127.0.0.1', '2026-10-31 11:59:10');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1160', '31', '后台管理探针', 'level', 'update', '编辑等级 #18', '127.0.0.1', '2026-10-31 11:59:10');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1161', '31', '后台管理探针', 'points', 'rule', '更新积分规则，1 项', '127.0.0.1', '2026-10-31 11:59:10');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1162', '31', '后台管理探针', 'points', 'rule', '更新积分规则，1 项', '127.0.0.1', '2026-10-31 11:59:10');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1163', '31', '后台管理探针', 'comment', 'audit', '通过评论 #36', '127.0.0.1', '2026-10-31 11:59:10');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1164', '31', '后台管理探针', 'comment', 'audit', '驳回评论 #36', '127.0.0.1', '2026-10-31 11:59:10');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1165', '31', '后台管理探针', 'comment', 'config', '更新评论配置', '127.0.0.1', '2026-10-31 11:59:10');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1166', '31', '后台管理探针', 'comment', 'config', '更新评论配置', '127.0.0.1', '2026-10-31 11:59:10');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1167', '31', '后台管理探针', 'comment', 'sensitive-word', '新增敏感词 1 个', '127.0.0.1', '2026-10-31 11:59:10');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1168', '31', '后台管理探针', 'comment', 'sensitive-word', '删除敏感词 #36', '127.0.0.1', '2026-10-31 11:59:10');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1169', '31', '后台管理探针', 'report', 'handle', '处理举报 #11', '127.0.0.1', '2026-10-31 11:59:10');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1170', '1', 'BOSS', 'user', 'create', '新增用户 #56：uuubn', '127.0.0.1', '2026-10-31 11:59:47');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1171', '1', 'BOSS', 'user', 'reset-password', '重置用户密码 #56', '127.0.0.1', '2026-10-31 12:00:03');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1172', '1', 'BOSS', 'user', 'status', '禁用用户 #56', '127.0.0.1', '2026-10-31 12:00:08');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1173', '1', 'BOSS', 'user', 'status', '启用用户 #56', '127.0.0.1', '2026-10-31 12:00:09');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1174', '10', '权限边界探针', 'auth', 'login', '账号 probe_rbac_1_1031120351 登录成功', '127.0.0.1', '2026-10-31 12:03:51');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1175', '11', '权限边界探针', 'auth', 'login', '账号 probe_rbac_1_1031120424 登录成功', '127.0.0.1', '2026-10-31 12:04:24');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1176', '12', '权限边界探针', 'auth', 'login', '账号 probe_rbac_1_1031120448 登录成功', '127.0.0.1', '2026-10-31 12:04:48');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1177', '12', '权限边界探针', 'user', 'update', '编辑用户 #999999', '127.0.0.1', '2026-10-31 12:04:48');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1178', '12', '权限边界探针', 'user', 'status', '启用用户 #999999', '127.0.0.1', '2026-10-31 12:04:49');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1179', '12', '权限边界探针', 'user', 'reset-password', '重置用户密码 #999999', '127.0.0.1', '2026-10-31 12:04:49');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1180', '13', '权限边界探针', 'auth', 'login', '账号 probe_rbac_2_1031120448 登录成功', '127.0.0.1', '2026-10-31 12:04:49');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1181', '13', '权限边界探针', 'user', 'update', '编辑用户 #999999', '127.0.0.1', '2026-10-31 12:04:49');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1182', '13', '权限边界探针', 'user', 'status', '启用用户 #999999', '127.0.0.1', '2026-10-31 12:04:49');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1183', '14', '权限边界探针', 'auth', 'login', '账号 probe_rbac_3_1031120448 登录成功', '127.0.0.1', '2026-10-31 12:04:50');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1184', '15', '权限边界探针', 'auth', 'login', '账号 probe_rbac_1_1031120515 登录成功', '127.0.0.1', '2026-10-31 12:05:15');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1185', '15', '权限边界探针', 'user', 'update', '编辑用户 #999999', '127.0.0.1', '2026-10-31 12:05:15');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1186', '15', '权限边界探针', 'user', 'status', '启用用户 #999999', '127.0.0.1', '2026-10-31 12:05:16');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1187', '15', '权限边界探针', 'user', 'reset-password', '重置用户密码 #999999', '127.0.0.1', '2026-10-31 12:05:16');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1188', '16', '权限边界探针', 'auth', 'login', '账号 probe_rbac_2_1031120515 登录成功', '127.0.0.1', '2026-10-31 12:05:16');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1189', '16', '权限边界探针', 'user', 'update', '编辑用户 #999999', '127.0.0.1', '2026-10-31 12:05:16');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1190', '16', '权限边界探针', 'user', 'status', '启用用户 #999999', '127.0.0.1', '2026-10-31 12:05:16');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1191', '17', '权限边界探针', 'auth', 'login', '账号 probe_rbac_3_1031120515 登录成功', '127.0.0.1', '2026-10-31 12:05:17');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1192', '18', '探针管理员', 'auth', 'login', '账号 probe_admin_1031120537 登录成功', '127.0.0.1', '2026-10-31 12:05:37');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1193', '19', '开放API探针管理员', 'auth', 'login', '账号 probe_open_admin_1031120538 登录成功', '127.0.0.1', '2026-10-31 12:05:38');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1194', '19', '开放API探针管理员', 'open', 'create', '新增开放应用：探针应用_1031120538', '127.0.0.1', '2026-10-31 12:05:38');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1195', '19', '开放API探针管理员', 'open', 'rotate', '轮换开放应用密钥 #2', '127.0.0.1', '2026-10-31 12:05:38');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1196', '19', '开放API探针管理员', 'open', 'update', '编辑开放应用 #2', '127.0.0.1', '2026-10-31 12:05:38');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1197', '20', '后台管理探针', 'auth', 'login', '账号 probe_mgr_1031120542 登录成功', '127.0.0.1', '2026-10-31 12:05:42');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1198', '20', '后台管理探针', 'user', 'create', '新增用户 #64：mgr_new_1031120542', '127.0.0.1', '2026-10-31 12:05:42');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1199', '20', '后台管理探针', 'user', 'create', '新增用户 #65：mgr_new2_1031120542', '127.0.0.1', '2026-10-31 12:05:42');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1200', '20', '后台管理探针', 'user', 'create', '新增用户 #66：mgr_new3_1031120542', '127.0.0.1', '2026-10-31 12:05:42');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1201', '20', '后台管理探针', 'user', 'update', '编辑用户 #63', '127.0.0.1', '2026-10-31 12:05:42');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1202', '20', '后台管理探针', 'user', 'status', '禁用用户 #63', '127.0.0.1', '2026-10-31 12:05:42');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1203', '20', '后台管理探针', 'user', 'status', '启用用户 #63', '127.0.0.1', '2026-10-31 12:05:43');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1204', '20', '后台管理探针', 'user', 'reset-password', '重置用户密码 #63', '127.0.0.1', '2026-10-31 12:05:43');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1205', '20', '后台管理探针', 'user', 'points', '调整用户积分 #63：+50', '127.0.0.1', '2026-10-31 12:05:43');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1206', '20', '后台管理探针', 'user', 'exp', '调整用户经验 #63：+200', '127.0.0.1', '2026-10-31 12:05:43');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1207', '20', '后台管理探针', 'level', 'create', '新增等级 Lv.9', '127.0.0.1', '2026-10-31 12:05:43');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1208', '20', '后台管理探针', 'level', 'update', '编辑等级 #7', '127.0.0.1', '2026-10-31 12:05:43');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1209', '20', '后台管理探针', 'points', 'rule', '更新积分规则，1 项', '127.0.0.1', '2026-10-31 12:05:43');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1210', '20', '后台管理探针', 'points', 'rule', '更新积分规则，1 项', '127.0.0.1', '2026-10-31 12:05:43');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1211', '20', '后台管理探针', 'comment', 'audit', '通过评论 #7', '127.0.0.1', '2026-10-31 12:05:43');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1212', '20', '后台管理探针', 'comment', 'audit', '驳回评论 #7', '127.0.0.1', '2026-10-31 12:05:43');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1213', '20', '后台管理探针', 'comment', 'config', '更新评论配置', '127.0.0.1', '2026-10-31 12:05:43');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1214', '20', '后台管理探针', 'comment', 'config', '更新评论配置', '127.0.0.1', '2026-10-31 12:05:43');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1215', '20', '后台管理探针', 'comment', 'sensitive-word', '新增敏感词 1 个', '127.0.0.1', '2026-10-31 12:05:43');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1216', '20', '后台管理探针', 'comment', 'sensitive-word', '删除敏感词 #16', '127.0.0.1', '2026-10-31 12:05:43');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1217', '20', '后台管理探针', 'report', 'handle', '处理举报 #2', '127.0.0.1', '2026-10-31 12:05:43');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1218', '21', '权限边界探针', 'auth', 'login', '账号 probe_rbac_1_1031120544 登录成功', '127.0.0.1', '2026-10-31 12:05:44');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1219', '21', '权限边界探针', 'user', 'update', '编辑用户 #999999', '127.0.0.1', '2026-10-31 12:05:44');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1220', '21', '权限边界探针', 'user', 'status', '启用用户 #999999', '127.0.0.1', '2026-10-31 12:05:44');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1221', '21', '权限边界探针', 'user', 'reset-password', '重置用户密码 #999999', '127.0.0.1', '2026-10-31 12:05:44');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1222', '22', '权限边界探针', 'auth', 'login', '账号 probe_rbac_2_1031120544 登录成功', '127.0.0.1', '2026-10-31 12:05:44');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1223', '22', '权限边界探针', 'user', 'update', '编辑用户 #999999', '127.0.0.1', '2026-10-31 12:05:45');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1224', '22', '权限边界探针', 'user', 'status', '启用用户 #999999', '127.0.0.1', '2026-10-31 12:05:45');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1225', '23', '权限边界探针', 'auth', 'login', '账号 probe_rbac_3_1031120544 登录成功', '127.0.0.1', '2026-10-31 12:05:45');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1226', '24', '探针管理员', 'auth', 'login', '账号 probe_admin_1031121936 登录成功', '127.0.0.1', '2026-10-31 12:19:36');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1227', '25', '开放API探针管理员', 'auth', 'login', '账号 probe_open_admin_1031121937 登录成功', '127.0.0.1', '2026-10-31 12:19:37');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1228', '25', '开放API探针管理员', 'open', 'create', '新增开放应用：探针应用_1031121937', '127.0.0.1', '2026-10-31 12:19:37');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1229', '25', '开放API探针管理员', 'open', 'rotate', '轮换开放应用密钥 #4', '127.0.0.1', '2026-10-31 12:19:37');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1230', '25', '开放API探针管理员', 'open', 'update', '编辑开放应用 #4', '127.0.0.1', '2026-10-31 12:19:38');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1231', '26', '后台管理探针', 'auth', 'login', '账号 probe_mgr_1031121943 登录成功', '127.0.0.1', '2026-10-31 12:19:43');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1232', '26', '后台管理探针', 'user', 'create', '新增用户 #74：mgr_new_1031121943', '127.0.0.1', '2026-10-31 12:19:43');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1233', '26', '后台管理探针', 'user', 'create', '新增用户 #75：mgr_new2_1031121943', '127.0.0.1', '2026-10-31 12:19:43');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1234', '26', '后台管理探针', 'user', 'create', '新增用户 #76：mgr_new3_1031121943', '127.0.0.1', '2026-10-31 12:19:43');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1235', '26', '后台管理探针', 'user', 'update', '编辑用户 #73', '127.0.0.1', '2026-10-31 12:19:44');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1236', '26', '后台管理探针', 'user', 'status', '禁用用户 #73', '127.0.0.1', '2026-10-31 12:19:44');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1237', '26', '后台管理探针', 'user', 'status', '启用用户 #73', '127.0.0.1', '2026-10-31 12:19:44');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1238', '26', '后台管理探针', 'user', 'reset-password', '重置用户密码 #73', '127.0.0.1', '2026-10-31 12:19:44');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1239', '26', '后台管理探针', 'user', 'points', '调整用户积分 #73：+50', '127.0.0.1', '2026-10-31 12:19:44');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1240', '26', '后台管理探针', 'user', 'exp', '调整用户经验 #73：+200', '127.0.0.1', '2026-10-31 12:19:44');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1241', '26', '后台管理探针', 'level', 'create', '新增等级 Lv.9', '127.0.0.1', '2026-10-31 12:19:44');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1242', '26', '后台管理探针', 'level', 'update', '编辑等级 #8', '127.0.0.1', '2026-10-31 12:19:44');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1243', '26', '后台管理探针', 'points', 'rule', '更新积分规则，1 项', '127.0.0.1', '2026-10-31 12:19:45');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1244', '26', '后台管理探针', 'points', 'rule', '更新积分规则，1 项', '127.0.0.1', '2026-10-31 12:19:45');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1245', '26', '后台管理探针', 'comment', 'audit', '通过评论 #14', '127.0.0.1', '2026-10-31 12:19:45');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1246', '26', '后台管理探针', 'comment', 'audit', '驳回评论 #14', '127.0.0.1', '2026-10-31 12:19:45');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1247', '26', '后台管理探针', 'comment', 'config', '更新评论配置', '127.0.0.1', '2026-10-31 12:19:45');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1248', '26', '后台管理探针', 'comment', 'config', '更新评论配置', '127.0.0.1', '2026-10-31 12:19:45');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1249', '26', '后台管理探针', 'comment', 'sensitive-word', '新增敏感词 1 个', '127.0.0.1', '2026-10-31 12:19:45');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1250', '26', '后台管理探针', 'comment', 'sensitive-word', '删除敏感词 #17', '127.0.0.1', '2026-10-31 12:19:45');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1251', '26', '后台管理探针', 'report', 'handle', '处理举报 #4', '127.0.0.1', '2026-10-31 12:19:45');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1252', '27', '权限边界探针', 'auth', 'login', '账号 probe_rbac_1_1031121946 登录成功', '127.0.0.1', '2026-10-31 12:19:46');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1253', '27', '权限边界探针', 'user', 'update', '编辑用户 #999999', '127.0.0.1', '2026-10-31 12:19:46');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1254', '27', '权限边界探针', 'user', 'status', '启用用户 #999999', '127.0.0.1', '2026-10-31 12:19:46');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1255', '27', '权限边界探针', 'user', 'reset-password', '重置用户密码 #999999', '127.0.0.1', '2026-10-31 12:19:46');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1256', '28', '权限边界探针', 'auth', 'login', '账号 probe_rbac_2_1031121946 登录成功', '127.0.0.1', '2026-10-31 12:19:47');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1257', '28', '权限边界探针', 'user', 'update', '编辑用户 #999999', '127.0.0.1', '2026-10-31 12:19:47');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1258', '28', '权限边界探针', 'user', 'status', '启用用户 #999999', '127.0.0.1', '2026-10-31 12:19:47');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1259', '29', '权限边界探针', 'auth', 'login', '账号 probe_rbac_3_1031121946 登录成功', '127.0.0.1', '2026-10-31 12:19:48');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1260', '1', 'BOSS', 'user', 'points', '调整用户积分 #56：+90', '127.0.0.1', '2026-10-31 12:20:38');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1261', '1', 'BOSS', 'user', 'exp', '调整用户经验 #56：+80', '127.0.0.1', '2026-10-31 12:20:38');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1262', '1', 'BOSS', 'points', 'rule', '更新积分规则，6 项', '127.0.0.1', '2026-10-31 12:25:28');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1263', '30', '探针管理员', 'auth', 'login', '账号 probe_admin_1031123456 登录成功', '127.0.0.1', '2026-10-31 12:34:56');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1264', '31', '开放API探针管理员', 'auth', 'login', '账号 probe_open_admin_1031123456 登录成功', '127.0.0.1', '2026-10-31 12:34:56');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1265', '31', '开放API探针管理员', 'open', 'create', '新增开放应用：探针应用_1031123456', '127.0.0.1', '2026-10-31 12:34:56');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1266', '31', '开放API探针管理员', 'open', 'rotate', '轮换开放应用密钥 #6', '127.0.0.1', '2026-10-31 12:34:57');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1267', '31', '开放API探针管理员', 'open', 'update', '编辑开放应用 #6', '127.0.0.1', '2026-10-31 12:34:57');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1268', '32', '后台管理探针', 'auth', 'login', '账号 probe_mgr_1031123500 登录成功', '127.0.0.1', '2026-10-31 12:35:00');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1269', '32', '后台管理探针', 'user', 'create', '新增用户 #85：mgr_new_1031123500', '127.0.0.1', '2026-10-31 12:35:00');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1270', '32', '后台管理探针', 'user', 'create', '新增用户 #86：mgr_new2_1031123500', '127.0.0.1', '2026-10-31 12:35:00');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1271', '32', '后台管理探针', 'user', 'create', '新增用户 #87：mgr_new3_1031123500', '127.0.0.1', '2026-10-31 12:35:01');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1272', '32', '后台管理探针', 'user', 'update', '编辑用户 #84', '127.0.0.1', '2026-10-31 12:35:01');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1273', '32', '后台管理探针', 'user', 'status', '禁用用户 #84', '127.0.0.1', '2026-10-31 12:35:01');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1274', '32', '后台管理探针', 'user', 'status', '启用用户 #84', '127.0.0.1', '2026-10-31 12:35:01');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1275', '32', '后台管理探针', 'user', 'reset-password', '重置用户密码 #84', '127.0.0.1', '2026-10-31 12:35:01');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1276', '32', '后台管理探针', 'user', 'points', '调整用户积分 #84：+50', '127.0.0.1', '2026-10-31 12:35:01');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1277', '32', '后台管理探针', 'user', 'exp', '调整用户经验 #84：+200', '127.0.0.1', '2026-10-31 12:35:01');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1278', '32', '后台管理探针', 'level', 'create', '新增等级 Lv.9', '127.0.0.1', '2026-10-31 12:35:01');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1279', '32', '后台管理探针', 'level', 'update', '编辑等级 #15', '127.0.0.1', '2026-10-31 12:35:01');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1280', '32', '后台管理探针', 'points', 'rule', '更新积分规则，1 项', '127.0.0.1', '2026-10-31 12:35:01');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1281', '32', '后台管理探针', 'points', 'rule', '更新积分规则，1 项', '127.0.0.1', '2026-10-31 12:35:01');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1282', '32', '后台管理探针', 'comment', 'audit', '通过评论 #27', '127.0.0.1', '2026-10-31 12:35:01');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1283', '32', '后台管理探针', 'comment', 'audit', '驳回评论 #27', '127.0.0.1', '2026-10-31 12:35:01');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1284', '32', '后台管理探针', 'comment', 'config', '更新评论配置', '127.0.0.1', '2026-10-31 12:35:01');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1285', '32', '后台管理探针', 'comment', 'config', '更新评论配置', '127.0.0.1', '2026-10-31 12:35:01');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1286', '32', '后台管理探针', 'comment', 'sensitive-word', '新增敏感词 1 个', '127.0.0.1', '2026-10-31 12:35:02');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1287', '32', '后台管理探针', 'comment', 'sensitive-word', '删除敏感词 #33', '127.0.0.1', '2026-10-31 12:35:02');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1288', '32', '后台管理探针', 'report', 'handle', '处理举报 #7', '127.0.0.1', '2026-10-31 12:35:02');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1289', '33', '权限边界探针', 'auth', 'login', '账号 probe_rbac_1_1031123502 登录成功', '127.0.0.1', '2026-10-31 12:35:02');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1290', '33', '权限边界探针', 'user', 'update', '编辑用户 #999999', '127.0.0.1', '2026-10-31 12:35:02');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1291', '33', '权限边界探针', 'user', 'status', '启用用户 #999999', '127.0.0.1', '2026-10-31 12:35:02');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1292', '33', '权限边界探针', 'user', 'reset-password', '重置用户密码 #999999', '127.0.0.1', '2026-10-31 12:35:02');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1293', '34', '权限边界探针', 'auth', 'login', '账号 probe_rbac_2_1031123502 登录成功', '127.0.0.1', '2026-10-31 12:35:03');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1294', '34', '权限边界探针', 'user', 'update', '编辑用户 #999999', '127.0.0.1', '2026-10-31 12:35:03');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1295', '34', '权限边界探针', 'user', 'status', '启用用户 #999999', '127.0.0.1', '2026-10-31 12:35:03');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1296', '35', '权限边界探针', 'auth', 'login', '账号 probe_rbac_3_1031123502 登录成功', '127.0.0.1', '2026-10-31 12:35:04');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1297', '1', 'BOSS', 'level', 'recalculate', '重算用户等级，调整 1 人', '127.0.0.1', '2026-10-31 12:36:47');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1298', '1', 'BOSS', 'level', 'recalculate', '重算用户等级，调整 1 人', '127.0.0.1', '2026-10-31 12:44:42');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1299', '1', 'BOSS', 'auth', 'login', '账号 admin 登录成功', '127.0.0.1', '2026-10-31 13:03:04');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1300', '1', 'BOSS', 'auth', 'login', '账号 admin 登录成功', '127.0.0.1', '2026-10-31 13:28:41');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1301', '1', 'BOSS', 'report', 'handle', '处理举报 #1', '127.0.0.1', '2026-10-31 13:56:31');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1302', '1', 'BOSS', 'auth', 'login', '账号 admin 登录成功', '127.0.0.1', '2026-10-31 14:01:14');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1303', '1', 'BOSS', 'auth', 'login', '账号 admin 登录成功', '127.0.0.1', '2026-10-31 14:02:02');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1304', '10', '探针管理员', 'auth', 'login', '账号 probe_admin_1031140236 登录成功', '127.0.0.1', '2026-10-31 14:02:37');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1305', '11', '开放API探针管理员', 'auth', 'login', '账号 probe_open_admin_1031140237 登录成功', '127.0.0.1', '2026-10-31 14:02:37');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1306', '11', '开放API探针管理员', 'open', 'create', '新增开放应用：探针应用_1031140237', '127.0.0.1', '2026-10-31 14:02:37');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1307', '11', '开放API探针管理员', 'open', 'rotate', '轮换开放应用密钥 #2', '127.0.0.1', '2026-10-31 14:02:38');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1308', '11', '开放API探针管理员', 'open', 'update', '编辑开放应用 #2', '127.0.0.1', '2026-10-31 14:02:38');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1309', '12', '后台管理探针', 'auth', 'login', '账号 probe_mgr_1031140241 登录成功', '127.0.0.1', '2026-10-31 14:02:41');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1310', '12', '后台管理探针', 'user', 'create', '新增用户 #65：mgr_new_1031140241', '127.0.0.1', '2026-10-31 14:02:41');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1311', '12', '后台管理探针', 'user', 'create', '新增用户 #66：mgr_new2_1031140241', '127.0.0.1', '2026-10-31 14:02:41');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1312', '12', '后台管理探针', 'user', 'create', '新增用户 #67：mgr_new3_1031140241', '127.0.0.1', '2026-10-31 14:02:42');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1313', '12', '后台管理探针', 'user', 'update', '编辑用户 #64', '127.0.0.1', '2026-10-31 14:02:42');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1314', '12', '后台管理探针', 'user', 'status', '禁用用户 #64', '127.0.0.1', '2026-10-31 14:02:42');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1315', '12', '后台管理探针', 'user', 'status', '启用用户 #64', '127.0.0.1', '2026-10-31 14:02:42');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1316', '12', '后台管理探针', 'user', 'reset-password', '重置用户密码 #64', '127.0.0.1', '2026-10-31 14:02:42');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1317', '12', '后台管理探针', 'user', 'points', '调整用户积分 #64：+50', '127.0.0.1', '2026-10-31 14:02:42');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1318', '12', '后台管理探针', 'user', 'exp', '调整用户经验 #64：+200', '127.0.0.1', '2026-10-31 14:02:42');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1319', '12', '后台管理探针', 'level', 'create', '新增等级 Lv.9', '127.0.0.1', '2026-10-31 14:02:42');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1320', '12', '后台管理探针', 'level', 'update', '编辑等级 #7', '127.0.0.1', '2026-10-31 14:02:42');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1321', '12', '后台管理探针', 'points', 'rule', '更新积分规则，1 项', '127.0.0.1', '2026-10-31 14:02:42');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1322', '12', '后台管理探针', 'points', 'rule', '更新积分规则，1 项', '127.0.0.1', '2026-10-31 14:02:42');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1323', '12', '后台管理探针', 'comment', 'audit', '通过评论 #9', '127.0.0.1', '2026-10-31 14:02:42');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1324', '12', '后台管理探针', 'comment', 'audit', '驳回评论 #9', '127.0.0.1', '2026-10-31 14:02:42');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1325', '12', '后台管理探针', 'comment', 'config', '更新评论配置', '127.0.0.1', '2026-10-31 14:02:42');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1326', '12', '后台管理探针', 'comment', 'config', '更新评论配置', '127.0.0.1', '2026-10-31 14:02:43');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1327', '12', '后台管理探针', 'comment', 'sensitive-word', '新增敏感词 1 个', '127.0.0.1', '2026-10-31 14:02:43');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1328', '12', '后台管理探针', 'comment', 'sensitive-word', '删除敏感词 #16', '127.0.0.1', '2026-10-31 14:02:43');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1329', '12', '后台管理探针', 'report', 'handle', '处理举报 #3', '127.0.0.1', '2026-10-31 14:02:43');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1330', '13', '权限边界探针', 'auth', 'login', '账号 probe_rbac_1_1031140243 登录成功', '127.0.0.1', '2026-10-31 14:02:43');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1331', '13', '权限边界探针', 'user', 'update', '编辑用户 #999999', '127.0.0.1', '2026-10-31 14:02:43');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1332', '13', '权限边界探针', 'user', 'status', '启用用户 #999999', '127.0.0.1', '2026-10-31 14:02:43');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1333', '13', '权限边界探针', 'user', 'reset-password', '重置用户密码 #999999', '127.0.0.1', '2026-10-31 14:02:43');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1334', '14', '权限边界探针', 'auth', 'login', '账号 probe_rbac_2_1031140243 登录成功', '127.0.0.1', '2026-10-31 14:02:44');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1335', '14', '权限边界探针', 'user', 'update', '编辑用户 #999999', '127.0.0.1', '2026-10-31 14:02:44');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1336', '14', '权限边界探针', 'user', 'status', '启用用户 #999999', '127.0.0.1', '2026-10-31 14:02:44');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1337', '15', '权限边界探针', 'auth', 'login', '账号 probe_rbac_3_1031140243 登录成功', '127.0.0.1', '2026-10-31 14:02:45');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1338', '1', 'BOSS', 'auth', 'login', '账号 admin 登录成功', '127.0.0.1', '2026-10-31 17:29:32');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1339', '1', 'BOSS', 'auth', 'logout', '退出登录', '127.0.0.1', '2026-10-31 17:30:48');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1340', '1', 'BOSS', 'auth', 'login', '账号 admin 登录成功', '127.0.0.1', '2026-10-31 17:30:51');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1341', '1', 'BOSS', 'content', 'export', '导出内容 10 篇', '127.0.0.1', '2026-10-31 17:33:04');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1342', '1', 'BOSS', 'content', 'delete', '删除内容：城市更新中的\"15分钟生活圈\"：从规划图走到日常烟火', '127.0.0.1', '2026-10-31 17:33:24');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1343', '1', 'BOSS', 'user', 'status', '禁用用户 #56', '127.0.0.1', '2026-10-31 17:34:31');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1344', '1', 'BOSS', 'user', 'status', '启用用户 #56', '127.0.0.1', '2026-10-31 17:34:32');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1345', '1', 'BOSS', 'user', 'status', '禁用用户 #57', '127.0.0.1', '2026-10-31 17:34:40');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1346', '1', 'BOSS', 'user', 'status', '启用用户 #57', '127.0.0.1', '2026-10-31 17:34:54');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1347', '1', 'BOSS', 'auth', 'login', '账号 admin 登录成功', '127.0.0.1', '2026-10-31 19:04:53');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1348', '1', 'BOSS', 'auth', 'login', '账号 admin 登录成功', '127.0.0.1', '2026-10-31 19:09:32');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1349', '1', 'BOSS', 'auth', 'login', '账号 admin 登录成功', '127.0.0.1', '2026-10-31 19:10:44');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1350', '1', 'BOSS', 'auth', 'login', '账号 admin 登录成功', '127.0.0.1', '2026-10-31 19:11:26');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1351', '1', 'BOSS', 'auth', 'login', '账号 admin 登录成功', '127.0.0.1', '2026-10-31 19:55:59');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1352', '1', 'BOSS', 'auth', 'login', '账号 admin 登录成功', '127.0.0.1', '2026-10-31 20:04:30');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1353', '1', 'BOSS', 'auth', 'login', '账号 admin 登录成功', '127.0.0.1', '2026-10-31 20:28:32');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1354', '1', 'BOSS', 'content', 'restore', '恢复内容：城市更新中的\"15分钟生活圈\"：从规划图走到日常烟火', '127.0.0.1', '2026-10-31 20:30:47');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1355', '1', 'BOSS', 'content', 'delete', '删除内容：城市更新中的\"15分钟生活圈\"：从规划图走到日常烟火', '127.0.0.1', '2026-10-31 20:30:52');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1356', '1', 'BOSS', 'content', 'delete', '删除内容：卫星互联网加速组网，\"空天地一体\"还有多远', '127.0.0.1', '2026-10-31 20:30:56');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1357', '1', 'BOSS', 'content', 'restore', '恢复内容：城市更新中的\"15分钟生活圈\"：从规划图走到日常烟火', '127.0.0.1', '2026-10-31 20:31:01');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1358', '1', 'BOSS', 'content', 'status', '将内容「具身智能走向产线：人形机器人的第一份\"正式工作\"」设为草稿', '127.0.0.1', '2026-10-31 20:52:10');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1359', '1', 'BOSS', 'content', 'status', '将内容「具身智能走向产线：人形机器人的第一份\"正式工作\"」设为草稿', '127.0.0.1', '2026-10-31 20:52:13');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1360', '1', 'BOSS', 'content', 'status', '将内容「具身智能走向产线：人形机器人的第一份\"正式工作\"」设为已发布', '127.0.0.1', '2026-10-31 20:52:15');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1361', '1', 'BOSS', 'content', 'status', '将内容「具身智能走向产线：人形机器人的第一份\"正式工作\"」设为已下架', '127.0.0.1', '2026-10-31 20:52:20');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1362', '1', 'BOSS', 'content', 'status', '将内容「具身智能走向产线：人形机器人的第一份\"正式工作\"」设为草稿', '127.0.0.1', '2026-10-31 20:52:26');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1363', '1', 'BOSS', 'content', 'status', '将内容「具身智能走向产线：人形机器人的第一份\"正式工作\"」设为已发布', '127.0.0.1', '2026-10-31 20:52:31');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1364', '1', 'BOSS', 'auth', 'login', '账号 admin 登录成功', '127.0.0.1', '2026-11-01 11:04:05');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1365', '1', 'BOSS', 'auth', 'login', '账号 admin 登录成功', '127.0.0.1', '2026-11-01 11:49:53');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1366', '1', 'BOSS', 'content', 'create', '新增内容：端侧大模型落地：手机厂商的算力与隐私权衡', '127.0.0.1', '2026-11-01 11:49:53');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1367', '1', 'BOSS', 'content', 'create', '新增内容：Chiplet 走向主流：先进封装如何延续摩尔定律', '127.0.0.1', '2026-11-01 11:49:53');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1368', '1', 'BOSS', 'content', 'create', '新增内容：固态电池量产前夜：三条技术路线的成本账', '127.0.0.1', '2026-11-01 11:49:53');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1369', '1', 'BOSS', 'content', 'create', '新增内容：GLP-1 之后：减重药物的下半场拼什么', '127.0.0.1', '2026-11-01 11:49:53');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1370', '1', 'BOSS', 'content', 'create', '新增内容：6G 标准博弈：从速率指标到场景定义', '127.0.0.1', '2026-11-01 11:49:54');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1371', '1', 'BOSS', 'content', 'create', '新增内容：自动驾驶数据闭环：影子模式还能走多远', '127.0.0.1', '2026-11-01 11:49:54');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1372', '1', 'BOSS', 'content', 'create', '新增内容：液冷储能电站：安全标准与度电成本', '127.0.0.1', '2026-11-01 11:49:54');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1373', '1', 'BOSS', 'content', 'create', '新增内容：商业航天的复用竞赛：发射成本还能降多少', '127.0.0.1', '2026-11-01 11:49:54');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1374', '1', 'BOSS', 'content', 'create', '新增内容：工业数字孪生：从可视化到可决策', '127.0.0.1', '2026-11-01 11:49:54');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1375', '1', 'BOSS', 'content', 'create', '新增内容：开源大模型的商业化边界', '127.0.0.1', '2026-11-01 11:49:54');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1376', '1', 'BOSS', 'auth', 'login', '账号 admin 登录成功', '127.0.0.1', '2026-11-01 11:50:27');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1377', '1', 'BOSS', 'auth', 'login', '账号 admin 登录成功', '127.0.0.1', '2026-11-01 11:56:15');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1378', '1', 'BOSS', 'auth', 'login', '账号 admin 登录成功', '127.0.0.1', '2026-11-01 11:59:16');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1379', '1', 'BOSS', 'auth', 'login', '账号 admin 登录成功', '127.0.0.1', '2026-11-01 12:00:42');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1380', '1', 'BOSS', 'auth', 'login', '账号 admin 登录成功', '127.0.0.1', '2026-11-01 12:01:27');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1381', '1', 'BOSS', 'auth', 'login', '账号 admin 登录成功', '127.0.0.1', '2026-11-01 12:02:31');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1382', '1', 'BOSS', 'auth', 'login', '账号 admin 登录成功', '127.0.0.1', '2026-11-01 12:03:53');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1383', '1', 'BOSS', 'auth', 'login', '账号 admin 登录成功', '127.0.0.1', '2026-11-01 12:08:08');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1384', '1', 'BOSS', 'auth', 'login', '账号 admin 登录成功', '127.0.0.1', '2026-11-01 18:56:29');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1385', '1', 'BOSS', 'auth', 'login', '账号 admin 登录成功', '127.0.0.1', '2026-11-02 09:23:35');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1386', '1', 'BOSS', 'content', 'delete', '删除内容：开源大模型的商业化边界', '127.0.0.1', '2026-11-02 09:27:39');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1387', '1', 'BOSS', 'content', 'delete', '删除内容：工业数字孪生：从可视化到可决策', '127.0.0.1', '2026-11-02 09:27:41');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1388', '1', 'BOSS', 'group', 'authorize', '分配用户组权限：只读访客', '127.0.0.1', '2026-11-02 09:30:17');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1389', '1', 'BOSS', 'auth', 'login', '账号 admin 登录成功', '127.0.0.1', '2026-11-02 09:44:13');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1390', '1', 'BOSS', 'content', 'create', '新增内容：低空经济起飞前夜：eVTOL 的适航与空域两道关', '127.0.0.1', '2026-11-02 09:44:14');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1391', '1', 'BOSS', 'content', 'create', '新增内容：合成生物制造：从实验室菌株到吨级产线', '127.0.0.1', '2026-11-02 09:44:14');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1392', '1', 'BOSS', 'content', 'create', '新增内容：算力网络调度：东数西算的\"最后一公里\"', '127.0.0.1', '2026-11-02 09:44:14');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1393', '1', 'BOSS', 'content', 'create', '新增内容：智能座舱摈弃堆屏：交互范式回到驾驶本身', '127.0.0.1', '2026-11-02 09:44:14');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1394', '1', 'BOSS', 'content', 'create', '新增内容：氢能重卡商业化：加氢站密度决定生死', '127.0.0.1', '2026-11-02 09:44:14');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1395', '1', 'BOSS', 'content', 'create', '新增内容：半导体设备国产化：清洗先行，光刻仍在爬坡', '127.0.0.1', '2026-11-02 09:44:14');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1396', '1', 'BOSS', 'content', 'create', '新增内容：跨境电商小包直邮：政策红利与合规成本', '127.0.0.1', '2026-11-02 09:44:14');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1397', '1', 'BOSS', 'content', 'create', '新增内容：在轨服务：卫星延寿如何变成一门生意', '127.0.0.1', '2026-11-02 09:44:15');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1398', '1', 'BOSS', 'content', 'create', '新增内容：农业无人机：从打药工具到农情数据入口', '127.0.0.1', '2026-11-02 09:44:15');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1399', '1', 'BOSS', 'content', 'create', '新增内容：医疗影像 AI：三类证之后的定价难题', '127.0.0.1', '2026-11-02 09:44:15');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1400', '1', 'BOSS', 'auth', 'login', '账号 admin 登录成功', '127.0.0.1', '2026-11-02 09:47:35');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1401', '1', 'BOSS', 'auth', 'login', '账号 admin 登录成功', '127.0.0.1', '2026-11-02 09:48:24');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1402', '1', 'BOSS', 'auth', 'logout', '退出登录', '127.0.0.1', '2026-11-02 09:53:38');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1403', '1', 'BOSS', 'auth', 'login', '账号 admin 登录成功', '127.0.0.1', '2026-11-02 09:53:39');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1404', '2', '内容运营', 'auth', 'login', '账号 editor 登录成功', '127.0.0.1', '2026-11-02 10:00:46');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1405', '2', '内容运营', 'auth', 'totp-enable', '启用两步验证', '127.0.0.1', '2026-11-02 10:00:47');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1406', '2', '内容运营', 'auth', 'login', '账号 editor 登录成功', '127.0.0.1', '2026-11-02 10:00:48');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1407', '0', '系统', 'auth', 'totp-recovery', '使用恢复码登录，剩余 7 个', '127.0.0.1', '2026-11-02 10:00:48');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1408', '2', '内容运营', 'auth', 'login', '账号 editor 登录成功', '127.0.0.1', '2026-11-02 10:00:48');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1409', '2', '内容运营', 'auth', 'login', '账号 editor 登录成功', '127.0.0.1', '2026-11-02 10:01:09');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1410', '2', '内容运营', 'auth', 'totp-enable', '启用两步验证', '127.0.0.1', '2026-11-02 10:01:10');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1411', '2', '内容运营', 'auth', 'totp-disable', '关闭两步验证', '127.0.0.1', '2026-11-02 10:01:10');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1412', '2', '内容运营', 'auth', 'login', '账号 editor 登录成功', '127.0.0.1', '2026-11-02 10:01:10');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1413', '2', '内容运营', 'auth', 'login', '账号 editor 登录成功', '127.0.0.1', '2026-11-02 10:03:04');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1414', '2', '内容运营', 'auth', 'login', '账号 editor 登录成功', '127.0.0.1', '2026-11-02 10:03:30');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1415', '2', '内容运营', 'auth', 'totp-enable', '启用两步验证', '127.0.0.1', '2026-11-02 10:03:41');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1416', '2', '内容运营', 'auth', 'login', '账号 editor 登录成功', '127.0.0.1', '2026-11-02 10:04:01');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1417', '2', '内容运营', 'auth', 'totp-enable', '启用两步验证', '127.0.0.1', '2026-11-02 10:04:12');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1418', '2', '内容运营', 'auth', 'login', '账号 editor 登录成功', '127.0.0.1', '2026-11-02 10:04:43');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1419', '2', '内容运营', 'auth', 'totp-enable', '启用两步验证', '127.0.0.1', '2026-11-02 10:04:54');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1420', '2', '内容运营', 'auth', 'login', '账号 editor 登录成功', '127.0.0.1', '2026-11-02 10:05:02');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1421', '1', 'BOSS', 'auth', 'login', '账号 admin 登录成功', '127.0.0.1', '2026-11-02 10:06:26');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1422', '1', 'BOSS', 'auth', 'logout', '退出登录', '127.0.0.1', '2026-11-02 10:08:25');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1423', '1', 'BOSS', 'auth', 'login', '账号 admin 登录成功', '127.0.0.1', '2026-11-02 10:08:33');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1424', '1', 'BOSS', 'auth', 'totp-enable', '启用两步验证', '127.0.0.1', '2026-11-02 10:14:49');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1425', '1', 'BOSS', 'auth', 'logout', '退出登录', '127.0.0.1', '2026-11-02 10:15:24');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1426', '1', 'BOSS', 'auth', 'login', '账号 admin 登录成功', '127.0.0.1', '2026-11-02 10:15:44');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1427', '1', 'BOSS', 'auth', 'logout', '退出登录', '127.0.0.1', '2026-11-02 10:24:04');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1428', '1', 'BOSS', 'auth', 'login', '账号 admin 登录成功', '127.0.0.1', '2026-11-02 10:24:29');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1429', '1', 'BOSS', 'auth', 'logout', '退出登录', '127.0.0.1', '2026-11-02 10:26:12');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1430', '2', '内容运营', 'auth', 'login', '账号 editor 登录成功', '127.0.0.1', '2026-11-02 10:26:15');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1431', '2', '内容运营', 'auth', 'logout', '退出登录', '127.0.0.1', '2026-11-02 10:26:31');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1432', '1', 'BOSS', 'auth', 'login', '账号 admin 登录成功', '127.0.0.1', '2026-11-02 10:26:44');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1433', '1', 'BOSS', 'auth', 'logout', '退出登录', '127.0.0.1', '2026-11-02 10:26:48');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1434', '1', 'BOSS', 'auth', 'login', '账号 admin 登录成功', '127.0.0.1', '2026-11-02 10:27:04');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1435', '2', '内容运营', 'auth', 'login', '账号 editor 登录成功', '127.0.0.1', '2026-11-02 10:31:42');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1436', '2', '内容运营', 'auth', 'login', '账号 editor 登录成功', '127.0.0.1', '2026-11-02 10:42:32');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1437', '2', '内容运营', 'auth', 'login', '账号 editor 登录成功', '127.0.0.1', '2026-11-02 10:42:32');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1438', '1', 'BOSS', 'auth', 'logout', '退出登录', '127.0.0.1', '2026-11-02 10:44:23');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1439', '2', '内容运营', 'auth', 'login', '账号 editor 登录成功', '127.0.0.1', '2026-11-02 10:44:25');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1440', '2', '内容运营', 'auth', 'logout', '退出登录', '127.0.0.1', '2026-11-02 10:44:33');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1441', '1', 'BOSS', 'auth', 'login', '账号 admin 登录成功', '127.0.0.1', '2026-11-02 10:44:53');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1442', '1', 'BOSS', 'auth', 'totp-disable', '关闭两步验证', '127.0.0.1', '2026-11-02 10:45:11');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1443', '1', 'BOSS', 'content', 'delete', '删除内容：医疗影像 AI：三类证之后的定价难题', '127.0.0.1', '2026-11-02 10:46:05');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1444', '1', 'BOSS', 'content', 'delete', '删除内容：农业无人机：从打药工具到农情数据入口', '127.0.0.1', '2026-11-02 10:46:07');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1445', '1', 'BOSS', 'auth', 'login', '账号 admin 登录成功', '127.0.0.1', '2026-11-02 10:54:12');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1446', '1', 'BOSS', 'auth', 'login', '账号 admin 登录成功', '127.0.0.1', '2026-11-02 10:55:25');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1447', '1', 'BOSS', 'auth', 'login', '账号 admin 登录成功', '127.0.0.1', '2026-11-02 10:56:00');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1448', '1', 'BOSS', 'auth', 'login', '账号 admin 登录成功', '127.0.0.1', '2026-11-02 10:56:47');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1449', '2', '内容运营', 'auth', 'login', '账号 editor 登录成功', '127.0.0.1', '2026-11-02 11:03:46');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1450', '2', '内容运营', 'auth', 'profile', '修改个人资料', '127.0.0.1', '2026-11-02 11:03:46');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1451', '2', '编辑小张', 'auth', 'profile', '修改个人资料', '127.0.0.1', '2026-11-02 11:03:46');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1452', '2', '编辑小张', 'auth', 'profile', '修改个人资料', '127.0.0.1', '2026-11-02 11:03:47');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1453', '2', '内容运营', 'auth', 'login', '账号 editor 登录成功', '127.0.0.1', '2026-11-02 11:04:24');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1454', '2', '内容运营', 'auth', 'profile', '修改个人资料', '127.0.0.1', '2026-11-02 11:04:33');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1455', '2', '编辑小张', 'auth', 'profile', '修改个人资料', '127.0.0.1', '2026-11-02 11:04:36');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1456', '2', '内容运营', 'auth', 'password', '修改登录密码', '127.0.0.1', '2026-11-02 11:04:43');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1457', '2', '内容运营', 'auth', 'login', '账号 editor 登录成功', '127.0.0.1', '2026-11-02 11:04:48');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1458', '2', '内容运营', 'auth', 'login', '账号 editor 登录成功', '127.0.0.1', '2026-11-02 11:05:40');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1459', '2', '内容运营', 'auth', 'profile', '修改个人资料', '127.0.0.1', '2026-11-02 11:05:49');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1460', '2', '编辑小张', 'auth', 'profile', '修改个人资料', '127.0.0.1', '2026-11-02 11:05:51');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1461', '2', '内容运营', 'auth', 'password', '修改登录密码', '127.0.0.1', '2026-11-02 11:05:59');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1462', '2', '内容运营', 'auth', 'login', '账号 editor 登录成功', '127.0.0.1', '2026-11-02 11:06:03');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1463', '2', '内容运营', 'auth', 'login', '账号 editor 登录成功', '127.0.0.1', '2026-11-02 11:07:09');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1464', '2', '内容运营', 'auth', 'profile', '修改个人资料', '127.0.0.1', '2026-11-02 11:07:18');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1465', '2', '编辑小张', 'auth', 'profile', '修改个人资料', '127.0.0.1', '2026-11-02 11:07:20');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1466', '2', '内容运营', 'auth', 'password', '修改登录密码', '127.0.0.1', '2026-11-02 11:07:27');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1467', '2', '内容运营', 'auth', 'login', '账号 editor 登录成功', '127.0.0.1', '2026-11-02 11:07:32');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1468', '2', '内容运营', 'auth', 'login', '账号 editor 登录成功', '127.0.0.1', '2026-11-02 11:22:32');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1469', '1', 'BOSS', 'auth', 'login', '账号 admin 登录成功', '127.0.0.1', '2026-11-02 17:36:39');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1470', '1', 'BOSS', 'auth', 'logout', '退出登录', '127.0.0.1', '2026-11-02 17:40:18');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1471', '1', 'BOSS', 'auth', 'login', '账号 admin 登录成功', '127.0.0.1', '2026-11-02 17:40:24');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1472', '1', 'BOSS', 'auth', 'login', '账号 admin 登录成功', '127.0.0.1', '2026-11-02 19:48:09');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1473', '1', 'BOSS', 'pet', 'create', '为用户 #56 创建宠物 #3（xmas-tree）', '127.0.0.1', '2026-12-10 10:05:40');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1474', '1', 'BOSS', 'pet', 'license-status', '停用宠物 #3 的激活码', '127.0.0.1', '2026-12-10 10:05:42');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1475', '1', 'BOSS', 'pet', 'license-status', '启用宠物 #3 的激活码', '127.0.0.1', '2026-12-10 10:05:43');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1476', '1', 'BOSS', 'pet', 'rotate', '轮换宠物激活码 #3', '127.0.0.1', '2026-12-10 10:05:43');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1477', '1', 'BOSS', 'pet', 'status', '停用宠物 #3', '127.0.0.1', '2026-12-10 10:05:43');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1478', '1', 'BOSS', 'pet', 'status', '启用宠物 #3', '127.0.0.1', '2026-12-10 10:05:44');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1479', '1', 'BOSS', 'pet', 'create', '为用户 #56 创建宠物 #4（xmas-tree）', '127.0.0.1', '2026-12-10 10:06:09');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1480', '1', 'BOSS', 'pet', 'license-status', '停用宠物 #4 的激活码', '127.0.0.1', '2026-12-10 10:06:12');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1481', '1', 'BOSS', 'pet', 'license-status', '启用宠物 #4 的激活码', '127.0.0.1', '2026-12-10 10:06:12');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1482', '1', 'BOSS', 'pet', 'rotate', '轮换宠物激活码 #4', '127.0.0.1', '2026-12-10 10:06:12');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1483', '1', 'BOSS', 'pet', 'status', '停用宠物 #4', '127.0.0.1', '2026-12-10 10:06:13');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1484', '1', 'BOSS', 'pet', 'status', '启用宠物 #4', '127.0.0.1', '2026-12-10 10:06:14');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1485', '1', 'BOSS', 'pet', 'create', '为用户 #56 创建宠物 #5（xmas-tree）', '127.0.0.1', '2026-12-10 11:29:29');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1486', '1', 'BOSS', 'pet', 'create', '为用户 #56 创建宠物 #6（xmas-tree）', '127.0.0.1', '2026-12-10 11:29:54');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1487', '1', 'BOSS', 'pet', 'create', '为用户 #56 创建宠物 #7（xmas-tree）', '127.0.0.1', '2026-12-10 12:47:01');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1488', '1', 'BOSS', 'pet', 'create', '为用户 #56 创建宠物 #8（xmas-tree）', '127.0.0.1', '2026-12-10 12:52:19');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1489', '1', 'BOSS', 'pet-template', 'upload', '上传模板 #1：ʥ????????（78553963 字节）', '127.0.0.1', '2026-12-10 13:40:10');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1490', '1', 'BOSS', 'pet-template', 'status', '停用模板 #1', '127.0.0.1', '2026-12-10 13:41:12');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1491', '1', 'BOSS', 'pet-template', 'status', '启用模板 #1', '127.0.0.1', '2026-12-10 13:41:13');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1492', '1', 'BOSS', 'pet-template', 'upload', '上传模板 #2：中文编码测试模板（2 字节）', '127.0.0.1', '2026-12-10 13:42:36');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1493', '1', 'BOSS', 'pet-template', 'update', '编辑模板 #2', '127.0.0.1', '2026-12-10 13:43:08');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1494', '1', 'BOSS', 'pet-template', 'delete', '删除模板 #2：中文编码测试模板', '127.0.0.1', '2026-12-10 13:43:31');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1495', '1', 'BOSS', 'pet-template', 'delete', '删除模板 #1：圣诞树桌宠', '127.0.0.1', '2026-12-10 13:43:46');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1496', '10', '模板绑定测试管理员', 'auth', 'login', '账号 tmp_admin_cc94d0 登录成功', '127.0.0.1', '2026-12-10 13:58:06');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1497', '10', '模板绑定测试管理员', 'pet', 'create', '为用户 #81 创建宠物 #14（模板 #6 xmas-tree@9.9.9-b6bd）', '127.0.0.1', '2026-12-10 13:58:06');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1498', '11', '上传模板测试', 'auth', 'login', '账号 tmp_up_7edb3f 登录成功', '127.0.0.1', '2026-12-10 14:02:35');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1499', '12', '上传模板测试', 'auth', 'login', '账号 tmp_up_1b8806 登录成功', '127.0.0.1', '2026-12-10 14:02:55');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1500', '13', '上传模板测试', 'auth', 'login', '账号 tmp_up_3fdefe 登录成功', '127.0.0.1', '2026-12-10 14:03:05');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1501', '13', '上传模板测试', 'pet-template', 'upload', '上传模板 #7：圣诞树桌宠 2.0.1（78554502 字节）', '127.0.0.1', '2026-12-10 14:04:09');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1502', '13', '上传模板测试', 'pet', 'create', '为用户 #84 创建宠物 #15（模板 #7 xmas-tree@2.0.1）', '127.0.0.1', '2026-12-10 14:04:42');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1503', '13', '上传模板测试', 'pet-template', 'delete', '删除模板 #7：圣诞树桌宠 2.0.1', '127.0.0.1', '2026-12-10 14:04:42');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1504', '14', 'lv', 'auth', 'login', '账号 tmp_lv_35e278 登录成功', '127.0.0.1', '2026-12-10 14:40:10');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1505', '1', 'BOSS', 'auth', 'login', '账号 admin 登录成功', '127.0.0.1', '2026-12-10 20:15:46');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1506', '1', 'BOSS', 'auth', 'login', '账号 admin 登录成功', '127.0.0.1', '2026-12-10 20:15:49');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1507', '1', 'BOSS', 'pet', 'config', '更新成长规则：抚摸经验 1 → 2；等级上限 0 → 50', '127.0.0.1', '2026-12-10 20:15:50');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1508', '1', 'BOSS', 'pet', 'config', '更新成长规则：抚摸经验 2 → 1；等级上限 50 → 0', '127.0.0.1', '2026-12-10 20:15:55');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1509', '1', 'BOSS', 'auth', 'login', '账号 admin 登录成功', '127.0.0.1', '2026-12-10 20:22:56');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1510', '1', 'BOSS', 'pet', 'config', '更新成长规则：喂食增加饱食度 20 → 25；抚摸增加心情 5 → 7', '127.0.0.1', '2026-12-10 20:23:02');
INSERT INTO `zsk_operation_log` (`id`, `admin_id`, `admin_name`, `module`, `action`, `description`, `ip`, `create_time`) VALUES ('1511', '1', 'BOSS', 'pet', 'config', '更新成长规则：喂食增加饱食度 25 → 20；抚摸增加心情 7 → 5', '127.0.0.1', '2026-12-10 20:23:03');

DROP TABLE IF EXISTS `zsk_pet`;
CREATE TABLE `zsk_pet` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT COMMENT '主键',
  `user_id` int(10) unsigned NOT NULL DEFAULT '0' COMMENT '归属用户ID（zsk_user.id）',
  `pet_type` varchar(50) NOT NULL DEFAULT '' COMMENT '宠物类型标识，如 xmas-tree',
  `template_id` int(10) unsigned NOT NULL DEFAULT '0' COMMENT '来源模板ID',
  `template_key` varchar(120) NOT NULL DEFAULT '' COMMENT '模板标识 pet_type@version',
  `name` varchar(50) NOT NULL DEFAULT '' COMMENT '宠物昵称',
  `level` smallint(5) unsigned NOT NULL DEFAULT '1' COMMENT '等级',
  `exp` int(10) unsigned NOT NULL DEFAULT '0' COMMENT '经验值',
  `hunger` tinyint(3) unsigned NOT NULL DEFAULT '80' COMMENT '饱食度 0-100',
  `mood` tinyint(3) unsigned NOT NULL DEFAULT '80' COMMENT '心情 0-100',
  `state` text COMMENT '扩展状态JSON（各宠物自定义，如圣诞树的笑脸/礼物）',
  `status` tinyint(1) NOT NULL DEFAULT '1' COMMENT '状态 1正常 0停用',
  `last_interact_time` datetime DEFAULT NULL COMMENT '最近一次真实互动时间（展示用）',
  `last_tick_time` datetime DEFAULT NULL COMMENT '衰减结算检查点（防止轮询重置衰减）',
  `create_time` datetime DEFAULT NULL,
  `update_time` datetime DEFAULT NULL,
  `delete_time` datetime DEFAULT NULL COMMENT '软删除时间',
  PRIMARY KEY (`id`),
  KEY `idx_user` (`user_id`),
  KEY `idx_user_type` (`user_id`,`pet_type`),
  KEY `idx_status` (`status`),
  KEY `idx_delete` (`delete_time`),
  KEY `idx_pet_template` (`template_id`)
) ENGINE=InnoDB AUTO_INCREMENT=17 DEFAULT CHARSET=utf8mb4 COMMENT='桌面宠物实例表';

DROP TABLE IF EXISTS `zsk_pet_device`;
CREATE TABLE `zsk_pet_device` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT COMMENT '主键',
  `license_id` int(10) unsigned NOT NULL DEFAULT '0' COMMENT '激活码ID',
  `pet_id` int(10) unsigned NOT NULL DEFAULT '0' COMMENT '宠物ID',
  `user_id` int(10) unsigned NOT NULL DEFAULT '0' COMMENT '用户ID',
  `device_id` varchar(120) NOT NULL DEFAULT '' COMMENT '客户端设备唯一标识',
  `device_name` varchar(120) NOT NULL DEFAULT '' COMMENT '设备名称（用户可读）',
  `last_ip` varchar(45) NOT NULL DEFAULT '' COMMENT '最近激活/同步IP',
  `last_seen_time` datetime DEFAULT NULL COMMENT '最近在线时间',
  `status` tinyint(1) NOT NULL DEFAULT '1' COMMENT '状态 1正常 0已解绑',
  `create_time` datetime DEFAULT NULL,
  `update_time` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_license_device` (`license_id`,`device_id`),
  KEY `idx_pet` (`pet_id`),
  KEY `idx_user` (`user_id`)
) ENGINE=InnoDB AUTO_INCREMENT=16 DEFAULT CHARSET=utf8mb4 COMMENT='宠物设备绑定表';

DROP TABLE IF EXISTS `zsk_pet_license`;
CREATE TABLE `zsk_pet_license` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT COMMENT '主键',
  `pet_id` int(10) unsigned NOT NULL DEFAULT '0' COMMENT '宠物ID',
  `template_id` int(10) unsigned NOT NULL DEFAULT '0' COMMENT '绑定的模板ID',
  `template_key` varchar(120) NOT NULL DEFAULT '' COMMENT '绑定的模板标识，激活时必须匹配',
  `user_id` int(10) unsigned NOT NULL DEFAULT '0' COMMENT '归属用户ID',
  `code` varchar(64) NOT NULL DEFAULT '' COMMENT '激活码（明文，随机生成）',
  `max_devices` int(10) unsigned NOT NULL DEFAULT '3' COMMENT '允许同时绑定的设备数',
  `status` tinyint(1) NOT NULL DEFAULT '1' COMMENT '状态 1启用 0停用',
  `expire_time` datetime DEFAULT NULL COMMENT '过期时间，NULL 表示长期有效',
  `last_used_time` datetime DEFAULT NULL COMMENT '最近一次激活时间',
  `create_time` datetime DEFAULT NULL,
  `update_time` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_code` (`code`),
  UNIQUE KEY `uk_pet` (`pet_id`),
  KEY `idx_user` (`user_id`),
  KEY `idx_status` (`status`),
  KEY `idx_license_template` (`template_id`)
) ENGINE=InnoDB AUTO_INCREMENT=16 DEFAULT CHARSET=utf8mb4 COMMENT='宠物激活码表';

DROP TABLE IF EXISTS `zsk_pet_log`;
CREATE TABLE `zsk_pet_log` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT COMMENT '主键',
  `pet_id` int(10) unsigned NOT NULL DEFAULT '0' COMMENT '宠物ID',
  `user_id` int(10) unsigned NOT NULL DEFAULT '0' COMMENT '用户ID',
  `action` varchar(30) NOT NULL DEFAULT '' COMMENT '动作 feed/water/pat/levelup/rename/system',
  `detail` varchar(255) NOT NULL DEFAULT '' COMMENT '描述',
  `exp_delta` int(11) NOT NULL DEFAULT '0' COMMENT '本次经验变化',
  `level_after` smallint(5) unsigned NOT NULL DEFAULT '0' COMMENT '记录后的等级',
  `device_id` varchar(120) NOT NULL DEFAULT '' COMMENT '来源设备',
  `create_time` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_pet_create` (`pet_id`,`create_time`),
  KEY `idx_user` (`user_id`),
  KEY `idx_action` (`action`)
) ENGINE=InnoDB AUTO_INCREMENT=21 DEFAULT CHARSET=utf8mb4 COMMENT='宠物成长日志表';

DROP TABLE IF EXISTS `zsk_pet_template`;
CREATE TABLE `zsk_pet_template` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT COMMENT '主键',
  `name` varchar(80) NOT NULL DEFAULT '' COMMENT '模板名称，前台展示',
  `pet_type` varchar(50) NOT NULL DEFAULT 'xmas-tree' COMMENT '宠物类型标识，与客户端一致',
  `version` varchar(30) NOT NULL DEFAULT '' COMMENT '版本号，如 2.0.0',
  `template_key` varchar(120) NOT NULL DEFAULT '' COMMENT '模板标识 pet_type@version，客户端据此校验',
  `description` varchar(255) NOT NULL DEFAULT '' COMMENT '一句话说明，前台展示',
  `file_name` varchar(255) NOT NULL DEFAULT '' COMMENT '上传时的原始文件名',
  `path` varchar(255) NOT NULL DEFAULT '' COMMENT '相对 runtime/pet-template 的存储路径',
  `ext` varchar(10) NOT NULL DEFAULT '' COMMENT '扩展名 exe/msi/zip',
  `size` int(10) unsigned NOT NULL DEFAULT '0' COMMENT '文件字节数',
  `downloads` int(10) unsigned NOT NULL DEFAULT '0' COMMENT '下载次数',
  `sort` smallint(5) unsigned NOT NULL DEFAULT '0' COMMENT '排序，越大越靠前',
  `status` tinyint(1) NOT NULL DEFAULT '1' COMMENT '1启用（前台可见可下载）0停用',
  `admin_id` int(10) unsigned NOT NULL DEFAULT '0' COMMENT '上传管理员ID',
  `create_time` datetime DEFAULT NULL,
  `update_time` datetime DEFAULT NULL,
  `delete_time` datetime DEFAULT NULL COMMENT '软删除时间',
  PRIMARY KEY (`id`),
  KEY `idx_status_sort` (`status`,`sort`),
  KEY `idx_delete` (`delete_time`),
  KEY `idx_template_key` (`template_key`)
) ENGINE=InnoDB AUTO_INCREMENT=12 DEFAULT CHARSET=utf8mb4 COMMENT='桌面宠物安装包模板表';

INSERT INTO `zsk_pet_template` (`id`, `name`, `pet_type`, `version`, `template_key`, `description`, `file_name`, `path`, `ext`, `size`, `downloads`, `sort`, `status`, `admin_id`, `create_time`, `update_time`, `delete_time`) VALUES ('1', '圣诞树桌宠', 'xmas-tree', '2.0.0', 'xmas-tree@2.0.0', '一棵会长大、能喂食浇水抚摸的圣诞树', '圣诞树桌宠 Setup 2.0.0.exe', '20261210/134010_fa0c8f5473ce.exe', 'exe', '78553963', '1', '10', '1', '1', '2026-12-10 13:40:10', '2026-12-10 13:43:46', '2026-12-10 13:43:46');
INSERT INTO `zsk_pet_template` (`id`, `name`, `pet_type`, `version`, `template_key`, `description`, `file_name`, `path`, `ext`, `size`, `downloads`, `sort`, `status`, `admin_id`, `create_time`, `update_time`, `delete_time`) VALUES ('2', '中文编码测试模板', 'xmas-tree', '9.9.9', 'xmas-tree@9.9.9', '', '中文测试安装包.exe', '20261210/134236_55b9720dd568.exe', 'exe', '2', '0', '0', '1', '1', '2026-12-10 13:42:36', '2026-12-10 13:43:31', '2026-12-10 13:43:31');
INSERT INTO `zsk_pet_template` (`id`, `name`, `pet_type`, `version`, `template_key`, `description`, `file_name`, `path`, `ext`, `size`, `downloads`, `sort`, `status`, `admin_id`, `create_time`, `update_time`, `delete_time`) VALUES ('7', '圣诞树桌宠 2.0.1', 'xmas-tree', '2.0.1', 'xmas-tree@2.0.1', '', '圣诞树桌宠 Setup 2.0.1.exe', '20261210/140409_0716b39a0ef9.exe', 'exe', '78554502', '0', '0', '1', '13', '2026-12-10 14:04:09', '2026-12-10 14:04:42', '2026-12-10 14:04:42');

DROP TABLE IF EXISTS `zsk_sensitive_word`;
CREATE TABLE `zsk_sensitive_word` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT COMMENT '主键',
  `word` varchar(50) NOT NULL DEFAULT '' COMMENT '敏感词',
  `level` tinyint(1) NOT NULL DEFAULT '2' COMMENT '处理级别 1仅提醒 2替换 3拦截并转待审',
  `replacement` varchar(50) NOT NULL DEFAULT '***' COMMENT '替换文本',
  `status` tinyint(1) NOT NULL DEFAULT '1' COMMENT '状态 1启用 0禁用',
  `create_time` datetime DEFAULT NULL,
  `update_time` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_word` (`word`),
  KEY `idx_status` (`status`)
) ENGINE=InnoDB AUTO_INCREMENT=16 DEFAULT CHARSET=utf8mb4 COMMENT='敏感词库表';

INSERT INTO `zsk_sensitive_word` (`id`, `word`, `level`, `replacement`, `status`, `create_time`, `update_time`) VALUES ('1', '加微信', '2', '***', '1', '2026-10-31 10:04:42', '2026-10-31 12:29:07');
INSERT INTO `zsk_sensitive_word` (`id`, `word`, `level`, `replacement`, `status`, `create_time`, `update_time`) VALUES ('2', '加v信', '2', '***', '1', '2026-10-31 10:04:42', '2026-10-31 12:29:07');
INSERT INTO `zsk_sensitive_word` (`id`, `word`, `level`, `replacement`, `status`, `create_time`, `update_time`) VALUES ('3', '加微', '2', '***', '1', '2026-10-31 10:04:42', '2026-10-31 12:29:07');
INSERT INTO `zsk_sensitive_word` (`id`, `word`, `level`, `replacement`, `status`, `create_time`, `update_time`) VALUES ('4', '私聊', '1', '', '1', '2026-10-31 10:04:42', '2026-10-31 12:29:07');
INSERT INTO `zsk_sensitive_word` (`id`, `word`, `level`, `replacement`, `status`, `create_time`, `update_time`) VALUES ('5', '扫码', '2', '***', '1', '2026-10-31 10:04:42', '2026-10-31 12:29:07');
INSERT INTO `zsk_sensitive_word` (`id`, `word`, `level`, `replacement`, `status`, `create_time`, `update_time`) VALUES ('6', '刷单', '3', '', '1', '2026-10-31 10:04:42', '2026-10-31 12:29:07');
INSERT INTO `zsk_sensitive_word` (`id`, `word`, `level`, `replacement`, `status`, `create_time`, `update_time`) VALUES ('7', '刷信誉', '3', '', '1', '2026-10-31 10:04:42', '2026-10-31 12:29:07');
INSERT INTO `zsk_sensitive_word` (`id`, `word`, `level`, `replacement`, `status`, `create_time`, `update_time`) VALUES ('8', '代刷', '3', '', '1', '2026-10-31 10:04:42', '2026-10-31 12:29:07');
INSERT INTO `zsk_sensitive_word` (`id`, `word`, `level`, `replacement`, `status`, `create_time`, `update_time`) VALUES ('9', '兼职日结', '3', '', '1', '2026-10-31 10:04:42', '2026-10-31 12:29:07');
INSERT INTO `zsk_sensitive_word` (`id`, `word`, `level`, `replacement`, `status`, `create_time`, `update_time`) VALUES ('10', '日入过万', '3', '', '1', '2026-10-31 10:04:42', '2026-10-31 12:29:07');
INSERT INTO `zsk_sensitive_word` (`id`, `word`, `level`, `replacement`, `status`, `create_time`, `update_time`) VALUES ('11', '低价出售', '2', '***', '1', '2026-10-31 10:04:42', '2026-10-31 12:29:07');
INSERT INTO `zsk_sensitive_word` (`id`, `word`, `level`, `replacement`, `status`, `create_time`, `update_time`) VALUES ('12', '内部渠道', '2', '***', '1', '2026-10-31 10:04:42', '2026-10-31 12:29:07');
INSERT INTO `zsk_sensitive_word` (`id`, `word`, `level`, `replacement`, `status`, `create_time`, `update_time`) VALUES ('13', '包过', '2', '***', '1', '2026-10-31 10:04:42', '2026-10-31 12:29:07');
INSERT INTO `zsk_sensitive_word` (`id`, `word`, `level`, `replacement`, `status`, `create_time`, `update_time`) VALUES ('14', '点击链接', '1', '', '1', '2026-10-31 10:04:42', '2026-10-31 12:29:07');
INSERT INTO `zsk_sensitive_word` (`id`, `word`, `level`, `replacement`, `status`, `create_time`, `update_time`) VALUES ('15', '免费领取', '1', '', '1', '2026-10-31 10:04:42', '2026-10-31 12:29:07');

DROP TABLE IF EXISTS `zsk_setting`;
CREATE TABLE `zsk_setting` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT COMMENT '主键',
  `group` varchar(30) NOT NULL DEFAULT 'site' COMMENT '分组 comment / points / site',
  `key` varchar(50) NOT NULL DEFAULT '' COMMENT '配置键',
  `value` varchar(500) NOT NULL DEFAULT '' COMMENT '配置值（统一按字符串存，取用时转型）',
  `name` varchar(60) NOT NULL DEFAULT '' COMMENT '显示名，后台表单用',
  `remark` varchar(255) NOT NULL DEFAULT '' COMMENT '说明',
  `update_time` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_group_key` (`group`,`key`),
  KEY `idx_group` (`group`)
) ENGINE=InnoDB AUTO_INCREMENT=58 DEFAULT CHARSET=utf8mb4 COMMENT='站点配置表';

INSERT INTO `zsk_setting` (`id`, `group`, `key`, `value`, `name`, `remark`, `update_time`) VALUES ('1', 'comment', 'enabled', '1', '开启评论', '关闭后前台不展示评论区且禁止提交', '2026-10-31 10:35:12');
INSERT INTO `zsk_setting` (`id`, `group`, `key`, `value`, `name`, `remark`, `update_time`) VALUES ('2', 'comment', 'audit_first', '0', '先审后发', '开启后评论默认待审，审核通过才对外可见', '2026-10-31 14:02:43');
INSERT INTO `zsk_setting` (`id`, `group`, `key`, `value`, `name`, `remark`, `update_time`) VALUES ('3', 'comment', 'min_length', '2', '评论最小长度', '短于此长度直接拒绝', '2026-10-31 10:35:12');
INSERT INTO `zsk_setting` (`id`, `group`, `key`, `value`, `name`, `remark`, `update_time`) VALUES ('4', 'comment', 'max_length', '500', '评论最大长度', '超出直接拒绝', '2026-10-31 10:35:12');
INSERT INTO `zsk_setting` (`id`, `group`, `key`, `value`, `name`, `remark`, `update_time`) VALUES ('5', 'points', 'signin_base', '5', '签到基础积分', '每日首次签到赠送', '2026-10-31 14:02:42');
INSERT INTO `zsk_setting` (`id`, `group`, `key`, `value`, `name`, `remark`, `update_time`) VALUES ('6', 'points', 'signin_bonus', '10', '连续签到奖励', '连续签到 7 天的额外奖励', '2026-10-31 12:25:28');
INSERT INTO `zsk_setting` (`id`, `group`, `key`, `value`, `name`, `remark`, `update_time`) VALUES ('7', 'points', 'comment_gain', '2', '评论获得积分', '每发表一条通过审核的评论', '2026-10-31 12:25:28');
INSERT INTO `zsk_setting` (`id`, `group`, `key`, `value`, `name`, `remark`, `update_time`) VALUES ('8', 'points', 'comment_daily_limit', '10', '评论每日积分上限', '防止刷评论刷积分', '2026-10-31 12:25:28');
INSERT INTO `zsk_setting` (`id`, `group`, `key`, `value`, `name`, `remark`, `update_time`) VALUES ('9', 'points', 'exp_per_comment', '5', '评论获得经验', '每发表一条通过审核的评论', '2026-10-31 12:25:28');
INSERT INTO `zsk_setting` (`id`, `group`, `key`, `value`, `name`, `remark`, `update_time`) VALUES ('10', 'points', 'signin_exp', '5', '签到获得经验', '每日首次签到赠送', '2026-10-31 12:25:28');
INSERT INTO `zsk_setting` (`id`, `group`, `key`, `value`, `name`, `remark`, `update_time`) VALUES ('11', 'pet', 'feed_cd', '600', '喂食冷却(秒)', '两次喂食的最小间隔', '2026-12-10 10:02:56');
INSERT INTO `zsk_setting` (`id`, `group`, `key`, `value`, `name`, `remark`, `update_time`) VALUES ('12', 'pet', 'water_cd', '600', '喝水冷却(秒)', '两次喝水的最小间隔', '2026-12-10 10:02:56');
INSERT INTO `zsk_setting` (`id`, `group`, `key`, `value`, `name`, `remark`, `update_time`) VALUES ('13', 'pet', 'pat_cd', '60', '抚摸冷却(秒)', '两次抚摸的最小间隔', '2026-12-10 10:02:56');
INSERT INTO `zsk_setting` (`id`, `group`, `key`, `value`, `name`, `remark`, `update_time`) VALUES ('14', 'pet', 'exp_feed', '3', '喂食经验', '每次喂食获得的经验', '2026-12-10 10:02:56');
INSERT INTO `zsk_setting` (`id`, `group`, `key`, `value`, `name`, `remark`, `update_time`) VALUES ('15', 'pet', 'exp_water', '2', '喝水经验', '每次喝水获得的经验', '2026-12-10 10:02:56');
INSERT INTO `zsk_setting` (`id`, `group`, `key`, `value`, `name`, `remark`, `update_time`) VALUES ('16', 'pet', 'exp_pat', '1', '抚摸经验', '每次抚摸获得的经验', '2026-12-10 20:15:55');
INSERT INTO `zsk_setting` (`id`, `group`, `key`, `value`, `name`, `remark`, `update_time`) VALUES ('17', 'pet', 'decay_sec', '1200', '衰减间隔(秒)', '每隔该秒数饱食度与心情各 -1', '2026-12-10 20:15:18');
INSERT INTO `zsk_setting` (`id`, `group`, `key`, `value`, `name`, `remark`, `update_time`) VALUES ('18', 'pet', 'max_devices_default', '3', '默认激活设备数', '新建激活码时未指定则用该值', '2026-12-10 10:02:56');
INSERT INTO `zsk_setting` (`id`, `group`, `key`, `value`, `name`, `remark`, `update_time`) VALUES ('19', 'pet', 'level_step', '100', '每级所需经验', '等级 = 经验 / 该值 + 1', '2026-12-10 20:15:18');
INSERT INTO `zsk_setting` (`id`, `group`, `key`, `value`, `name`, `remark`, `update_time`) VALUES ('20', 'pet', 'token_ttl', '604800', '访问令牌有效期(秒)', '宠物客户端 Access Token 有效期，默认 7 天', '2026-12-10 10:02:56');
INSERT INTO `zsk_setting` (`id`, `group`, `key`, `value`, `name`, `remark`, `update_time`) VALUES ('21', 'pet', 'refresh_ttl', '31536000', '刷新令牌有效期(秒)', '宠物客户端 Refresh Token 有效期，默认 365 天', '2026-12-10 10:02:56');
INSERT INTO `zsk_setting` (`id`, `group`, `key`, `value`, `name`, `remark`, `update_time`) VALUES ('46', 'pet', 'decay_hunger', '1', '每次饱食度下降', '每结算一次扣掉的饱食度，0 表示不衰减', '2026-12-10 20:22:42');
INSERT INTO `zsk_setting` (`id`, `group`, `key`, `value`, `name`, `remark`, `update_time`) VALUES ('47', 'pet', 'decay_mood', '1', '每次心情下降', '每结算一次扣掉的心情，0 表示不衰减', '2026-12-10 20:22:42');
INSERT INTO `zsk_setting` (`id`, `group`, `key`, `value`, `name`, `remark`, `update_time`) VALUES ('48', 'pet', 'level_max', '0', '等级上限', '超过该等级不再升级，0 表示不限制', '2026-12-10 20:22:42');
INSERT INTO `zsk_setting` (`id`, `group`, `key`, `value`, `name`, `remark`, `update_time`) VALUES ('49', 'pet', 'feed_hunger', '20', '喂食增加饱食度', '每次喂食提升的饱食度，超过 100 按 100 算', '2026-12-10 20:23:03');
INSERT INTO `zsk_setting` (`id`, `group`, `key`, `value`, `name`, `remark`, `update_time`) VALUES ('50', 'pet', 'feed_mood', '0', '喂食增加心情', '每次喂食提升的心情，0 表示不加', '2026-12-10 20:22:47');
INSERT INTO `zsk_setting` (`id`, `group`, `key`, `value`, `name`, `remark`, `update_time`) VALUES ('51', 'pet', 'water_hunger', '0', '喝水增加饱食度', '每次喝水提升的饱食度，0 表示不加', '2026-12-10 20:22:47');
INSERT INTO `zsk_setting` (`id`, `group`, `key`, `value`, `name`, `remark`, `update_time`) VALUES ('52', 'pet', 'water_mood', '10', '喝水增加心情', '每次喝水提升的心情，超过 100 按 100 算', '2026-12-10 20:22:47');
INSERT INTO `zsk_setting` (`id`, `group`, `key`, `value`, `name`, `remark`, `update_time`) VALUES ('53', 'pet', 'pat_hunger', '0', '抚摸增加饱食度', '每次抚摸提升的饱食度，0 表示不加', '2026-12-10 20:22:47');
INSERT INTO `zsk_setting` (`id`, `group`, `key`, `value`, `name`, `remark`, `update_time`) VALUES ('54', 'pet', 'pat_mood', '5', '抚摸增加心情', '每次抚摸提升的心情，超过 100 按 100 算', '2026-12-10 20:23:03');

DROP TABLE IF EXISTS `zsk_tag`;
CREATE TABLE `zsk_tag` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT COMMENT '主键',
  `name` varchar(50) NOT NULL DEFAULT '' COMMENT '标签名',
  `slug` varchar(60) NOT NULL DEFAULT '' COMMENT '别名，用于 URL',
  `count` int(10) unsigned NOT NULL DEFAULT '0' COMMENT '引用内容数',
  `sort` int(11) NOT NULL DEFAULT '0' COMMENT '排序，越大越前',
  `status` tinyint(1) NOT NULL DEFAULT '1' COMMENT '状态：1启用 0禁用',
  `create_time` datetime DEFAULT NULL,
  `update_time` datetime DEFAULT NULL,
  `delete_time` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_name` (`name`),
  KEY `idx_sort` (`sort`),
  KEY `idx_status` (`status`)
) ENGINE=InnoDB AUTO_INCREMENT=78 DEFAULT CHARSET=utf8mb4 COMMENT='标签表';

INSERT INTO `zsk_tag` (`id`, `name`, `slug`, `count`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('3', '产业落地', 'tag-b639cee8e9', '4', '0', '1', '2026-10-30 17:51:19', '2026-10-30 17:51:19', NULL);
INSERT INTO `zsk_tag` (`id`, `name`, `slug`, `count`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('8', '平台经济', 'tag-1b238159c7', '1', '0', '1', '2026-10-30 17:51:19', '2026-10-30 17:51:19', NULL);
INSERT INTO `zsk_tag` (`id`, `name`, `slug`, `count`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('13', '基础设施', 'tag-1801d7de40', '1', '0', '1', '2026-10-30 17:51:19', '2026-10-30 17:51:19', NULL);
INSERT INTO `zsk_tag` (`id`, `name`, `slug`, `count`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('26', '数据要素', 'tag-6322a417ba', '1', '0', '1', '2026-10-30 17:51:19', '2026-10-30 17:51:19', NULL);
INSERT INTO `zsk_tag` (`id`, `name`, `slug`, `count`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('31', '智能制造', 'tag-0f4aae793e', '2', '0', '1', '2026-10-30 17:51:19', '2026-10-30 17:51:19', NULL);
INSERT INTO `zsk_tag` (`id`, `name`, `slug`, `count`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('32', '人工智能', 'tag-f068f0dad7', '4', '0', '1', '2026-10-30 17:53:07', '2026-10-30 17:53:07', NULL);
INSERT INTO `zsk_tag` (`id`, `name`, `slug`, `count`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('33', '数字化转型', 'tag-7a1e199553', '5', '0', '1', '2026-10-30 17:53:07', '2026-10-30 17:53:07', NULL);
INSERT INTO `zsk_tag` (`id`, `name`, `slug`, `count`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('34', '成本控制', 'tag-5822f2477f', '1', '0', '1', '2026-10-30 17:53:07', '2026-10-30 17:53:07', NULL);
INSERT INTO `zsk_tag` (`id`, `name`, `slug`, `count`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('35', '创新药', 'tag-2934ea0c9c', '2', '0', '1', '2026-10-30 17:53:07', '2026-10-30 17:53:07', NULL);
INSERT INTO `zsk_tag` (`id`, `name`, `slug`, `count`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('36', '医疗健康', 'tag-d1c2b24c5b', '3', '0', '1', '2026-10-30 17:53:07', '2026-10-30 17:53:07', NULL);
INSERT INTO `zsk_tag` (`id`, `name`, `slug`, `count`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('37', '政策观察', 'tag-0ad1e3888c', '5', '0', '1', '2026-10-30 17:53:07', '2026-10-30 17:53:07', NULL);
INSERT INTO `zsk_tag` (`id`, `name`, `slug`, `count`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('38', '数据安全', 'tag-1d3ba50cd5', '2', '0', '1', '2026-10-30 17:53:07', '2026-10-30 17:53:07', NULL);
INSERT INTO `zsk_tag` (`id`, `name`, `slug`, `count`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('39', '基层治理', 'tag-ced50db3c2', '3', '0', '1', '2026-10-30 17:53:07', '2026-10-30 17:53:07', NULL);
INSERT INTO `zsk_tag` (`id`, `name`, `slug`, `count`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('40', '养老', 'tag-7dac5cc3e0', '1', '0', '1', '2026-10-30 17:53:07', '2026-10-30 17:53:07', NULL);
INSERT INTO `zsk_tag` (`id`, `name`, `slug`, `count`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('41', '智慧城市', 'tag-29e17ba066', '1', '0', '1', '2026-10-30 17:53:07', '2026-10-31 09:14:41', NULL);
INSERT INTO `zsk_tag` (`id`, `name`, `slug`, `count`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('42', '机器人', 'tag-1f09759187', '1', '0', '1', '2026-10-30 17:53:08', '2026-10-31 09:12:55', NULL);
INSERT INTO `zsk_tag` (`id`, `name`, `slug`, `count`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('43', '大模型', 'tag-2dc9b4e036', '2', '0', '1', '2026-11-01 11:49:53', '2026-11-01 11:49:53', NULL);
INSERT INTO `zsk_tag` (`id`, `name`, `slug`, `count`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('44', '端侧AI', 'ai', '1', '0', '1', '2026-11-01 11:49:53', '2026-11-01 11:49:53', NULL);
INSERT INTO `zsk_tag` (`id`, `name`, `slug`, `count`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('45', '芯片', 'tag-1088e7674d', '1', '0', '1', '2026-11-01 11:49:53', '2026-11-01 11:49:53', NULL);
INSERT INTO `zsk_tag` (`id`, `name`, `slug`, `count`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('46', '先进封装', 'tag-bc01e0a08b', '1', '0', '1', '2026-11-01 11:49:53', '2026-11-01 11:49:53', NULL);
INSERT INTO `zsk_tag` (`id`, `name`, `slug`, `count`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('47', '新能源', 'tag-8a68be7b3f', '2', '0', '1', '2026-11-01 11:49:53', '2026-11-01 11:49:53', NULL);
INSERT INTO `zsk_tag` (`id`, `name`, `slug`, `count`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('48', '固态电池', 'tag-57091ae3d2', '1', '0', '1', '2026-11-01 11:49:53', '2026-11-01 11:49:53', NULL);
INSERT INTO `zsk_tag` (`id`, `name`, `slug`, `count`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('49', '生物医药', 'tag-30cc8c10b8', '1', '0', '1', '2026-11-01 11:49:53', '2026-11-01 11:49:53', NULL);
INSERT INTO `zsk_tag` (`id`, `name`, `slug`, `count`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('50', '通信', 'tag-170e705cb1', '1', '0', '1', '2026-11-01 11:49:54', '2026-11-01 11:49:54', NULL);
INSERT INTO `zsk_tag` (`id`, `name`, `slug`, `count`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('51', '6G', '6g', '1', '0', '1', '2026-11-01 11:49:54', '2026-11-01 11:49:54', NULL);
INSERT INTO `zsk_tag` (`id`, `name`, `slug`, `count`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('52', '自动驾驶', 'tag-f64736b991', '1', '0', '1', '2026-11-01 11:49:54', '2026-11-01 11:49:54', NULL);
INSERT INTO `zsk_tag` (`id`, `name`, `slug`, `count`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('53', '数据集', 'tag-e20804e309', '1', '0', '1', '2026-11-01 11:49:54', '2026-11-01 11:49:54', NULL);
INSERT INTO `zsk_tag` (`id`, `name`, `slug`, `count`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('54', '储能', 'tag-aedb315f56', '1', '0', '1', '2026-11-01 11:49:54', '2026-11-01 11:49:54', NULL);
INSERT INTO `zsk_tag` (`id`, `name`, `slug`, `count`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('55', '商业航天', 'tag-3be4e01f61', '2', '0', '1', '2026-11-01 11:49:54', '2026-11-01 11:49:54', NULL);
INSERT INTO `zsk_tag` (`id`, `name`, `slug`, `count`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('56', '运载火箭', 'tag-1f71916625', '1', '0', '1', '2026-11-01 11:49:54', '2026-11-01 11:49:54', NULL);
INSERT INTO `zsk_tag` (`id`, `name`, `slug`, `count`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('57', '数字孪生', 'tag-01a78881a0', '1', '0', '1', '2026-11-01 11:49:54', '2026-11-01 11:49:54', NULL);
INSERT INTO `zsk_tag` (`id`, `name`, `slug`, `count`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('58', '开源', 'tag-6f1765db70', '1', '0', '1', '2026-11-01 11:49:54', '2026-11-01 11:49:54', NULL);
INSERT INTO `zsk_tag` (`id`, `name`, `slug`, `count`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('59', '低空经济', 'tag-6c5f0e25b7', '1', '0', '1', '2026-11-02 09:44:14', '2026-11-02 09:44:14', NULL);
INSERT INTO `zsk_tag` (`id`, `name`, `slug`, `count`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('60', 'eVTOL', 'evtol', '1', '0', '1', '2026-11-02 09:44:14', '2026-11-02 09:44:14', NULL);
INSERT INTO `zsk_tag` (`id`, `name`, `slug`, `count`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('61', '合成生物', 'tag-5b75ec551d', '1', '0', '1', '2026-11-02 09:44:14', '2026-11-02 09:44:14', NULL);
INSERT INTO `zsk_tag` (`id`, `name`, `slug`, `count`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('62', '生物制造', 'tag-bee4b5b1e1', '1', '0', '1', '2026-11-02 09:44:14', '2026-11-02 09:44:14', NULL);
INSERT INTO `zsk_tag` (`id`, `name`, `slug`, `count`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('63', '算力网络', 'tag-1ce7196d8a', '1', '0', '1', '2026-11-02 09:44:14', '2026-11-02 09:44:14', NULL);
INSERT INTO `zsk_tag` (`id`, `name`, `slug`, `count`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('64', '东数西算', 'tag-fc66eefd79', '1', '0', '1', '2026-11-02 09:44:14', '2026-11-02 09:44:14', NULL);
INSERT INTO `zsk_tag` (`id`, `name`, `slug`, `count`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('65', '智能座舱', 'tag-87bd1ab0a6', '1', '0', '1', '2026-11-02 09:44:14', '2026-11-02 09:44:14', NULL);
INSERT INTO `zsk_tag` (`id`, `name`, `slug`, `count`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('66', '汽车', 'tag-b64c412083', '1', '0', '1', '2026-11-02 09:44:14', '2026-11-02 09:44:14', NULL);
INSERT INTO `zsk_tag` (`id`, `name`, `slug`, `count`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('67', '氢能', 'tag-ec71b9d770', '1', '0', '1', '2026-11-02 09:44:14', '2026-11-02 09:44:14', NULL);
INSERT INTO `zsk_tag` (`id`, `name`, `slug`, `count`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('68', '商用车', 'tag-8c6fbcd05f', '1', '0', '1', '2026-11-02 09:44:14', '2026-11-02 09:44:14', NULL);
INSERT INTO `zsk_tag` (`id`, `name`, `slug`, `count`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('69', '半导体设备', 'tag-7cf6b644fb', '1', '0', '1', '2026-11-02 09:44:14', '2026-11-02 09:44:14', NULL);
INSERT INTO `zsk_tag` (`id`, `name`, `slug`, `count`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('70', '国产替代', 'tag-2d7c1df93f', '1', '0', '1', '2026-11-02 09:44:14', '2026-11-02 09:44:14', NULL);
INSERT INTO `zsk_tag` (`id`, `name`, `slug`, `count`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('71', '跨境电商', 'tag-4529dfda2f', '1', '0', '1', '2026-11-02 09:44:14', '2026-11-02 09:44:14', NULL);
INSERT INTO `zsk_tag` (`id`, `name`, `slug`, `count`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('72', '供应链', 'tag-517854753c', '1', '0', '1', '2026-11-02 09:44:14', '2026-11-02 09:44:14', NULL);
INSERT INTO `zsk_tag` (`id`, `name`, `slug`, `count`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('73', '在轨服务', 'tag-b3e7819497', '1', '0', '1', '2026-11-02 09:44:15', '2026-11-02 09:44:15', NULL);
INSERT INTO `zsk_tag` (`id`, `name`, `slug`, `count`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('74', '农业科技', 'tag-354f2e68fb', '1', '0', '1', '2026-11-02 09:44:15', '2026-11-02 09:44:15', NULL);
INSERT INTO `zsk_tag` (`id`, `name`, `slug`, `count`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('75', '无人机', 'tag-fce4b7d070', '1', '0', '1', '2026-11-02 09:44:15', '2026-11-02 09:44:15', NULL);
INSERT INTO `zsk_tag` (`id`, `name`, `slug`, `count`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('76', '医疗AI', 'ai', '1', '0', '1', '2026-11-02 09:44:15', '2026-11-02 09:44:15', NULL);
INSERT INTO `zsk_tag` (`id`, `name`, `slug`, `count`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES ('77', '医疗器械', 'tag-c0c139446e', '1', '0', '1', '2026-11-02 09:44:15', '2026-11-02 09:44:15', NULL);

DROP TABLE IF EXISTS `zsk_user`;
CREATE TABLE `zsk_user` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT COMMENT '主键',
  `username` varchar(50) NOT NULL DEFAULT '' COMMENT '登录账号',
  `mobile` varchar(20) DEFAULT NULL COMMENT '手机号（通道后置，字段先建）',
  `email` varchar(100) NOT NULL DEFAULT '' COMMENT '邮箱',
  `password` varchar(255) NOT NULL DEFAULT '' COMMENT '密码(bcrypt)',
  `nickname` varchar(50) NOT NULL DEFAULT '' COMMENT '昵称',
  `avatar` varchar(255) NOT NULL DEFAULT '' COMMENT '头像URL',
  `gender` tinyint(1) NOT NULL DEFAULT '0' COMMENT '性别 0未知 1男 2女',
  `birthday` date DEFAULT NULL COMMENT '生日',
  `bio` varchar(255) NOT NULL DEFAULT '' COMMENT '个人简介',
  `status` tinyint(1) NOT NULL DEFAULT '1' COMMENT '状态 1正常 0禁用',
  `exp` int(10) unsigned NOT NULL DEFAULT '0' COMMENT '经验值',
  `level` smallint(5) unsigned NOT NULL DEFAULT '1' COMMENT '当前等级',
  `points` int(11) NOT NULL DEFAULT '0' COMMENT '积分余额',
  `last_login_ip` varchar(45) NOT NULL DEFAULT '' COMMENT '最后登录IP',
  `last_login_time` datetime DEFAULT NULL COMMENT '最后登录时间',
  `create_time` datetime DEFAULT NULL,
  `update_time` datetime DEFAULT NULL,
  `delete_time` datetime DEFAULT NULL COMMENT '软删除时间（注销冷却期）',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_username` (`username`),
  UNIQUE KEY `uk_mobile` (`mobile`),
  KEY `idx_status` (`status`),
  KEY `idx_level` (`level`),
  KEY `idx_points` (`points`),
  KEY `idx_create` (`create_time`),
  KEY `idx_delete` (`delete_time`)
) ENGINE=InnoDB AUTO_INCREMENT=86 DEFAULT CHARSET=utf8mb4 COMMENT='C端用户主表';

INSERT INTO `zsk_user` (`id`, `username`, `mobile`, `email`, `password`, `nickname`, `avatar`, `gender`, `birthday`, `bio`, `status`, `exp`, `level`, `points`, `last_login_ip`, `last_login_time`, `create_time`, `update_time`, `delete_time`) VALUES ('56', 'uuubn', NULL, '', '$2y$10$KexDrgIQVGRzg/pRGStXsu5IIjQvzguOMWVHREkEnGweDg2Ps2dMi', 'uuubn', '', '0', NULL, '', '1', '80', '1', '90', '', NULL, '2026-10-31 11:59:47', '2026-10-31 17:34:32', NULL);
INSERT INTO `zsk_user` (`id`, `username`, `mobile`, `email`, `password`, `nickname`, `avatar`, `gender`, `birthday`, `bio`, `status`, `exp`, `level`, `points`, `last_login_ip`, `last_login_time`, `create_time`, `update_time`, `delete_time`) VALUES ('57', 'admin', NULL, '', '$2y$10$bSW271zzwx7rBrRFCMyXuu7rUu/wZ9VUxrbqaXwavrNOnxN1TnGfu', 'admin', '', '0', NULL, '', '1', '20', '1', '14', '127.0.0.1', '2026-11-01 11:06:23', '2026-10-31 13:54:26', '2026-11-01 11:06:24', NULL);
INSERT INTO `zsk_user` (`id`, `username`, `mobile`, `email`, `password`, `nickname`, `avatar`, `gender`, `birthday`, `bio`, `status`, `exp`, `level`, `points`, `last_login_ip`, `last_login_time`, `create_time`, `update_time`, `delete_time`) VALUES ('58', 'demo01', NULL, '', '$2y$10$rTDfGRCf7mzqGO3hpVQtB.B/GIQtH9mQPLT3F70VuN.fQfho/.shi', 'demo01', '', '0', NULL, '', '1', '0', '1', '0', '127.0.0.1', '2026-11-01 11:50:27', '2026-11-01 11:49:55', '2026-11-01 11:50:28', NULL);
INSERT INTO `zsk_user` (`id`, `username`, `mobile`, `email`, `password`, `nickname`, `avatar`, `gender`, `birthday`, `bio`, `status`, `exp`, `level`, `points`, `last_login_ip`, `last_login_time`, `create_time`, `update_time`, `delete_time`) VALUES ('59', 'demo02', NULL, '', '$2y$10$xZmnRV6IP6ux4qIbgfmgVO5MzaWT4Fr/eDBjp/OzOd0gEDRcksoQi', 'demo02', '', '0', NULL, '', '1', '0', '1', '0', '127.0.0.1', '2026-11-01 11:49:54', '2026-11-01 11:49:55', '2026-11-01 11:49:55', NULL);
INSERT INTO `zsk_user` (`id`, `username`, `mobile`, `email`, `password`, `nickname`, `avatar`, `gender`, `birthday`, `bio`, `status`, `exp`, `level`, `points`, `last_login_ip`, `last_login_time`, `create_time`, `update_time`, `delete_time`) VALUES ('60', 'demo03', NULL, '', '$2y$10$LGxL/YHPImdy9QAIee1YM.EbJT0AlhGVQOnGRun.CSEMb21dbVxVK', 'demo03', '', '0', NULL, '', '1', '0', '1', '0', '127.0.0.1', '2026-11-01 11:49:55', '2026-11-01 11:49:55', '2026-11-01 11:49:55', NULL);
INSERT INTO `zsk_user` (`id`, `username`, `mobile`, `email`, `password`, `nickname`, `avatar`, `gender`, `birthday`, `bio`, `status`, `exp`, `level`, `points`, `last_login_ip`, `last_login_time`, `create_time`, `update_time`, `delete_time`) VALUES ('61', 'demo04', NULL, '', '$2y$10$cMYQIbRMF1juwPCyVUDoVuS9ej0RtaXPeO3mTi9sXtsVkrjSSM3PK', 'demo04', '', '0', NULL, '', '1', '0', '1', '0', '127.0.0.1', '2026-11-01 11:49:55', '2026-11-01 11:49:55', '2026-11-01 11:49:55', NULL);
INSERT INTO `zsk_user` (`id`, `username`, `mobile`, `email`, `password`, `nickname`, `avatar`, `gender`, `birthday`, `bio`, `status`, `exp`, `level`, `points`, `last_login_ip`, `last_login_time`, `create_time`, `update_time`, `delete_time`) VALUES ('62', 'demo05', NULL, '', '$2y$10$QuA62xI1DPRdCpNXAeZV1uSXDgqGu33vpcYlUc1vVcMw07D4mwSPe', 'demo05', '', '0', NULL, '', '1', '0', '1', '0', '127.0.0.1', '2026-11-01 11:49:55', '2026-11-01 11:49:55', '2026-11-01 11:49:55', NULL);
INSERT INTO `zsk_user` (`id`, `username`, `mobile`, `email`, `password`, `nickname`, `avatar`, `gender`, `birthday`, `bio`, `status`, `exp`, `level`, `points`, `last_login_ip`, `last_login_time`, `create_time`, `update_time`, `delete_time`) VALUES ('63', 'demo06', NULL, '', '$2y$10$siISN071SmylwAbqtiMx1.r0Du7a87K7MspQ43oP63uYDLhRiJLAe', 'demo06', '', '0', NULL, '', '1', '0', '1', '0', '127.0.0.1', '2026-11-01 11:49:55', '2026-11-01 11:49:56', '2026-11-01 11:49:56', NULL);
INSERT INTO `zsk_user` (`id`, `username`, `mobile`, `email`, `password`, `nickname`, `avatar`, `gender`, `birthday`, `bio`, `status`, `exp`, `level`, `points`, `last_login_ip`, `last_login_time`, `create_time`, `update_time`, `delete_time`) VALUES ('64', 'demo07', NULL, '', '$2y$10$eg1tuHopQzfalJIM6wwobOzq59sGshyDL1GG05idDC9rWqgH/0cG2', 'demo07', '', '0', NULL, '', '1', '0', '1', '0', '127.0.0.1', '2026-11-01 11:49:55', '2026-11-01 11:49:56', '2026-11-01 11:49:56', NULL);
INSERT INTO `zsk_user` (`id`, `username`, `mobile`, `email`, `password`, `nickname`, `avatar`, `gender`, `birthday`, `bio`, `status`, `exp`, `level`, `points`, `last_login_ip`, `last_login_time`, `create_time`, `update_time`, `delete_time`) VALUES ('65', 'demo08', NULL, '', '$2y$10$X5OosKib7jW94Ke3aQvdD.g7pBiNUqrjnwPmiORtZ9axGGA8wbB8e', 'demo08', '', '0', NULL, '', '1', '0', '1', '0', '127.0.0.1', '2026-11-01 11:49:55', '2026-11-01 11:49:56', '2026-11-01 11:49:56', NULL);
INSERT INTO `zsk_user` (`id`, `username`, `mobile`, `email`, `password`, `nickname`, `avatar`, `gender`, `birthday`, `bio`, `status`, `exp`, `level`, `points`, `last_login_ip`, `last_login_time`, `create_time`, `update_time`, `delete_time`) VALUES ('66', 'demo09', NULL, '', '$2y$10$gD7BjVWRMuSrgp61VAmSzuttsq5rPijQhbEADzv7QcGFLpJcWGL/K', 'demo09', '', '0', NULL, '', '1', '0', '1', '0', '127.0.0.1', '2026-11-01 11:49:55', '2026-11-01 11:49:56', '2026-11-01 11:49:56', NULL);
INSERT INTO `zsk_user` (`id`, `username`, `mobile`, `email`, `password`, `nickname`, `avatar`, `gender`, `birthday`, `bio`, `status`, `exp`, `level`, `points`, `last_login_ip`, `last_login_time`, `create_time`, `update_time`, `delete_time`) VALUES ('67', 'demo10', NULL, '', '$2y$10$pLyhQq5j8UO78nzlCUxsFeqOsFkcaNqozxFuBts8zqAMNPF8YCQZe', 'demo10', '', '0', NULL, '', '1', '0', '1', '0', '127.0.0.1', '2026-11-01 11:50:27', '2026-11-01 11:49:56', '2026-11-01 11:50:28', NULL);
INSERT INTO `zsk_user` (`id`, `username`, `mobile`, `email`, `password`, `nickname`, `avatar`, `gender`, `birthday`, `bio`, `status`, `exp`, `level`, `points`, `last_login_ip`, `last_login_time`, `create_time`, `update_time`, `delete_time`) VALUES ('68', 'demo11', NULL, '', '$2y$10$RJsH5qFvqRYKpPOMPEaOk.lMkL4AdXGhYzPVf/0l/t.v9ejvuLIci', 'demo11', '', '0', NULL, '', '1', '0', '1', '0', '127.0.0.1', '2026-11-02 09:44:15', '2026-11-02 09:44:15', '2026-11-02 09:44:15', NULL);
INSERT INTO `zsk_user` (`id`, `username`, `mobile`, `email`, `password`, `nickname`, `avatar`, `gender`, `birthday`, `bio`, `status`, `exp`, `level`, `points`, `last_login_ip`, `last_login_time`, `create_time`, `update_time`, `delete_time`) VALUES ('69', 'demo12', NULL, '', '$2y$10$6zKRGmxesudHhqFCemy0yOUr9WV2mzxeIUkSn3u.FwdtrbH2kGOOy', 'demo12', '', '0', NULL, '', '1', '0', '1', '0', '127.0.0.1', '2026-11-02 09:44:15', '2026-11-02 09:44:15', '2026-11-02 09:44:15', NULL);
INSERT INTO `zsk_user` (`id`, `username`, `mobile`, `email`, `password`, `nickname`, `avatar`, `gender`, `birthday`, `bio`, `status`, `exp`, `level`, `points`, `last_login_ip`, `last_login_time`, `create_time`, `update_time`, `delete_time`) VALUES ('70', 'demo13', NULL, '', '$2y$10$dDK49HvTAFJSrMKV6qBVBukzvyicWYOyedSFwd/cknFbnMFV6tPjm', 'demo13', '', '0', NULL, '', '1', '0', '1', '0', '127.0.0.1', '2026-11-02 09:44:15', '2026-11-02 09:44:16', '2026-11-02 09:44:16', NULL);
INSERT INTO `zsk_user` (`id`, `username`, `mobile`, `email`, `password`, `nickname`, `avatar`, `gender`, `birthday`, `bio`, `status`, `exp`, `level`, `points`, `last_login_ip`, `last_login_time`, `create_time`, `update_time`, `delete_time`) VALUES ('71', 'demo14', NULL, '', '$2y$10$9Dhk3I3hoXoakqY09rSD.u1VhYsj9CZtkouEFbINvrjYX/PBd5Dra', 'demo14', '', '0', NULL, '', '1', '0', '1', '0', '127.0.0.1', '2026-11-02 09:44:15', '2026-11-02 09:44:16', '2026-11-02 09:44:16', NULL);
INSERT INTO `zsk_user` (`id`, `username`, `mobile`, `email`, `password`, `nickname`, `avatar`, `gender`, `birthday`, `bio`, `status`, `exp`, `level`, `points`, `last_login_ip`, `last_login_time`, `create_time`, `update_time`, `delete_time`) VALUES ('72', 'demo15', NULL, '', '$2y$10$UAAyqkyVfg2je0q0xnNf/O8oPSvsz6Cu7qVVOBfPfovt/yw0d8Pa6', 'demo15', '', '0', NULL, '', '1', '0', '1', '0', '127.0.0.1', '2026-11-02 09:44:15', '2026-11-02 09:44:16', '2026-11-02 09:44:16', NULL);
INSERT INTO `zsk_user` (`id`, `username`, `mobile`, `email`, `password`, `nickname`, `avatar`, `gender`, `birthday`, `bio`, `status`, `exp`, `level`, `points`, `last_login_ip`, `last_login_time`, `create_time`, `update_time`, `delete_time`) VALUES ('73', 'demo16', NULL, '', '$2y$10$CtCVV4FWln1hFfdhabbtyubt7DirbsV8I85uvsJOfjAzElHOq2O/W', 'demo16', '', '0', NULL, '', '1', '0', '1', '0', '127.0.0.1', '2026-11-02 09:44:15', '2026-11-02 09:44:16', '2026-11-02 09:44:16', NULL);
INSERT INTO `zsk_user` (`id`, `username`, `mobile`, `email`, `password`, `nickname`, `avatar`, `gender`, `birthday`, `bio`, `status`, `exp`, `level`, `points`, `last_login_ip`, `last_login_time`, `create_time`, `update_time`, `delete_time`) VALUES ('74', 'demo17', NULL, '', '$2y$10$UOwH1puBDvwV.IuRu/CHUO3siZv8cZGG1oVb/PmYaQOTuPMsNKFEC', 'demo17', '', '0', NULL, '', '1', '0', '1', '0', '127.0.0.1', '2026-11-02 09:44:16', '2026-11-02 09:44:16', '2026-11-02 09:44:16', NULL);
INSERT INTO `zsk_user` (`id`, `username`, `mobile`, `email`, `password`, `nickname`, `avatar`, `gender`, `birthday`, `bio`, `status`, `exp`, `level`, `points`, `last_login_ip`, `last_login_time`, `create_time`, `update_time`, `delete_time`) VALUES ('75', 'demo18', NULL, '', '$2y$10$IeWcbwlV28LwrDNjP0HZR.a4X.OFaomXk7izmMi9wL5dh4ECrBs46', 'demo18', '', '0', NULL, '', '1', '0', '1', '0', '127.0.0.1', '2026-11-02 09:44:16', '2026-11-02 09:44:16', '2026-11-02 09:44:16', NULL);
INSERT INTO `zsk_user` (`id`, `username`, `mobile`, `email`, `password`, `nickname`, `avatar`, `gender`, `birthday`, `bio`, `status`, `exp`, `level`, `points`, `last_login_ip`, `last_login_time`, `create_time`, `update_time`, `delete_time`) VALUES ('76', 'demo19', NULL, '', '$2y$10$HbIuH.iteMnftVBnrSMlAegr3ixjWei3AUk99VRZ61smZ9C2kDloe', 'demo19', '', '0', NULL, '', '1', '0', '1', '0', '127.0.0.1', '2026-11-02 09:44:16', '2026-11-02 09:44:16', '2026-11-02 09:44:16', NULL);
INSERT INTO `zsk_user` (`id`, `username`, `mobile`, `email`, `password`, `nickname`, `avatar`, `gender`, `birthday`, `bio`, `status`, `exp`, `level`, `points`, `last_login_ip`, `last_login_time`, `create_time`, `update_time`, `delete_time`) VALUES ('77', 'demo20', NULL, '', '$2y$10$Tq2DHGh7gXQGNYwbMi/HQO1ZFgk0FML7p9nwlRTsEL7QZgeaMqV2O', 'demo20', '', '0', NULL, '', '1', '0', '1', '0', '127.0.0.1', '2026-11-02 09:44:16', '2026-11-02 09:44:17', '2026-11-02 09:44:17', NULL);

DROP TABLE IF EXISTS `zsk_user_exp_log`;
CREATE TABLE `zsk_user_exp_log` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT COMMENT '主键',
  `user_id` int(10) unsigned NOT NULL DEFAULT '0' COMMENT '用户ID',
  `exp` int(11) NOT NULL DEFAULT '0' COMMENT '变动经验',
  `balance` int(10) unsigned NOT NULL DEFAULT '0' COMMENT '变动后的经验余额快照',
  `scene` varchar(30) NOT NULL DEFAULT '' COMMENT '场景',
  `create_time` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_user` (`user_id`),
  KEY `idx_create` (`create_time`)
) ENGINE=InnoDB AUTO_INCREMENT=22 DEFAULT CHARSET=utf8mb4 COMMENT='用户经验流水表';

INSERT INTO `zsk_user_exp_log` (`id`, `user_id`, `exp`, `balance`, `scene`, `create_time`) VALUES ('17', '56', '80', '80', 'admin_adjust', '2026-10-31 12:20:38');
INSERT INTO `zsk_user_exp_log` (`id`, `user_id`, `exp`, `balance`, `scene`, `create_time`) VALUES ('18', '57', '5', '5', 'signin', '2026-10-31 13:54:34');
INSERT INTO `zsk_user_exp_log` (`id`, `user_id`, `exp`, `balance`, `scene`, `create_time`) VALUES ('19', '57', '5', '10', 'comment', '2026-10-31 13:55:41');
INSERT INTO `zsk_user_exp_log` (`id`, `user_id`, `exp`, `balance`, `scene`, `create_time`) VALUES ('20', '57', '5', '15', 'comment', '2026-10-31 13:55:50');
INSERT INTO `zsk_user_exp_log` (`id`, `user_id`, `exp`, `balance`, `scene`, `create_time`) VALUES ('21', '57', '5', '20', 'signin', '2026-11-01 11:06:36');

DROP TABLE IF EXISTS `zsk_user_favorite`;
CREATE TABLE `zsk_user_favorite` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT COMMENT '主键',
  `user_id` int(10) unsigned NOT NULL DEFAULT '0' COMMENT '用户ID',
  `content_id` int(10) unsigned NOT NULL DEFAULT '0' COMMENT '内容ID',
  `folder` varchar(30) NOT NULL DEFAULT 'default' COMMENT '收藏夹分组',
  `create_time` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_user_content` (`user_id`,`content_id`),
  KEY `idx_content` (`content_id`),
  KEY `idx_folder` (`folder`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='用户收藏表';

DROP TABLE IF EXISTS `zsk_user_level`;
CREATE TABLE `zsk_user_level` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT COMMENT '主键',
  `level` smallint(5) unsigned NOT NULL DEFAULT '1' COMMENT '等级',
  `name` varchar(30) NOT NULL DEFAULT '' COMMENT '等级名称，如 见习读者',
  `icon` varchar(255) NOT NULL DEFAULT '' COMMENT '等级图标URL',
  `min_exp` int(10) unsigned NOT NULL DEFAULT '0' COMMENT '升级所需经验下限',
  `rights_desc` varchar(500) NOT NULL DEFAULT '' COMMENT '权益说明',
  `status` tinyint(1) NOT NULL DEFAULT '1' COMMENT '状态 1启用 0禁用',
  `create_time` datetime DEFAULT NULL,
  `update_time` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_level` (`level`),
  KEY `idx_status` (`status`)
) ENGINE=InnoDB AUTO_INCREMENT=7 DEFAULT CHARSET=utf8mb4 COMMENT='用户等级规则表';

INSERT INTO `zsk_user_level` (`id`, `level`, `name`, `icon`, `min_exp`, `rights_desc`, `status`, `create_time`, `update_time`) VALUES ('1', '1', '见习读者', '', '0', '新用户初始标识', '1', '2026-10-31 10:04:42', '2026-10-31 12:29:07');
INSERT INTO `zsk_user_level` (`id`, `level`, `name`, `icon`, `min_exp`, `rights_desc`, `status`, `create_time`, `update_time`) VALUES ('2', '2', '初级读者', '', '100', '入门成长标识', '1', '2026-10-31 10:04:42', '2026-10-31 12:29:07');
INSERT INTO `zsk_user_level` (`id`, `level`, `name`, `icon`, `min_exp`, `rights_desc`, `status`, `create_time`, `update_time`) VALUES ('3', '3', '中级读者', '', '500', '进阶成长标识', '1', '2026-10-31 10:04:42', '2026-10-31 12:29:07');
INSERT INTO `zsk_user_level` (`id`, `level`, `name`, `icon`, `min_exp`, `rights_desc`, `status`, `create_time`, `update_time`) VALUES ('4', '4', '高级读者', '', '2000', '活跃成长标识', '1', '2026-10-31 10:04:42', '2026-10-31 12:29:07');
INSERT INTO `zsk_user_level` (`id`, `level`, `name`, `icon`, `min_exp`, `rights_desc`, `status`, `create_time`, `update_time`) VALUES ('5', '5', '资深读者', '', '8000', '资深成长标识', '1', '2026-10-31 10:04:42', '2026-10-31 12:29:07');
INSERT INTO `zsk_user_level` (`id`, `level`, `name`, `icon`, `min_exp`, `rights_desc`, `status`, `create_time`, `update_time`) VALUES ('6', '6', '专家读者', '', '30000', '最高等级标识', '1', '2026-10-31 10:04:42', '2026-10-31 12:29:07');

DROP TABLE IF EXISTS `zsk_user_message`;
CREATE TABLE `zsk_user_message` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT COMMENT '主键',
  `user_id` int(10) unsigned NOT NULL DEFAULT '0' COMMENT '接收用户ID',
  `type` varchar(20) NOT NULL DEFAULT '' COMMENT '类型 comment_reply/comment_like/level_up/points/system',
  `title` varchar(100) NOT NULL DEFAULT '' COMMENT '标题',
  `body` varchar(500) NOT NULL DEFAULT '' COMMENT '正文',
  `target_id` int(10) unsigned NOT NULL DEFAULT '0' COMMENT '关联对象ID',
  `is_read` tinyint(1) NOT NULL DEFAULT '0' COMMENT '是否已读 0未读 1已读',
  `create_time` datetime DEFAULT NULL,
  `read_time` datetime DEFAULT NULL COMMENT '阅读时间',
  PRIMARY KEY (`id`),
  KEY `idx_user` (`user_id`),
  KEY `idx_user_read` (`user_id`,`is_read`),
  KEY `idx_create` (`create_time`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='用户站内消息表';

DROP TABLE IF EXISTS `zsk_user_oauth`;
CREATE TABLE `zsk_user_oauth` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT COMMENT '主键',
  `user_id` int(10) unsigned NOT NULL DEFAULT '0' COMMENT '用户ID',
  `provider` varchar(20) NOT NULL DEFAULT '' COMMENT '平台：wechat / qq / weibo',
  `openid` varchar(100) NOT NULL DEFAULT '' COMMENT '平台唯一标识',
  `unionid` varchar(100) NOT NULL DEFAULT '' COMMENT '跨应用统一标识',
  `nickname` varchar(50) NOT NULL DEFAULT '' COMMENT '平台昵称快照',
  `avatar` varchar(255) NOT NULL DEFAULT '' COMMENT '平台头像快照',
  `create_time` datetime DEFAULT NULL,
  `update_time` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_provider_openid` (`provider`,`openid`),
  KEY `idx_user` (`user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='用户第三方账号绑定表';

DROP TABLE IF EXISTS `zsk_user_points_log`;
CREATE TABLE `zsk_user_points_log` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT COMMENT '主键',
  `user_id` int(10) unsigned NOT NULL DEFAULT '0' COMMENT '用户ID',
  `type` tinyint(1) NOT NULL DEFAULT '1' COMMENT '类型 1获取 2消耗',
  `points` int(11) NOT NULL DEFAULT '0' COMMENT '变动积分（正数，方向由 type 决定）',
  `balance` int(11) NOT NULL DEFAULT '0' COMMENT '变动后的余额快照',
  `scene` varchar(30) NOT NULL DEFAULT '' COMMENT '场景 register/signin/comment/admin_adjust',
  `remark` varchar(255) NOT NULL DEFAULT '' COMMENT '备注',
  `expire_time` datetime DEFAULT NULL COMMENT '过期时间，NULL 表示不过期',
  `create_time` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_user` (`user_id`),
  KEY `idx_user_create` (`user_id`,`create_time`),
  KEY `idx_scene` (`scene`)
) ENGINE=InnoDB AUTO_INCREMENT=20 DEFAULT CHARSET=utf8mb4 COMMENT='用户积分流水表';

INSERT INTO `zsk_user_points_log` (`id`, `user_id`, `type`, `points`, `balance`, `scene`, `remark`, `expire_time`, `create_time`) VALUES ('15', '56', '1', '90', '90', 'admin_adjust', '测试', NULL, '2026-10-31 12:20:38');
INSERT INTO `zsk_user_points_log` (`id`, `user_id`, `type`, `points`, `balance`, `scene`, `remark`, `expire_time`, `create_time`) VALUES ('16', '57', '1', '5', '5', 'signin', '签到第 1 天', NULL, '2026-10-31 13:54:34');
INSERT INTO `zsk_user_points_log` (`id`, `user_id`, `type`, `points`, `balance`, `scene`, `remark`, `expire_time`, `create_time`) VALUES ('17', '57', '1', '2', '7', 'comment', '发表评论 #1', NULL, '2026-10-31 13:55:41');
INSERT INTO `zsk_user_points_log` (`id`, `user_id`, `type`, `points`, `balance`, `scene`, `remark`, `expire_time`, `create_time`) VALUES ('18', '57', '1', '2', '9', 'comment', '发表评论 #2', NULL, '2026-10-31 13:55:50');
INSERT INTO `zsk_user_points_log` (`id`, `user_id`, `type`, `points`, `balance`, `scene`, `remark`, `expire_time`, `create_time`) VALUES ('19', '57', '1', '5', '14', 'signin', '签到第 2 天', NULL, '2026-11-01 11:06:36');

DROP TABLE IF EXISTS `zsk_user_report`;
CREATE TABLE `zsk_user_report` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT COMMENT '主键',
  `user_id` int(10) unsigned NOT NULL DEFAULT '0' COMMENT '举报人用户ID',
  `target_type` varchar(20) NOT NULL DEFAULT '' COMMENT '对象类型 comment / content',
  `target_id` int(10) unsigned NOT NULL DEFAULT '0' COMMENT '对象ID',
  `reason` varchar(255) NOT NULL DEFAULT '' COMMENT '举报理由',
  `status` tinyint(1) NOT NULL DEFAULT '0' COMMENT '状态 0待处理 1已处理 2已驳回',
  `handle_result` varchar(255) NOT NULL DEFAULT '' COMMENT '处理结果',
  `admin_id` int(10) unsigned NOT NULL DEFAULT '0' COMMENT '处理人管理员ID',
  `handle_time` datetime DEFAULT NULL COMMENT '处理时间',
  `create_time` datetime DEFAULT NULL,
  `update_time` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_user_target` (`user_id`,`target_type`,`target_id`),
  KEY `idx_status` (`status`),
  KEY `idx_target` (`target_type`,`target_id`)
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COMMENT='用户举报表';

INSERT INTO `zsk_user_report` (`id`, `user_id`, `target_type`, `target_id`, `reason`, `status`, `handle_result`, `admin_id`, `handle_time`, `create_time`, `update_time`) VALUES ('1', '57', 'comment', '1', '22', '1', '', '1', '2026-10-31 13:56:31', '2026-10-31 13:55:54', '2026-10-31 13:56:31');

DROP TABLE IF EXISTS `zsk_user_signin`;
CREATE TABLE `zsk_user_signin` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT COMMENT '主键',
  `user_id` int(10) unsigned NOT NULL DEFAULT '0' COMMENT '用户ID',
  `date` date NOT NULL COMMENT '签到日期',
  `days` smallint(5) unsigned NOT NULL DEFAULT '1' COMMENT '截至当日的连续天数',
  `create_time` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_user_date` (`user_id`,`date`),
  KEY `idx_date` (`date`)
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COMMENT='用户签到记录表';

INSERT INTO `zsk_user_signin` (`id`, `user_id`, `date`, `days`, `create_time`) VALUES ('1', '57', '2026-10-31', '1', '2026-10-31 13:54:34');
INSERT INTO `zsk_user_signin` (`id`, `user_id`, `date`, `days`, `create_time`) VALUES ('2', '57', '2026-11-01', '2', '2026-11-01 11:06:36');

SET FOREIGN_KEY_CHECKS = 1;
