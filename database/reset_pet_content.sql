-- =============================================================
-- 桌宠内容体系重建脚本
--
-- 作用：
--   1) 清空「内容管理」「内容回收站」「标签」「分类」及其关联表
--   2) 新建 1 个分类「桌面宠物」+ 一批桌宠相关标签
--   3) 写入 10 篇电子桌面宠物主题文章（第 1 篇专写圣诞树桌宠）
--   4) 把 xmas-tree 桌宠模板的 content_id 绑定到第 1 篇文章
--
-- 使用方式（任选其一）：
--   php scripts/run_sql.php database/reset_pet_content.sql
--   或 phpMyAdmin / mysql 客户端直接导入本文件
--
-- ⚠ 不可逆：TRUNCATE 不写逐行 binlog、不能回滚。执行前务必整库备份：
--   mysqldump -uroot -p --single-transaction zsk > zsk_before_reset_$(date +%F).sql
--
-- 表前缀按 zsk_ 编写；线上若不是 zsk_，请整体替换。
-- 表前缀/表名以线上实际为准；若某张可选表不存在，动态语句会自动跳过。
-- =============================================================

SET NAMES utf8mb4;

SET FOREIGN_KEY_CHECKS = 0;

-- -------------------------------------------------------------
-- 一、清空关联数据（先子表后主表，避免孤儿记录）
-- -------------------------------------------------------------

-- 内容-标签关联
TRUNCATE TABLE `zsk_content_tag`;

-- 内容日统计
TRUNCATE TABLE `zsk_content_stat`;

-- 评论与评论点赞
TRUNCATE TABLE `zsk_comment`;
TRUNCATE TABLE `zsk_comment_like`;

-- 用户收藏（引用 content_id）
TRUNCATE TABLE `zsk_user_favorite`;

-- 附件引用（表存在才清；附件文件本身保留）
SET @sql_ref := IF(
  (SELECT COUNT(*) FROM information_schema.TABLES
   WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'zsk_attachment_ref') > 0,
  'TRUNCATE TABLE `zsk_attachment_ref`',
  'SELECT ''zsk_attachment_ref 不存在，跳过'''
);
PREPARE stmt_ref FROM @sql_ref;
EXECUTE stmt_ref;
DEALLOCATE PREPARE stmt_ref;

-- 内容版本（该模块已下线，表存在才清）
SET @sql_ver := IF(
  (SELECT COUNT(*) FROM information_schema.TABLES
   WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'zsk_content_version') > 0,
  'TRUNCATE TABLE `zsk_content_version`',
  'SELECT ''zsk_content_version 不存在，跳过'''
);
PREPARE stmt_ver FROM @sql_ver;
EXECUTE stmt_ver;
DEALLOCATE PREPARE stmt_ver;

-- 桌宠模板先解绑：下面会清空内容，避免 content_id 指向不存在的文章
-- 置 0（该字段 NOT NULL，0 是项目约定的「未绑定」值）；带 WHERE 避免 phpMyAdmin 拦截
UPDATE `zsk_pet_template` SET `content_id` = 0 WHERE `content_id` <> 0;

-- -------------------------------------------------------------
-- 二、清空主表
--   zsk_content 同时覆盖「内容管理」（delete_time IS NULL）
--   与「内容回收站」（delete_time IS NOT NULL），TRUNCATE 一次清干净。
-- -------------------------------------------------------------
TRUNCATE TABLE `zsk_content`;
TRUNCATE TABLE `zsk_tag`;
TRUNCATE TABLE `zsk_category`;

SET FOREIGN_KEY_CHECKS = 1;

-- -------------------------------------------------------------
-- 三、重建分类：清空后文章必须有归属，故新建 1 个「桌面宠物」分类
-- -------------------------------------------------------------
INSERT INTO `zsk_category` (`id`, `name`, `slug`, `description`, `sort`, `status`, `create_time`, `update_time`, `delete_time`)
VALUES (1, '桌面宠物', 'desktop-pet', '电子桌宠、桌面陪伴与养成玩法', 100, 1, NOW(), NOW(), NULL);

