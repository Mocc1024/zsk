<?php
declare (strict_types = 1);

namespace app\controller;

use app\BaseController;
use app\service\Setting;

/**
 * 后台：桌面宠物成长规则配置
 *
 * 规则全部存在 zsk_setting（group=pet），运营改完即时生效：
 * 服务端每次互动/结算都现读配置，不需要重启或清数据。
 *
 * 与 PointConfigController 同一套套路（FIELDS 白名单 + Setting::set 清缓存），
 * 只暴露运营真正需要调的数值，模板、令牌、设备数等运维参数不放这里。
 */
class PetConfigController extends BaseController
{
    /**
     * 可配置项
     *
     * 键（Setting 中统一加 pet. 前缀）=> [分组, 名称, 说明, 最小值, 最大值, 默认值]
     * 分组顺序即页面展示顺序：action 互动 / decay 自然衰减 / level 升级。
     */
    private const FIELDS = [
        'exp_feed'     => ['action', '喂食经验', '每次喂食获得的经验', 0, 9999, 3],
        'feed_hunger'  => ['action', '喂食增加饱食度', '每次喂食提升的饱食度，超过 100 按 100 算', 0, 100, 20],
        'feed_mood'    => ['action', '喂食增加心情', '每次喂食提升的心情，0 表示不加', 0, 100, 0],
        'feed_cd'      => ['action', '喂食冷却(秒)', '两次喂食的最小间隔，0 表示不限制', 0, 2592000, 600],

        'exp_water'    => ['action', '喝水经验', '每次喝水获得的经验', 0, 9999, 2],
        'water_hunger' => ['action', '喝水增加饱食度', '每次喝水提升的饱食度，0 表示不加', 0, 100, 0],
        'water_mood'   => ['action', '喝水增加心情', '每次喝水提升的心情，超过 100 按 100 算', 0, 100, 10],
        'water_cd'     => ['action', '喝水冷却(秒)', '两次喝水的最小间隔，0 表示不限制', 0, 2592000, 600],

        'exp_pat'      => ['action', '抚摸经验', '每次抚摸获得的经验', 0, 9999, 1],
        'pat_hunger'   => ['action', '抚摸增加饱食度', '每次抚摸提升的饱食度，0 表示不加', 0, 100, 0],
        'pat_mood'     => ['action', '抚摸增加心情', '每次抚摸提升的心情，超过 100 按 100 算', 0, 100, 5],
        'pat_cd'       => ['action', '抚摸冷却(秒)', '两次抚摸的最小间隔，0 表示不限制', 0, 2592000, 60],

        'decay_sec'    => ['decay', '衰减间隔(秒)', '每隔多少秒结算一次自然衰减，最小 60 秒', 60, 86400, 1200],
        'decay_hunger' => ['decay', '每次饱食度下降', '每结算一次扣掉的饱食度，0 表示不衰减', 0, 100, 1],
        'decay_mood'   => ['decay', '每次心情下降', '每结算一次扣掉的心情，0 表示不衰减', 0, 100, 1],

        'level_step' => ['level', '每级所需经验', '等级 = 经验 ÷ 该值 + 1，改小升级更快', 1, 100000, 100],
        'level_max'  => ['level', '等级上限', '超过该等级不再升级，0 表示不限制', 0, 999, 0],

        'stage_mature' => ['level', '成熟期起始等级', '等级达到该值进入成熟期，之前的等级为幼年体', 2, 999, 3],
        'stage_full'   => ['level', '完全体起始等级', '等级达到该值进入完全体，需大于成熟期起始等级', 3, 999, 10],

        'auto_say_sec' => ['talk', '自动说话间隔(秒)', '桌宠每隔多少秒自己说一句词库内容，0 表示关闭；86400 秒 = 1 天', 0, 86400, 0],
    ];

    /** 分组标题与说明 */
    private const SECTIONS = [
        'action' => ['title' => '互动增益、经验与冷却', 'desc' => '喂食 / 喝水 / 抚摸由服务端结算，改完下一次互动即生效；饱食度和心情最高 100'],
        'decay'  => ['title' => '饱食度与心情自然衰减', 'desc' => '按间隔整周期扣减，检查点只前进整周期，不会因为频繁打开客户端而重置'],
        'level'  => ['title' => '升级规则', 'desc' => '经验只增不减，升级由服务端按经验换算，客户端只负责展示'],
        'talk'   => ['title' => '自动说话', 'desc' => '桌宠会从后台「词库管理」中随机取一句说出来；设为 0 表示关闭自动说话，手动「说句话」不受影响'],
    ];

    /**
     * 规则列表（按分组返回）
     */
    public function rules()
    {
        $this->checkPermission('pet.config');

        $sections = [];
        foreach (self::SECTIONS as $key => $meta) {
            $sections[$key] = [
                'key'    => $key,
                'title'  => $meta['title'],
                'desc'   => $meta['desc'],
                'fields' => [],
            ];
        }

        foreach (self::FIELDS as $name => [$section, $title, $remark, $min, $max, $default]) {
            $sections[$section]['fields'][] = [
                'key'    => $name,
                'name'   => $title,
                'remark' => $remark,
                'min'    => $min,
                'max'    => $max,
                'value'  => Setting::int('pet.' . $name, $default),
            ];
        }

        return $this->success(['sections' => array_values($sections)]);
    }

    /**
     * 保存规则（只处理提交上来的字段，未提交的保持原值）
     */
    public function saveRules()
    {
        $this->checkPermission('pet.config.save');

        $data = $this->params();
        $changed = [];

        // 先校验「成熟期 < 完全体」再落库，避免存进一组互相矛盾的值
        $nextMature = array_key_exists('stage_mature', $data)
            ? (int) $data['stage_mature']
            : Setting::int('pet.stage_mature', 3);
        $nextFull = array_key_exists('stage_full', $data)
            ? (int) $data['stage_full']
            : Setting::int('pet.stage_full', 10);
        if ($nextFull <= $nextMature) {
            return $this->fail('完全体起始等级必须大于成熟期起始等级（当前 ' . $nextMature . ' / ' . $nextFull . '）');
        }

        foreach (self::FIELDS as $name => [$section, $title, $remark, $min, $max, $default]) {
            if (!array_key_exists($name, $data)) {
                continue;
            }

            $raw = $data[$name];
            if ($raw === '' || $raw === null || !is_numeric($raw)) {
                return $this->fail($title . '需要填写数字');
            }

            $value = (int) $raw;
            if ($value < $min) {
                return $this->fail($title . '不能小于 ' . $min);
            }
            if ($value > $max) {
                return $this->fail($title . '不能大于 ' . $max);
            }

            $old = Setting::int('pet.' . $name, $default);
            if ($old === $value) {
                continue;
            }

            Setting::set('pet', $name, (string) $value);
            $changed[] = $title . ' ' . $old . ' → ' . $value;
        }

        if ($changed) {
            $this->log('pet', 'config', '更新成长规则：' . implode('；', $changed));
        }

        return $this->success(null, $changed ? '规则已保存，即时生效' : '没有需要保存的改动');
    }
}
