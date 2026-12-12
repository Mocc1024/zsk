import { useCallback, useEffect, useState } from 'react';
import { Link } from 'react-router-dom';
import { petApi } from '../api';

/** 互动动作与文案：与服务端 PetService::actionConfig 对齐 */
const ACTIONS = [
  { key: 'feed', label: '喂食' },
  { key: 'water', label: '喝水' },
  { key: 'pat', label: '抚摸' },
];

const ACTION_LABEL = {
  feed: '喂食',
  water: '喝水',
  pat: '抚摸',
  rename: '改名',
  system: '系统',
  levelup: '升级',
};

/** 提示条的自动消失定时器（模块级，避免每次渲染都重置） */
let flashTimer = 0;

/** 冷却秒数转成人话：600 → 10 分钟 */
const cooldownText = (seconds) => {
  const s = Number(seconds) || 0;
  if (s <= 0) return '无限制';
  return s >= 60 ? `${Math.round(s / 60)} 分钟` : `${s} 秒`;
};

/** 互动增益文案：饱食/心情为 0 的不提，例如「饱食+20」 */
const gainText = (action) =>
  [
    Number(action.hunger) > 0 ? `饱食+${action.hunger}` : '',
    Number(action.mood) > 0 ? `心情+${action.mood}` : '',
  ]
    .filter(Boolean)
    .join('、');

/** 饱食度/心情条：0-100 */
function Meter({ label, value, color }) {
  const v = Math.max(0, Math.min(100, Number(value) || 0));
  return (
    <div className="pet-meter">
      <span className="pet-meter-label">{label}</span>
      <span className="pet-meter-track">
        <span className="pet-meter-fill" style={{ width: `${v}%`, background: color }} />
      </span>
      <span className="pet-meter-value">{v}</span>
    </div>
  );
}

/**
 * 我的桌宠
 *
 * 这里只是「查看与轻互动」的网页入口：真正的宠物跑在用户电脑上的客户端里，
 * 成长数值由服务端计算，两边读的是同一份数据。
 * 主要用途是换电脑——登录网站取当前激活码，再在新电脑上激活。
 */