-- -------------------------------------------------------------
-- 四、重建标签（10 个，与文章对应）
-- -------------------------------------------------------------
INSERT INTO `zsk_tag` (`id`, `name`, `slug`, `count`, `sort`, `status`, `create_time`, `update_time`, `delete_time`) VALUES
(1,  '桌面宠物',   'desktop-pet',       10, 100, 1, NOW(), NOW(), NULL),
(2,  '桌宠',       'pet',               10, 95,  1, NOW(), NOW(), NULL),
(3,  '圣诞树桌宠', 'xmas-tree-pet',      1, 90,  1, NOW(), NOW(), NULL),
(4,  '情感陪伴',   'companion',          2, 85,  1, NOW(), NOW(), NULL),
(5,  '交互设计',   'interaction-design', 2, 80,  1, NOW(), NOW(), NULL),
(6,  '性能优化',   'performance',        1, 75,  1, NOW(), NOW(), NULL),
(7,  '成长体系',   'growth-system',      2, 70,  1, NOW(), NOW(), NULL),
(8,  '账号同步',   'account-sync',       2, 65,  1, NOW(), NOW(), NULL),
(9,  '节日限定',   'seasonal',           2, 60,  1, NOW(), NOW(), NULL),
(10, '不打扰设计', 'non-intrusive',      2, 55,  1, NOW(), NOW(), NULL);

-- -------------------------------------------------------------
-- 五、写入 10 篇文章（id 1~10，status=1 已发布，publish_time 已到，前台可见）
--     cover 留空：前台桌宠集合卡片会自动显示默认爪印插画，避免死链。
-- -------------------------------------------------------------

