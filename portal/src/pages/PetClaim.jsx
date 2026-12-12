import { Fragment, useCallback, useEffect, useState } from 'react';
import { Link, useParams } from 'react-router-dom';
import { petClaimApi } from '../api';

/** 复制文本：优先 Clipboard API，失败退回 execCommand */
const copy = async (text) => {
  if (!text) return false;
  try {
    if (navigator.clipboard?.writeText) {
      await navigator.clipboard.writeText(text);
      return true;
    }
  } catch (e) {
    // 落到下面的兜底方案
  }
  try {
    const ta = document.createElement('textarea');
    ta.value = text;
    ta.style.position = 'fixed';
    ta.style.opacity = '0';
    document.body.appendChild(ta);
    ta.select();
    document.execCommand('copy');
    document.body.removeChild(ta);
    return true;
  } catch (e) {
    return false;
  }
};

/** 一行「标签 + 值 + 复制」，激活码/账号这类要能一键复制 */
function Field({ label, value, mono = false, copyable = true, hint = '', onCopied }) {
  return (
    <div className="claim-field">
      <span className="claim-field-label">{label}</span>
      <span className={`claim-field-value${mono ? ' is-mono' : ''}`}>{value || '-'}</span>
      {copyable && value ? (
        <button
          type="button"
          className="claim-copy"
          onClick={async () => {
            const ok = await copy(value);
            onCopied?.(ok ? `已复制${label}` : '复制失败，请手动选中');
          }}
        >
          复制
        </button>
      ) : null}
      {hint ? <span className="claim-field-hint">{hint}</span> : null}
    </div>
  );
}

/** 归一化网盘地址：优先 downloads 列表，兼容只有 download_url 的旧接口 */
const downloadRows = (items, fallback = '') => {
  const list = (Array.isArray(items) ? items : []).filter((item) => item?.url);
  if (list.length) return list;
  return fallback ? [{ name: '下载地址', url: fallback, code: '' }] : [];
};

/**
 * 网盘下载地址列表
 *
 * 安装包放在阿里云盘/百度网盘，本站只展示地址与提取码，买家复制后自行下载，
 * 不再走本服务器的下载接口（省带宽）。配置项见 config/pet_claim.php。
 */
function DownloadFields({ items = [], fallback = '', flash }) {
  const rows = downloadRows(items, fallback);

  if (!rows.length) {
    return <Field label="程序下载" value="暂未提供，请联系卖家获取安装包" copyable={false} />;
  }

  return rows.map((item) => (
    <Fragment key={item.url}>
      <Field
        label={item.name}
        value={item.url}
        onCopied={flash}
        hint={item.code ? '复制链接到电脑浏览器打开，再输入下方提取码' : '复制链接到电脑浏览器打开下载安装包'}
      />
      {item.code ? <Field label="提取码" value={item.code} mono onCopied={flash} /> : null}
    </Fragment>
  ));
}

/**
 * 闲鱼领取页
 *
 * 买家在闲鱼付款后收到 /claim/<token> 链接，这里把「建号 + 建宠物 + 发激活码」
 * 一次做完，并把要保存的东西集中展示：激活码、账号、密码、登录地址、安装包下载地址。
 * 安装包走阿里云盘等外部网盘，本站只展示地址，不消耗服务器带宽。
 *
 * 查看规则：链接一次性、有有效期、token 128 位随机；token 本身就是查看凭证。
 * 已领取后，任何拿到这条链接的人都可以直接查看领取结果，不再限制领取时的浏览器。
 */