export default function MyPets() {
  const [pets, setPets] = useState([]);
  const [rules, setRules] = useState(null);
  const [loading, setLoading] = useState(true);
  const [busy, setBusy] = useState('');
  const [notice, setNotice] = useState(null);

  const [codeTip, setCodeTip] = useState(null);
  const [devicePet, setDevicePet] = useState(null);
  const [devices, setDevices] = useState([]);
  const [deviceLoading, setDeviceLoading] = useState(false);
  const [logPet, setLogPet] = useState(null);
  const [logs, setLogs] = useState([]);
  const [logTotal, setLogTotal] = useState(0);
  const [logPage, setLogPage] = useState(1);
  const [logLoading, setLogLoading] = useState(false);
  const [renaming, setRenaming] = useState(null);
  const [renameValue, setRenameValue] = useState('');

  const flash = (type, text) => {
    setNotice({ type, text });
    window.clearTimeout(flashTimer);
    flashTimer = window.setTimeout(() => setNotice(null), 4000);
  };

  const loadPets = useCallback(async () => {
    setLoading(true);
    try {
      const res = await petApi.list();
      setPets(res.data.list || []);
      setRules(res.data.rules || null);
    } catch (e) {
      flash('error', e.message || '加载失败');
    } finally {
      setLoading(false);
    }
  }, []);

  useEffect(() => {
    loadPets();
  }, [loadPets]);

  /** 用服务端返回的最新状态替换本地那一条，避免整页重载 */
  const applyPet = (pet) => {
    setPets((prev) => prev.map((item) => (item.id === pet.id ? { ...item, ...pet } : item)));
  };

  const handleInteract = async (pet, action) => {
    const key = `${pet.id}-${action}`;
    setBusy(key);
    try {
      const res = await petApi.interact(pet.id, action);
      applyPet(res.data.pet);
      const gain = Number(res.data.expGain || 0);
      flash('ok', `${ACTION_LABEL[action]}成功，经验 +${gain}${res.data.levelUp ? `，升到 Lv.${res.data.pet.level} 啦` : ''}`);
    } catch (e) {
      flash('error', e.message || '操作失败');
    } finally {
      setBusy('');
    }
  };

  const openCode = async (pet) => {
    setBusy(`code-${pet.id}`);
    try {
      const res = await petApi.license(pet.id);
      setCodeTip({ pet, license: res.data.license });
    } catch (e) {
      flash('error', e.message || '获取激活码失败');
    } finally {
      setBusy('');
    }
  };

  const copyCode = async (code) => {
    try {
      await navigator.clipboard.writeText(code);
      flash('ok', '激活码已复制');
    } catch {
      flash('error', '浏览器不允许自动复制，请手动选中复制');
    }
  };

  const openDevices = async (pet) => {
    setDevicePet(pet);
    setDevices([]);
    setDeviceLoading(true);
    try {
      const res = await petApi.devices(pet.id);
      setDevices(res.data.list || []);
    } catch (e) {
      flash('error', e.message || '加载设备失败');
    } finally {
      setDeviceLoading(false);
    }
  };

  const revokeDevice = async (row) => {
    try {
      await petApi.revokeDevice(devicePet.id, row.id);
      setDevices((prev) => prev.map((d) => (d.id === row.id ? { ...d, status: 0 } : d)));
      flash('ok', '已解绑，可在新电脑重新激活');
    } catch (e) {
      flash('error', e.message || '解绑失败');
    }
  };

  const openLogs = async (pet, page = 1) => {
    setLogPet(pet);
    setLogPage(page);
    setLogLoading(true);
    try {
      const res = await petApi.logs(pet.id, { page, limit: 10 });
      setLogs(res.data.list || []);
      setLogTotal(Number(res.data.total || 0));
    } catch (e) {
      flash('error', e.message || '加载日志失败');
    } finally {
      setLogLoading(false);
    }
  };

  const submitRename = async () => {
    if (!renaming) {
      return;
    }
    try {
      await petApi.rename(renaming.id, renameValue.trim());
      applyPet({ ...renaming, name: renameValue.trim() });
      setRenaming(null);
      flash('ok', '已改名');
    } catch (e) {
      flash('error', e.message || '改名失败');
    }
  };

  const totalPages = Math.max(1, Math.ceil(logTotal / 10));

  return (
    <div className="card">
      <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginBottom: 8 }}>
        <h1 className="page-title" style={{ margin: 0 }}>
          我的桌宠
        </h1>
        <Link to="/profile" style={{ color: 'var(--brand)', textDecoration: 'none' }}>
          返回个人中心
        </Link>
      </div>
      <p className="placeholder" style={{ marginTop: 0 }}>
        宠物养在你电脑上的客户端里，成长数据保存在账号下。换电脑时登录这里取激活码，
        在新电脑激活就能接着养。
      </p>

      {notice ? <p className={notice.type === 'error' ? 'auth-error' : 'auth-success'}>{notice.text}</p> : null}

      {loading ? (
        <p className="placeholder">加载中…</p>
      ) : pets.length ? (
        <div className="pet-grid">
          {pets.map((pet) => (
            <article key={pet.id} className="pet-card">
              <div className="pet-card-head">
                <div>
                  <strong className="pet-card-name">{pet.name}</strong>
                  <div className="pet-card-type">{pet.petType}</div>
                </div>
                <span className={Number(pet.status) === 1 ? 'pet-badge' : 'pet-badge off'}>
                  {Number(pet.status) === 1 ? '正常' : '已停用'}
                </span>
              </div>

              <div className="pet-level">
                Lv.{pet.level} <span>经验 {pet.exp}</span>
              </div>
              {Number(pet.expToNext) > 0 ? (
                <div className="pet-level-next">
                  距离 Lv.{pet.nextLevel} 还需 {pet.expToNext} 经验
                </div>
              ) : null}
              <Meter
                label="升级"
                value={Math.round((Number(pet.levelProgress) || 0) * 100)}
                color="var(--ok, #52c41a)"
              />

              <Meter label="饱食" value={pet.hunger} color="var(--hot)" />
              <Meter label="心情" value={pet.mood} color="var(--brand)" />

              <div className="pet-actions">
                {ACTIONS.map((a) => (
                  <button
                    key={a.key}
                    type="button"
                    className="btn"
                    disabled={busy === `${pet.id}-${a.key}` || Number(pet.status) !== 1}
                    onClick={() => handleInteract(pet, a.key)}
                  >
                    {a.label}
                  </button>
                ))}
              </div>

              <div className="pet-links">
                <button type="button" onClick={() => openCode(pet)} disabled={busy === `code-${pet.id}`}>
                  换电脑激活码
                </button>
                <button type="button" onClick={() => openDevices(pet)}>
                  已绑电脑
                </button>
                <button type="button" onClick={() => openLogs(pet, 1)}>
                  成长日志
                </button>
                <button
                  type="button"
                  onClick={() => {
                    setRenaming(pet);
                    setRenameValue(pet.name);
                  }}
                >
                  改名
                </button>
              </div>
            </article>
          ))}
        </div>
      ) : (
        <p className="placeholder">
          账号下还没有桌宠。下单后由客服为你的账号开通，开通完成后刷新本页即可看到。
        </p>
      )}

      {rules ? (
        <details className="pet-rules">
          <summary>等级与经验说明</summary>
          <ul>
            <li>
              等级只看累计经验：每 <b>{rules.levelStep}</b> 点经验升 1 级，即 Lv.1 为 0~
              {rules.levelStep - 1} 点、Lv.2 为 {rules.levelStep}~{rules.levelStep * 2 - 1} 点，以此类推；
              {rules.maxLevel > 0 ? `最高 Lv.${rules.maxLevel}。` : '等级没有上限，也没有单独的升级任务。'}
            </li>
            <li>
              互动效果：
              {(rules.actions || [])
                .map(
                  (a) =>
                    ` ${a.label} +${a.exp} 经验${gainText(a) ? `（${gainText(a)}）` : ''}（冷却 ${cooldownText(
                      a.cooldown
                    )}）`
                )
                .join('、')}
              ，每天可重复，冷却结束就能再点。
            </li>
            <li>
              经验只增不减；饱食度每 {Math.max(1, Math.round((Number(rules.decaySeconds) || 1200) / 60))} 分钟
              下降 {rules.decayHunger ?? 1} 点、心情同样周期下降 {rules.decayMood ?? 1} 点，只影响宠物状态，不扣经验。
            </li>
            <li>等级、经验由服务端计算并保存，换电脑重新激活后接着原来的进度。</li>
          </ul>
        </details>
      ) : null}

      {/* 激活码 */}
      {codeTip ? (
        <div className="pet-modal-mask" onClick={() => setCodeTip(null)}>
          <div className="pet-modal" onClick={(e) => e.stopPropagation()}>
            <h2 className="pet-modal-title">{codeTip.pet.name} 的激活码</h2>
            {Number(codeTip.license.status) === 0 ? (
              <p className="placeholder" style={{ marginTop: 0, color: '#d4380d' }}>
                这个激活码已被停用，无法再用于激活新电脑；已激活的电脑也会停止工作。如有疑问请联系卖家。
              </p>
            ) : (
              <p className="placeholder" style={{ marginTop: 0 }}>
                在新电脑安装客户端后，把下面的码粘贴到激活框即可。同一个码最多绑定{' '}
                {codeTip.license.maxDevices} 台电脑。
              </p>
            )}
            <div className="pet-code">{codeTip.license.code}</div>
            <div className="pet-modal-actions">
              {Number(codeTip.license.status) === 0 ? null : (
                <button type="button" className="btn btn-primary" onClick={() => copyCode(codeTip.license.code)}>
                  复制激活码
                </button>
              )}
              <button type="button" className="btn" onClick={() => setCodeTip(null)}>
                关闭
              </button>
            </div>
          </div>
        </div>
      ) : null}

      {/* 已绑定电脑 */}
      {devicePet ? (
        <div className="pet-modal-mask" onClick={() => setDevicePet(null)}>
          <div className="pet-modal" onClick={(e) => e.stopPropagation()}>
            <h2 className="pet-modal-title">{devicePet.name} 的已绑电脑</h2>
            {deviceLoading ? (
              <p className="placeholder">加载中…</p>
            ) : devices.length ? (
              <div className="pet-device-list">
                {devices.map((d) => (
                  <div key={d.id} className="pet-device-row">
                    <div>
                      <strong>{d.deviceName || '未命名电脑'}</strong>
                      <div className="pet-device-meta">
                        {String(d.deviceId).slice(0, 18)}… · 最近活跃 {d.lastSeenTime || '—'}
                      </div>
                    </div>
                    {Number(d.status) === 1 ? (
                      <button type="button" className="btn pet-danger" onClick={() => revokeDevice(d)}>
                        解绑
                      </button>
                    ) : (
                      <span className="pet-device-off">已解绑</span>
                    )}
                  </div>
                ))}
              </div>
            ) : (
              <p className="placeholder">还没有电脑激活过这个宠物。</p>
            )}
            <div className="pet-modal-actions">
              <button type="button" className="btn" onClick={() => setDevicePet(null)}>
                关闭
              </button>
            </div>
          </div>
        </div>
      ) : null}

      {/* 成长日志 */}
      {logPet ? (
        <div className="pet-modal-mask" onClick={() => setLogPet(null)}>
          <div className="pet-modal" onClick={(e) => e.stopPropagation()}>
            <h2 className="pet-modal-title">{logPet.name} 的成长日志</h2>
            {logLoading ? (
              <p className="placeholder">加载中…</p>
            ) : logs.length ? (
              <div className="pet-log-list">
                {logs.map((row) => (
                  <div key={row.id} className="pet-log-row">
                    <div>
                      <strong>{ACTION_LABEL[row.action] || row.action}</strong>
                      <span className="pet-log-detail">{row.detail}</span>
                    </div>
                    <div className="pet-log-meta">
                      {Number(row.expDelta) ? <span className="pet-log-exp">+{row.expDelta}</span> : null}
                      <span>{String(row.createTime).slice(0, 16)}</span>
                    </div>
                  </div>
                ))}
              </div>
            ) : (
              <p className="placeholder">还没有成长记录。</p>
            )}
            {logTotal > 10 ? (
              <div className="points-pagination">
                <button
                  type="button"
                  disabled={logPage <= 1 || logLoading}
                  onClick={() => openLogs(logPet, logPage - 1)}
                >
                  上一页
                </button>
                <span>
                  第 {logPage} / {totalPages} 页
                </span>
                <button
                  type="button"
                  disabled={logPage >= totalPages || logLoading}
                  onClick={() => openLogs(logPet, logPage + 1)}
                >
                  下一页
                </button>
              </div>
            ) : null}
            <div className="pet-modal-actions">
              <button type="button" className="btn" onClick={() => setLogPet(null)}>
                关闭
              </button>
            </div>
          </div>
        </div>
      ) : null}

      {/* 改名 */}
      {renaming ? (
        <div className="pet-modal-mask" onClick={() => setRenaming(null)}>
          <div className="pet-modal" onClick={(e) => e.stopPropagation()}>
            <h2 className="pet-modal-title">给宠物改名</h2>
            <label className="auth-field">
              <input
                value={renameValue}
                maxLength={20}
                onChange={(e) => setRenameValue(e.target.value)}
                placeholder="1-20 个字"
                autoFocus
              />
            </label>
            <div className="pet-modal-actions">
              <button
                type="button"
                className="btn btn-primary"
                onClick={submitRename}
                disabled={!renameValue.trim()}
              >
                保存
              </button>
              <button type="button" className="btn" onClick={() => setRenaming(null)}>
                取消
              </button>
            </div>
          </div>
        </div>
      ) : null}
    </div>
  );
}