-- 1. 圣诞树桌宠（重点篇，桌宠模板将绑定本篇）
INSERT INTO `zsk_content` (`id`, `category_id`, `title`, `author`, `cover`, `tags`, `summary`, `seo_title`, `seo_keywords`, `seo_description`, `content`, `status`, `is_top`, `attachment_count`, `views`, `favorite_count`, `comment_count`, `sort`, `publish_time`, `create_time`, `update_time`, `delete_time`) VALUES
(1, 1, '圣诞树桌宠：一棵会长大、会眨眼、还会提醒你喝水的小树', '桌宠实验室', '/storage/image/20261211/cover-xmas-pet.jpg', '桌面宠物,桌宠,圣诞树桌宠,情感陪伴,成长体系',
 '圣诞树桌宠 V1.0.0 介绍：三种形态随等级成长，九种表情看心情，摸摸喂糖浇水涨经验，还能定时提醒你喝水。本文讲清安装、激活、换机与云端存档。',
 '', '圣诞树桌宠,桌宠,桌面宠物,喝水提醒,激活码',
 '圣诞树桌宠 V1.0.0 完整介绍：三种形态、九种表情、互动成长、喝水提醒、PET 激活码与换机迁移，依据官方使用说明整理。',
 '<p>圣诞树桌宠是一棵住在 Windows 桌面上的透明悬浮圣诞树。它会呼吸、摇摆、眨眼，会随着你的照顾从幼年体长成成熟期、完全体；成长数据保存在云端账号里，换电脑重新激活就能继续。安装包约 75 MB，支持 Windows 10 / 11 64 位。</p><h2>三种形态，陪你一起长大</h2><p>树的外观会跟着等级自动变化：<strong>幼年体（默认 Lv.1–2）</strong>小巧轻盈，<strong>成熟期（Lv.3–9）</strong>挂满彩灯与礼物，<strong>完全体（Lv.10 起）</strong>最为华丽。每 100 经验升 1 级，等级默认没有上限，卖家也可以调整各形态的等级阈值。</p><h2>会表情的小树</h2><p>它有九种表情状态——笑脸、饥饿、生气、饿晕、口吐白沫、emo 等等，当前心情和饱食度决定它此刻的样子。心情和饱食度每 20 分钟各下降 1 点，笑脸时会偶尔眨眼。你在桌面角落忙自己的事，偶尔抬眼就能看到它在悄悄变化。</p><h2>摸摸、喂糖、浇水</h2><ul><li><strong>摸摸圣诞树</strong>：涨 1 点经验、1 点心情，3 秒冷却；</li><li><strong>喂一颗糖</strong>：涨 20 点饱食度、20 点经验，10 分钟冷却；</li><li><strong>浇浇水</strong>：涨 10 点饱食度、10 点经验，5 分钟冷却；</li><li><strong>说句话 / 唱首歌</strong>：纯表演，不涨经验——唱的是一段《铃儿响叮当》。</li></ul><p>冷却是为了防止刷经验，也让照顾宠物的节奏更自然。冷却没到时，菜单操作照样有动画和气泡，只是服务端不结算数值。快捷键也很好记：Ctrl+Alt+T 说话、Ctrl+Alt+D 浇水、Ctrl+Alt+P 切换鼠标穿透、Ctrl+Alt+H 暂时隐藏。</p><h2>喝水提醒：照顾的是你自己</h2><p>这是提醒你本人喝水的小功能，不影响宠物数值。在树身上右键，把鼠标移到「喝水提醒」，可选关闭、每 15 / 30 / 45 / 60 / 90 / 120 分钟。时间一到，圣诞树会把一只水杯递到你面前，配两声轻柔的「叮咚」和一句「该喝水啦」。提醒间隔保存在本机，换电脑后要重新设一次。</p><h2>桌面上的小心思</h2><p>左键按住树身可以拖动，拖到屏幕边缘会自动贴边停留；右键弹出菜单；滚轮或快捷面板可把大小调成 50%–130%。雪花和彩灯默认开着，不喜欢可以在菜单里关掉雪花。鼠标点不到桌面时，按 Ctrl+Alt+P 开启鼠标穿透；桌宠不见了，单击托盘图标或按 Ctrl+Alt+H 恢复，双击托盘则回到右下角。</p><h2>激活与换机</h2><p>激活码形如 <code>PET-XXXX-XXXX-XXXX</code>，由卖家发放，输入时不区分大小写，已去掉容易混淆的 I、O、0、1。启动后弹出激活窗口，粘贴激活码点「激活」即可，以后每次启动自动登录。可绑定的设备数量由卖家设置，名额满了就登录网站，在「我的桌宠」里解绑不用的电脑，再到新电脑激活。若卖家轮换过激活码，旧码立即失效，但已激活的电脑不受影响。</p><h2>数据存在哪里</h2><p>等级、经验、心情、饱食度和成长日志都保存在云端服务器，以服务器为准；设备绑定同样在云端，可在网站查看和解绑。本地用户数据目录只保存激活码、授权令牌、窗口位置和提醒设置——这份数据不要发给别人。断网时互动会暂存，联网后自动补传。</p><blockquote><p>卸载不会删除云端成长数据。重新安装、用同一个激活码激活，等级和经验都会回来。</p></blockquote><p>软件不保存任何网站管理员密钥，不加载远程广告页面，也没有自动更新程序；新版本需要卖家通知后手动下载安装。默认连接的网站是 www.mcyy24.com，以卖家告知的地址为准。</p>', 1, 1, 0, 0, 0, 0, 100, '2026-12-11 16:00:00', NOW(), NOW(), NULL);

-- 2. 电子桌宠简史
INSERT INTO `zsk_content` (`id`, `category_id`, `title`, `author`, `cover`, `tags`, `summary`, `seo_title`, `seo_keywords`, `seo_description`, `content`, `status`, `is_top`, `attachment_count`, `views`, `favorite_count`, `comment_count`, `sort`, `publish_time`, `create_time`, `update_time`, `delete_time`) VALUES
(2, 1, '电子桌宠简史：从屏幕保护程序到常驻桌面的小伙伴', '桌宠实验室', '/storage/image/20261211/cover-history.jpg', '桌面宠物,桌宠,情感陪伴',
 '桌面宠物走过三十年：从早期屏幕保护程序里的彩蛋，到今天常驻桌面、能成长能互动的电子伙伴。梳理它为什么会重新流行。',
 '', '桌宠发展史,桌面宠物,屏幕宠物,电子宠物',
 '回顾电子桌宠的演进：从屏幕保护程序到常驻桌面、可养成可互动的陪伴型应用。',
 '<p>电子桌宠并不是新事物。早在个人电脑刚普及的年代，屏幕保护程序里就藏着会动的小生物；后来它们走出屏保，开始能在桌面上跑来跑去。今天的桌宠则更安静：不抢焦点、不弹窗，只在你想要的时侯出现。</p><h2>第一阶段：屏保里的彩蛋</h2><p>最初的桌面宠物更像技术演示。它们依附于屏幕保护程序，只在你离开电脑时登场，谈不上陪伴，更接近「惊喜」。</p><h2>第二阶段：能互动的虚拟宠物</h2><p>随后出现的养成类产品把「照顾」做成了核心玩法：喂食、清洁、睡觉。乐趣是真实的，负担也是真实的——很多人不是不想养，而是忘了喂。</p><h2>第三阶段：常驻桌面的轻陪伴</h2><p>现在的桌宠做了一次减法：<strong>不要求你照顾，只提供回应</strong>。它常驻桌面，体积克制，偶尔眨眼、摇尾巴，你点它会高兴一下。成长进度挂到账号上，不必每天上线「续命」。</p><blockquote><p>桌宠的进化方向，是从「要你付出」转向「陪你待着」。</p></blockquote><h2>为什么现在又火了</h2><p>长时间面对屏幕的工作方式，让「桌面里有一点活的东西」变得有价值。它不解决具体问题，却能提供一种低门槛的情绪出口——这恰恰是效率工具不会去做的事。</p>',
 1, 0, 0, 0, 0, 0, 99, '2026-12-11 15:50:00', NOW(), NOW(), NULL);

