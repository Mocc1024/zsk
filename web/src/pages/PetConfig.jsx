import { useEffect, useMemo, useState } from 'react';
import { Alert, Button, Card, Divider, InputNumber, Spin, Typography, message } from 'antd';
import { petConfigApi } from '../api';
import { useAuth } from '../store/AuthContext';

const { Text } = Typography;

/**
 * 桌面宠物成长规则
 *
 * 所有数值存在 zsk_setting（group=pet），服务端每次互动/结算现读，
 * 保存后下一次互动就生效，不需要重启、也不影响已有宠物的历史数据。
 * 字段清单由后端 PetConfigController::FIELDS 定义，这里只负责渲染。
 */
export default function PetConfig() {
  const { hasPermission } = useAuth();
  const canSave = hasPermission('pet.config.save');

  const [sections, setSections] = useState([]);
  const [loading, setLoading] = useState(true);
  const [saving, setSaving] = useState(false);

  const load = () => {
    setLoading(true);
    petConfigApi
      .rules()
      .then((res) => setSections(res.data.sections || []))
      .catch(() => {})
      .finally(() => setLoading(false));
  };

  useEffect(load, []);

  /** 拍平成 key => value，方便算预览文案 */
  const values = useMemo(() => {
    const map = {};
    sections.forEach((section) => {
      section.fields.forEach((field) => {
        map[field.key] = Number(field.value) || 0;
      });
    });
    return map;
  }, [sections]);

  const update = (sectionKey, fieldKey, value) => {
    setSections((prev) =>
      prev.map((section) =>
        section.key !== sectionKey
          ? section
          : {
              ...section,
              fields: section.fields.map((field) =>
                field.key === fieldKey ? { ...field, value } : field
              ),
            }
      )
    );
  };

  const save = async () => {
    setSaving(true);
    const payload = {};
    sections.forEach((section) => {
      section.fields.forEach((field) => {
        payload[field.key] = Number(field.value) || 0;
      });
    });
    try {
      await petConfigApi.saveRules(payload);
      message.success('规则已保存，即时生效');
      load();
    } catch (e) {
      // 错误提示已由拦截器统一处理
    } finally {
      setSaving(false);
    }
  };

  const decayMinutes = Math.max(1, Math.round((values.decay_sec || 1200) / 60));
  const noDecay = !values.decay_hunger && !values.decay_mood;
  const levelCap = values.level_max > 0 ? `最高 Lv.${values.level_max}` : '不设等级上限';

  return (
    <Card
      title="成长规则"
      extra={
        canSave ? (
          <Button type="primary" loading={saving} onClick={save}>
            保存规则
          </Button>
        ) : null
      }
    >
      <Alert
        type="info"
        showIcon
        style={{ marginBottom: 16 }}
        message="改完保存即生效，正在使用的宠物也会按新规则结算"
        description={
          loading
            ? '正在读取当前规则…'
            : noDecay
              ? `当前关闭了自然衰减；升级：每 ${values.level_step || 100} 点经验升 1 级，${levelCap}。`
              : `自然衰减：每 ${decayMinutes} 分钟，饱食度 -${values.decay_hunger}、心情 -${values.decay_mood}；升级：每 ${values.level_step || 100} 点经验升 1 级，${levelCap}。`
        }
      />

      <Spin spinning={loading}>
        {sections.map((section, index) => (
          <div key={section.key}>
            {index > 0 ? <Divider /> : null}
            <Text strong style={{ fontSize: 15 }}>
              {section.title}
            </Text>
            <div style={{ color: '#8c8c8c', margin: '4px 0 12px' }}>{section.desc}</div>

            {section.fields.map((field) => (
              <div
                key={field.key}
                style={{ display: 'flex', alignItems: 'center', gap: 12, marginBottom: 12 }}
              >
                <span style={{ width: 150 }}>{field.name}</span>
                <InputNumber
                  min={field.min}
                  max={field.max}
                  precision={0}
                  disabled={!canSave}
                  value={field.value}
                  onChange={(v) => update(section.key, field.key, v ?? 0)}
                  style={{ width: 140 }}
                />
                <span style={{ color: '#8c8c8c' }}>{field.remark}</span>
              </div>
            ))}
          </div>
        ))}

        {!loading && !sections.length ? (
          <Text type="secondary">暂无可配置项，请先执行 database/upgrade_pet_rules.sql。</Text>
        ) : null}
      </Spin>

      <div style={{ marginTop: 20, color: '#8c8c8c' }}>
        宠物属性都是 0~100：互动增益到 100 封顶、自然衰减到 0 封顶；填 0 表示该动作不加（或不衰减）。
        经验只增不减，等级由累计经验换算，改动会同时影响后台列表、门户「我的桌宠」和桌面客户端的展示。
      </div>
    </Card>
  );
}
