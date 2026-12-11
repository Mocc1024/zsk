-- =============================================================
-- 增量脚本：为已写入的 10 篇桌宠文章补 16:9 封面图
--
-- 适用：已经执行过 reset_pet_content.sql、但文章 cover 还是空的情况。
-- 幂等：重复执行结果相同；每条 UPDATE 都带 WHERE，不会被 phpMyAdmin 拦截。
--
-- 前置：需先把本地 public/storage/image/20261211/ 下的 10 张 .jpg
--       上传到线上同名目录（URL 即 /storage/image/20261211/xxx.jpg）。
--       图片均为精确 16:9（2016x1134），单张 87~220KB。
-- =============================================================
SET NAMES utf8mb4;

UPDATE `zsk_content` SET `cover` = '/storage/image/20261211/cover-xmas-pet.jpg'      WHERE `id` = 1;
UPDATE `zsk_content` SET `cover` = '/storage/image/20261211/cover-history.jpg'       WHERE `id` = 2;
UPDATE `zsk_content` SET `cover` = '/storage/image/20261211/cover-companion.jpg'     WHERE `id` = 3;
UPDATE `zsk_content` SET `cover` = '/storage/image/20261211/cover-performance.jpg'   WHERE `id` = 4;
UPDATE `zsk_content` SET `cover` = '/storage/image/20261211/cover-interaction.jpg'   WHERE `id` = 5;
UPDATE `zsk_content` SET `cover` = '/storage/image/20261211/cover-growth.jpg'        WHERE `id` = 6;
UPDATE `zsk_content` SET `cover` = '/storage/image/20261211/cover-privacy.jpg'       WHERE `id` = 7;
UPDATE `zsk_content` SET `cover` = '/storage/image/20261211/cover-migration.jpg'     WHERE `id` = 8;
UPDATE `zsk_content` SET `cover` = '/storage/image/20261211/cover-seasonal.jpg'      WHERE `id` = 9;
UPDATE `zsk_content` SET `cover` = '/storage/image/20261211/cover-nonintrusive.jpg'  WHERE `id` = 10;

-- 自查：10 条都应非空，且均指向 20261211 目录
SELECT `id`, `title`, `cover` FROM `zsk_content` WHERE `id` BETWEEN 1 AND 10 ORDER BY `id`;
SELECT COUNT(*) AS covers_filled FROM `zsk_content` WHERE `id` BETWEEN 1 AND 10 AND `cover` LIKE '/storage/image/20261211/%';