-- 3. 低负担陪伴
INSERT INTO `zsk_content` (`id`, `category_id`, `title`, `author`, `cover`, `tags`, `summary`, `seo_title`, `seo_keywords`, `seo_description`, `content`, `status`, `is_top`, `attachment_count`, `views`, `favorite_count`, `comment_count`, `sort`, `publish_time`, `create_time`, `update_time`, `delete_time`) VALUES
(3, 1, '为什么我们需要一只桌宠：低负担陪伴的心理账', '桌宠实验室', '/storage/image/20261211/cover-companion.jpg', '桌面宠物,桌宠,情感陪伴,不打扰设计',
 '桌宠提供的不是效率，而是一种「随时可以回应你」的确定感。拆解低负担陪伴为什么让人上瘾。',
 '', '桌宠,情感陪伴,低负担陪伴,桌面宠物',
 '从心理角度拆解电子桌宠的吸引力：不打扰、有回应、可预期。',
 '<p>有人不理解桌宠：既不能帮我写文档，也不能替我回消息，养它图什么？答案常常不在效率账里，而在情绪账里。</p><h2>确定感是最稀缺的东西</h2><p>工作里的大量反馈是不确定的：消息什么时候回、方案过不过、评审怎么说。而桌宠的反馈极其确定——点它一下，它一定回应。<em>这种小小的确定性，在高压节奏里意外地有用</em>。</p><h2>「低负担」才是关键</h2><p>真正让人留下来的桌宠，几乎不制造义务。不需要定时喂食，不会因为两天没上线而难过，也不会弹窗提醒你「它饿了」。它把陪伴的成本压到接近零，却保留了回应的温度。</p><h2>不打扰，是最高级的设计</h2><p>桌宠不该抢焦点，不该在演示文档时突然跳出来。可隐藏、可静置、可在屏幕边缘安静待着——这些限制看似削弱了存在感，实际决定了它能不能被长期留在桌面上。</p><blockquote><p>陪伴的价值不在于它做了多少，而在于它打扰了你多少。</p></blockquote>',
 1, 0, 0, 0, 0, 0, 98, '2026-12-11 15:40:00', NOW(), NOW(), NULL);