export default function PetClaim() {
  const { token = '' } = useParams();

  const [loading, setLoading] = useState(true);
  const [claim, setClaim] = useState(null);
  const [result, setResult] = useState(null);
  const [error, setError] = useState('');
  const [tips, setTips] = useState('');
  const [submitting, setSubmitting] = useState(false);

  const flash = (text) => {
    setTips(text);
    window.setTimeout(() => setTips(''), 2500);
  };

  const loadClaimedResult = useCallback(async () => {
    const viewed = await petClaimApi.view(token);
    setResult(viewed.data);
    setClaim((prev) => ({ ...(prev || {}), status: 'claimed' }));
  }, [token]);

  const loadInfo = useCallback(async () => {
    const res = await petClaimApi.info(token);
    const data = res.data.claim;
    setClaim(data);

    // 已领取：任何持有 token 的人都可以直接读取领取结果
    if (data.status === 'claimed') {
      try {
        await loadClaimedResult();
      } catch (e) {
        setError('领取信息读取失败，请稍后重试');
      }
    }

    return data;
  }, [token, loadClaimedResult]);

  useEffect(() => {
    let alive = true;
    setLoading(true);
    loadInfo()
      .catch((e) => alive && setError(e.message || '链接无法打开，请检查是否复制完整'))
      .finally(() => alive && setLoading(false));
    return () => {
      alive = false;
    };
  }, [loadInfo]);

  const handleClaim = async () => {
    setSubmitting(true);
    setError('');
    try {
      const res = await petClaimApi.claim(token);
      setResult(res.data);
      setClaim((prev) => ({ ...(prev || {}), status: 'claimed' }));
      window.scrollTo({ top: 0, behavior: 'smooth' });
    } catch (e) {
      // 链接已被领取：不再显示拦截页，直接读取并展示领取结果
      if (Number(e.code) === 409) {
        try {
          await loadClaimedResult();
          setError('');
          window.scrollTo({ top: 0, behavior: 'smooth' });
          return;
        } catch (viewError) {
          setError(viewError.message || '领取信息读取失败，请稍后重试');
        }
      }
      setError(e.message || '领取失败，请稍后重试');
      loadInfo().catch(() => {});
    } finally {
      setSubmitting(false);
    }
  };

  if (loading) {
    return (
      <div className="container claim-wrap">
        <div className="card placeholder">正在打开领取链接…</div>
      </div>
    );
  }

  if (!claim) {
    return (
      <div className="container claim-wrap">
        <div className="card claim-blocked">
          <h2>链接无法打开</h2>
          <p>{error || '链接无效或已被删除，请回到闲鱼联系卖家重新获取。'}</p>
          <Link className="btn btn-primary" to="/">
            返回首页
          </Link>
        </div>
      </div>
    );
  }

  // 领取成功 / 复看：展示要保存的信息
  if (result) {
    return (
      <div className="container claim-wrap">
        <div className="card claim-card">
          <div className="claim-hero">
            <span className="tag-chip">领取成功</span>
            <h1>你的「{result.pet_name}」已经建好啦</h1>
            <p>下面的信息请立刻截图或复制保存，尤其是激活码和密码。登录密码只在本次领取显示，刷新或再次打开后不再展示；忘记密码请联系卖家重置。</p>
          </div>

          <div className="claim-groups">
            <section className="claim-group is-primary">
              <h2 className="claim-group-title">
                激活信息<span>保存这三样，装好桌宠就能用</span>
              </h2>
              <div className="claim-fields">
                <Field
                  label="激活码"
                  value={result.code}
                  mono
                  onCopied={flash}
                  hint="打开桌宠客户端，粘贴这串激活码即可激活"
                />
                <DownloadFields items={result.downloads} fallback={result.download_url} flash={flash} />
                <Field label="可激活设备数" value={`${result.max_devices} 台`} copyable={false} />
              </div>
            </section>

            <section className="claim-group is-secondary">
              <h2 className="claim-group-title">
                账号信息<span>登录网站、换电脑时取回激活码用</span>
              </h2>
              <div className="claim-fields">
                <Field label="登录地址" value={result.login_url} copyable onCopied={flash} />
                <Field label="登录账号" value={result.account} mono onCopied={flash} />
                {result.password && !result.password_hidden ? (
                  <Field
                    label="登录密码"
                    value={result.password}
                    mono
                    copyable
                    onCopied={flash}
                    hint="登录网站后可自行修改，请立刻保存；忘记密码请联系卖家重置"
                  />
                ) : (
                  <Field
                    label="登录密码"
                    value="仅首次领取时显示"
                    copyable={false}
                    hint="忘记密码请联系卖家重置"
                  />
                )}
              </div>
            </section>
          </div>

          <div className="claim-actions">
            {downloadRows(result.downloads, result.download_url).map((item, index) => (
              <a
                key={item.url}
                className={`btn${index === 0 ? ' btn-primary' : ''}`}
                href={item.url}
                target="_blank"
                rel="noreferrer"
              >
                打开{item.name}
              </a>
            ))}
            <Link className="btn" to="/pets">
              登录后查看桌宠
            </Link>
            <button type="button" className="btn" onClick={() => copy(result.code).then((ok) => flash(ok ? '激活码已复制' : '复制失败'))}>
              复制激活码
            </button>
          </div>

          <ol className="claim-steps">
            <li>用电脑浏览器打开上面的网盘地址（阿里云盘 / 百度网盘），下载并安装桌宠（Windows）；百度网盘需输入提取码。</li>
            <li>打开桌宠，把上面的激活码粘进去，点激活。</li>
            <li>激活成功后桌宠就会出现在桌面右下角，可以喂食、喝水、抚摸。</li>
            <li>想换电脑时，用上面的账号登录网站「我的桌宠」，取回激活码。</li>
          </ol>

          <p className="claim-note">
            建议把本页加入收藏，任何拿到这条领取链接的人都可以重新打开查看这些信息，请妥善保管链接。
          </p>

          {tips ? <div className="claim-tip">{tips}</div> : null}
        </div>
      </div>
    );
  }

  // 已领取但暂时没读到结果：只可能是读取失败，不再显示“已领取拦截页”
  if (claim.status === 'claimed') {
    return (
      <div className="container claim-wrap">
        <div className="card claim-blocked">
          <h2>领取信息读取失败</h2>
          <p>{error || '链接有效，请稍后重试，仍可通过这条链接查看领取信息。'}</p>
          <button
            type="button"
            className="btn btn-primary"
            onClick={() => {
              setError('');
              loadInfo().catch(() => {});
            }}
          >
            重新读取信息
          </button>
        </div>
      </div>
    );
  }

  if (claim.status === 'void' || claim.status === 'expired') {
    return (
      <div className="container claim-wrap">
        <div className="card claim-blocked">
          <h2>{claim.status === 'expired' ? '链接已过期' : '链接已作废'}</h2>
          <p>请回到闲鱼联系卖家，让卖家重新发一条领取链接。</p>
          <Link className="btn" to="/">
            返回首页
          </Link>
        </div>
      </div>
    );
  }

  // 待领取
  return (
    <div className="container claim-wrap">
      <div className="card claim-card">
        <div className="claim-hero">
          <span className="tag-chip">闲鱼订单专属链接</span>
          <h1>领取你的「{claim.pet_name}」</h1>
          <p>点下面的按钮，会自动为你创建账号、生成桌宠并发放激活码，全程不用注册。</p>
        </div>

        <div className="claim-fields">
          <Field label="桌宠模板" value={claim.template_name} copyable={false} />
          <Field label="宠物名字" value={claim.pet_name} copyable={false} />
          <Field label="可激活设备数" value={`${claim.max_devices} 台`} copyable={false} />
          <Field label="领取截止" value={claim.expire_time || '长期有效'} copyable={false} />
          <DownloadFields items={claim.downloads} fallback={claim.download_url} flash={flash} />
        </div>

        {error ? <div className="claim-error">{error}</div> : null}

        <div className="claim-actions">
          <button type="button" className="btn btn-primary" disabled={submitting} onClick={handleClaim}>
            {submitting ? '正在创建…' : '确认领取'}
          </button>
        </div>

        <p className="claim-note">
          链接只能领取一次，领取后立即生成账号与激活码，请当场保存。
          账号、激活码与这个模板绑定，只能用于对应模板的安装包。
        </p>

        {tips ? <div className="claim-tip">{tips}</div> : null}
      </div>
    </div>
  );
}