-- 4. 桌宠卡顿优化
INSERT INTO `zsk_content` (`id`, `category_id`, `title`, `author`, `cover`, `tags`, `summary`, `seo_title`, `seo_keywords`, `seo_description`, `content`, `status`, `is_top`, `attachment_count`, `views`, `favorite_count`, `comment_count`, `sort`, `publish_time`, `create_time`, `update_time`, `delete_time`) VALUES
(4, 1, '桌宠拖动为什么卡：从频繁改窗口位置到 CSS 变换', '桌宠实验室', '/storage/image/20261211/cover-performance.jpg', '桌面宠物,桌宠,性能优化',
 '桌宠卡顿多半不是渲染问题，而是拖动时高频 IPC 让主进程位置更新排成长队。本文解释一种绕开排队的做法。',
 '', '桌宠卡顿,桌面宠物,性能优化,Electron',
 '拆解电子桌宠拖动卡顿的根因：高频 IPC 与主进程 setPosition 积压，以及用全屏透明窗配合 CSS 变换的优化思路。',
 '<p>「桌宠一拖就掉帧」是很多人放弃它的直接原因。直觉上会怀疑动画太重、粒子太多，但真正的瓶颈往往在别处。</p><h2>根因在主进程</h2><p>常见实现是：鼠标每移动一次，渲染进程通过 IPC 把新坐标发给主进程，主进程调用窗口 <code>setPosition</code>。鼠标事件每秒能产生上百次，IPC 排队、主进程逐个处理、系统再重绘窗口——一条链下来，延迟不断累积，表现就是「跟手但不跟速」甚至明显掉帧。</p><p>这类卡顿<strong>不是渲染能力不够</strong>，而是把本该由合成层完成的位移，交给了最慢的一条路径。</p><h2>绕开排队：让位移留在渲染层</h2><p>一种有效做法是：不再移动小窗口，而是铺一个全屏透明窗口，宠物画在窗口内，拖动时用 <code>translate3d</code> 直接改 CSS 变换。位移交给 GPU 合成，不再经过主进程，也不再触发窗口管理器的频繁重排。</p><ul><li>透明区域设置鼠标穿透，不挡下面的应用</li><li>拖动期间不写磁盘、不做持久化，松手时再保存一次坐标</li><li>动画用 transform / opacity，避免触发 layout</li></ul><h2>效果与代价</h2><p>实测里，同样的机器从「拖一下顿一下」变成「跟手顺滑」。代价是多一层全屏窗口需要管理，以及要小心透明区域的点击穿透范围。但相比卡顿，这笔交换是划算的。</p><blockquote><p>性能优化的第一步，是找到真正的瓶颈；多数时候，它不在你以为的那个方向。</p></blockquote>',
 1, 0, 0, 0, 0, 0, 97, '2026-12-11 15:30:00', NOW(), NOW(), NULL);

-- 5. 交互设计三原则
INSERT INTO `zsk_content` (`id`, `category_id`, `title`, `author`, `cover`, `tags`, `summary`, `seo_title`, `seo_keywords`, `seo_description`, `content`, `status`, `is_top`, `attachment_count`, `views`, `favorite_count`, `comment_count`, `sort`, `publish_time`, `create_time`, `update_time`, `delete_time`) VALUES
(5, 1, '桌宠交互三原则：可见、可点、可停', '桌宠实验室', '/storage/image/20261211/cover-interaction.jpg', '桌面宠物,桌宠,交互设计,不打扰设计',
 '一只桌宠好不好用，看它能不能被看见、被点中、被放下。用三条原则拆解桌宠的交互边界。',
 '', '桌宠交互,桌面宠物,交互设计',
 '用可见、可点、可停三条原则，拆解电子桌宠的交互设计与免打扰边界。',
 '<p>桌宠的交互面很小：一个图标、几次点击、一点成长反馈。正因如此，每条原则都容易被忽略。</p><h2>一、可见：存在但不抢眼</h2><p>桌宠要能被一眼找到，但不能盖住正在做的事。合适的默认位置是屏幕边缘或任务栏附近，尺寸克制，颜色与桌面不打架。首次启动给一个轻提示，之后就安静下来。</p><h2>二、可点：反馈要即时、确定</h2><p>点击后必须有明确回应——一个动作、一段动画、一次数值变化都可以。最差的是「点了没反应」，会让用户怀疑自己点没点中。反馈最好在百毫秒内出现，且每次行为一致，形成可预期的手感。</p><h2>三、可停：允许被忽略</h2><p>没有静音、隐藏、暂停的桌宠，最终会被卸载。用户忙的时候需要它彻底消失，闲的时候又能一键唤回。<em>能体面地退出注意力中心</em>，是桌宠区别于弹窗广告的关键。</p><blockquote><p>桌宠的目标不是被一直看着，而是需要的时候一直在。</p></blockquote>',
 1, 0, 0, 0, 0, 0, 96, '2026-12-11 15:20:00', NOW(), NOW(), NULL);

-- 6. 成长体系
INSERT INTO `zsk_content` (`id`, `category_id`, `title`, `author`, `cover`, `tags`, `summary`, `seo_title`, `seo_keywords`, `seo_description`, `content`, `status`, `is_top`, `attachment_count`, `views`, `favorite_count`, `comment_count`, `sort`, `publish_time`, `create_time`, `update_time`, `delete_time`) VALUES
(6, 1, '桌宠的成长体系怎么做才有粘性，又不让人疲惫', '桌宠实验室', '/storage/image/20261211/cover-growth.jpg', '桌面宠物,桌宠,成长体系,交互设计',
 '成长值、形态变化、每日任务：桌宠的养成机制如何拿捏分寸，既不无聊也不变成负担。',
 '', '桌宠成长体系,电子宠物,养成设计',
 '拆解桌宠成长体系的设计分寸：进度可见、成长可感、任务克制。',
 '<p>没有成长线的桌宠，新鲜感通常撑不过一周；成长线太重的桌宠，又会在两周内变成负担。分寸感是养成设计的核心。</p><h2>进度要看得见</h2><p>用户需要知道「我养到哪了」。等级、经验条、当前形态这些状态最好放在一眼能看到的位置，并且每次互动都有可感知的变化。<strong>看不到进度的养成，等于没有养成</strong>。</p><h2>成长要有形态变化</h2><p>数字增长本身不够。真正让人有成就感的是外观变化：多一片叶子、亮一颗星、换一种表情。形态变化把抽象的经验变成了具体的「它长大了」。</p><h2>任务要克制</h2><p>每日任务能提高打开率，也最容易把陪伴变成上班。<em>把任务做成可选而非必做</em>，让没完成的人不焦虑，是长期留存的前提。</p><h2>进度跟着账号走</h2><p>本地存档最大的问题是换机即归零。把成长进度绑定到账号，意味着用户投入的时间不会白费——这也是很多人愿意长期养下去的现实基础。</p>',
 1, 0, 0, 0, 0, 0, 95, '2026-12-11 15:10:00', NOW(), NOW(), NULL);

-- 7. 隐私边界
INSERT INTO `zsk_content` (`id`, `category_id`, `title`, `author`, `cover`, `tags`, `summary`, `seo_title`, `seo_keywords`, `seo_description`, `content`, `status`, `is_top`, `attachment_count`, `views`, `favorite_count`, `comment_count`, `sort`, `publish_time`, `create_time`, `update_time`, `delete_time`) VALUES
(7, 1, '桌宠的隐私边界：本地运行与账号同步如何取舍', '桌宠实验室', '/storage/image/20261211/cover-privacy.jpg', '桌面宠物,桌宠,账号同步,不打扰设计',
 '桌宠要同步成长进度，又不该收集桌面内容。本地渲染加账号同步，是当下比较稳的分工。',
 '', '桌宠隐私,本地运行,账号同步,桌面宠物',
 '讨论电子桌宠的隐私边界：哪些数据该上云、哪些必须留在本地。',
 '<p>桌宠常驻桌面，天然靠近用户的私人空间。它到底该知道多少？这个问题比功能列表更值得先想清楚。</p><h2>该上云的：进度，不是画面</h2><p>账号同步的价值是保住成长值、等级和解锁形态。这些数据体量小、敏感度低，适合放云端。<strong>屏幕内容、窗口标题、剪贴板则完全不该被采集</strong>——桌宠没有理由知道你正在写什么。</p><h2>该留本地的：状态与交互</h2><p>宠物当前在哪、这一刻播放什么动画、鼠标是否悬停，这些高频状态留在本地即可。既减少网络请求，也避免把行为轨迹变成可分析的日志。</p><h2>权限要最小化</h2><p>一个常驻桌面的程序，申请的权限越多，用户越难安心。除必要的窗口与输入监听外，其余权限默认不开；需要时明确告知用途，并允许用户关掉。</p><blockquote><p>让用户放心的最有效方式，是让他知道你没在收集什么。</p></blockquote>',
 1, 0, 0, 0, 0, 0, 94, '2026-12-11 15:00:00', NOW(), NOW(), NULL);

-- 8. 换机迁移
INSERT INTO `zsk_content` (`id`, `category_id`, `title`, `author`, `cover`, `tags`, `summary`, `seo_title`, `seo_keywords`, `seo_description`, `content`, `status`, `is_top`, `attachment_count`, `views`, `favorite_count`, `comment_count`, `sort`, `publish_time`, `create_time`, `update_time`, `delete_time`) VALUES
(8, 1, '换电脑了，桌宠怎么办：激活码与设备迁移实践', '桌宠实验室', '/storage/image/20261211/cover-migration.jpg', '桌面宠物,桌宠,账号同步,成长体系',
 '换机不必重新买：在「我的桌宠」自助查看激活码，确认版本一致后重装即可，成长进度跟着账号走。',
 '', '桌宠换机,激活码,设备迁移,桌面宠物',
 '桌宠换机迁移指南：自助查看激活码、核对安装包版本、保留成长进度。',
 '<p>换电脑时最常问的问题是：桌宠要不要重新买？多数情况下不用。真正需要注意的只有两件事：激活码在哪，以及版本对不对。</p><h2>第一步：找到激活码</h2><p>登录后在「我的桌宠」里可以看到已激活的桌宠及其激活码。<em>这个入口是自助的</em>，不必再联系卖家，也不会因为换机而失效。</p><h2>第二步：核对版本</h2><p>激活码通常与安装包版本绑定。例如 xmas-tree@1.0.0 的激活码，不能拿去激活其它版本的安装包。重装前先确认两者版本一致，这是绝大多数激活失败的原因。</p><h2>第三步：确认进度还在</h2><p>成长进度绑定账号，登录同一账号后即可继续。如果发现进度回到起点，多半是登错了账号，而不是数据丢了。</p><h2>一个容易被忽略的细节</h2><p>旧电脑上的本地缓存不会自动删除。确认新机一切正常后，再清理旧机数据；这样即使中途出问题，也还留着一个可回退的现场。</p>',
 1, 0, 0, 0, 0, 0, 93, '2026-12-11 14:50:00', NOW(), NOW(), NULL);

-- 9. 节日限定
INSERT INTO `zsk_content` (`id`, `category_id`, `title`, `author`, `cover`, `tags`, `summary`, `seo_title`, `seo_keywords`, `seo_description`, `content`, `status`, `is_top`, `attachment_count`, `views`, `favorite_count`, `comment_count`, `sort`, `publish_time`, `create_time`, `update_time`, `delete_time`) VALUES
(9, 1, '节日限定桌宠为什么更受欢迎：从圣诞树桌宠说起', '桌宠实验室', '/storage/image/20261211/cover-seasonal.jpg', '桌面宠物,桌宠,圣诞树桌宠,节日限定',
 '节日限定款把季节情绪装进桌面。以圣诞树桌宠为例，拆解限定外观、稀缺感与社交传播的组合。',
 '', '节日限定,圣诞树桌宠,桌宠皮肤,桌面宠物',
 '分析节日限定桌宠的吸引力来源：季节情绪、稀缺感与可分享性。',
 '<p>如果观察桌宠的打开率，节日期间总会有一波明显上涨。这不完全是运气——<strong>节日和桌宠天然适配</strong>。</p><h2>季节情绪的物理载体</h2><p>圣诞、新年、中秋这些节点自带明确的视觉语言。把这些元素做成桌宠，相当于给桌面换了一次季节点缀。用户不需要额外布置，打开电脑就有氛围。</p><h2>限定带来的稀缺感</h2><p>限定款只在特定时间出现，这种时间窗口会推动犹豫的人尽快决定。对已经养了常规桌宠的人来说，限定外观也是一次低成本的「换装」。</p><h2>可分享，才传播得开</h2><p>好看的桌宠天然适合截图分享。一棵会眨眼的小树出现在别人屏幕里，比任何参数都更有说服力。<em>视觉记忆点，是桌宠最好的广告</em>。</p><h2>热度之后留下什么</h2><p>节日款的价值不该止于当月。做法是把互动与成长做成通用能力，节日只负责外观和情绪——这样节过完了，那只桌宠依然值得留在桌面上。</p>',
 1, 0, 0, 0, 0, 0, 92, '2026-12-11 14:40:00', NOW(), NOW(), NULL);

-- 10. 不打扰设计
INSERT INTO `zsk_content` (`id`, `category_id`, `title`, `author`, `cover`, `tags`, `summary`, `seo_title`, `seo_keywords`, `seo_description`, `content`, `status`, `is_top`, `attachment_count`, `views`, `favorite_count`, `comment_count`, `sort`, `publish_time`, `create_time`, `update_time`, `delete_time`) VALUES
(10, 1, '桌宠与效率工具共存：不打扰才是最高级的设计', '桌宠实验室', '/storage/image/20261211/cover-nonintrusive.jpg', '桌面宠物,桌宠,不打扰设计,交互设计',
 '桌宠和效率工具共享同一块屏幕。透明、置底、可隐藏、开机自启克制——这些限制决定了它能不能长期留在桌面。',
 '', '桌宠设计,不打扰,桌面宠物,效率工具',
 '从免打扰角度总结电子桌宠的设计边界：透明、置底、可隐藏、克制自启。',
 '<p>桌宠和效率工具共享同一块屏幕，天然存在竞争关系。它想被看见，你希望它别碍事。好的设计不是在这两者间折中，而是让「不碍事」本身成为体验的一部分。</p><h2>透明与置底</h2><p>背景透明、窗口置底，使桌宠不遮挡文档和浏览器；鼠标穿透让点击直接落到下面的应用上。<strong>这些技术细节最终决定的是心理感受</strong>：它像摆件，不像弹窗。</p><h2>可隐藏，是必备而不是加分</h2><p>演示、录屏、专注工作时，需要一键让桌宠消失。隐藏后不推送、不弹提醒、不打断，才是真正把控制权交还给用户。</p><h2>开机自启要克制</h2><p>默认开机自启能提高打开率，也很容易引起反感。更稳妥的做法是让用户自己选择，并在首次启动时解释清楚。</p><blockquote><p>桌宠最好的状态，是你忘了它在；需要它时，它又一直在。</p></blockquote><h2>和效率工具的分工</h2><p>效率工具负责解决问题，桌宠负责让解决问题的人没那么紧绷。接受这个分工，就不会把桌宠做成又一个待办清单。</p>',
 1, 0, 0, 0, 0, 0, 91, '2026-12-11 14:30:00', NOW(), NOW(), NULL);

-- -------------------------------------------------------------
-- 六、文章与标签建立关联（前台详情页标签由此读取）
-- -------------------------------------------------------------
INSERT INTO `zsk_content_tag` (`content_id`, `tag_id`) VALUES
(1, 1), (1, 2), (1, 3), (1, 4), (1, 7),
(2, 1), (2, 2), (2, 4),
(3, 1), (3, 2), (3, 4), (3, 10),
(4, 1), (4, 2), (4, 6),
(5, 1), (5, 2), (5, 5), (5, 10),
(6, 1), (6, 2), (6, 7), (6, 5),
(7, 1), (7, 2), (7, 8), (7, 10),
(8, 1), (8, 2), (8, 8), (8, 7),
(9, 1), (9, 2), (9, 3), (9, 9),
(10, 1), (10, 2), (10, 10), (10, 5);

-- -------------------------------------------------------------
-- 七、把圣诞树桌宠模板绑定到第 1 篇文章
--     若线上有多个 xmas-tree 模板且只想更新某一个，请把 WHERE 改成按 id 限定。
-- -------------------------------------------------------------
UPDATE `zsk_pet_template` SET `content_id` = 1 WHERE `pet_type` = 'xmas-tree';

-- -------------------------------------------------------------
-- 八、执行后自查（预期：内容 10，其中已发布 10、回收站 0；分类 1；标签 10）
-- -------------------------------------------------------------
SELECT
  (SELECT COUNT(*) FROM `zsk_content`)                                         AS content_total,
  (SELECT COUNT(*) FROM `zsk_content` WHERE `status` = 1 AND `delete_time` IS NULL) AS content_published,
  (SELECT COUNT(*) FROM `zsk_content` WHERE `delete_time` IS NOT NULL)          AS content_recycle,
  (SELECT COUNT(*) FROM `zsk_category`)                                        AS category_total,
  (SELECT COUNT(*) FROM `zsk_tag`)                                             AS tag_total,
  (SELECT COUNT(*) FROM `zsk_content_tag`)                                     AS content_tag_total;

-- 桌宠模板绑定自查：应有 content_id = 1
SELECT `id`, `name`, `pet_type`, `content_id` FROM `zsk_pet_template` ORDER BY `id`;
