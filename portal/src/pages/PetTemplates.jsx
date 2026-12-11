import { useEffect, useState } from 'react';
import { Link, useNavigate } from 'react-router-dom';
import { ArrowRight, ArrowUpRight, Gift, PawPrint, ShieldCheck, ShoppingBag, Sparkles } from 'lucide-react';
import { petTemplateApi } from '../api';
import { useUserAuth } from '../store/UserAuthContext';

const STEPS = [
  { icon: PawPrint, title: '挑一只喜欢的', desc: '点开卡片，看看它的故事' },
  { icon: ShoppingBag, title: '联系卖家下单', desc: '把桌宠开通到你的账号' },
  { icon: ShieldCheck, title: '到我的桌宠', desc: '查看激活码与已绑电脑' },
];

/**
 * 桌宠集合（展示页）
 *
 * 只展示目前在售的桌宠，不提供安装包下载：购买后由卖家把桌宠开通到账号，
 * 并单独提供对应版本的安装包与激活码。卡片点击后进后台绑定的内容详情页。
 */
export default function PetTemplates() {
  const { isLogin } = useUserAuth();
  const navigate = useNavigate();
  const [list, setList] = useState([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState('');

  useEffect(() => {
    let alive = true;
    petTemplateApi
      .list()
      .then((res) => {
        if (!alive) return;
        setList(res.data?.list || []);
        setError('');
      })
      .catch((e) => {
        if (!alive) return;
        setError(e.message || '桌宠列表加载失败，请稍后重试');
      })
      .finally(() => {
        if (alive) setLoading(false);
      });
    return () => {
      alive = false;
    };
  }, []);

  const openDetail = (item) => {
    if (item.content_url) navigate(item.content_url);
  };

  return (
    <div className="pet-tpl-page">
      <div className="breadcrumb">
        <Link to="/">首页</Link>
        <span>/</span>
        <span>桌宠集合</span>
      </div>

      <section className="pet-hero">
        <div className="pet-hero-copy">
          <span className="pet-hero-kicker">
            <Sparkles size={14} /> 桌宠集合 · 正在上架
          </span>
          <h1 className="pet-hero-title">
            把一只小可爱，<br />
            <em>养</em>在你的桌面上
          </h1>
          <p className="pet-hero-desc">
            会眨眼、会长大，成长进度跟着账号走。挑一只喜欢的桌宠，点开卡片看看它的故事。
          </p>
          <div className="pet-hero-tags">
            <span><PawPrint size={14} /> 桌面陪伴</span>
            <span><ShieldCheck size={14} /> 成长云同步</span>
          </div>
        </div>
        <div className="pet-hero-art" aria-hidden="true">
          <span className="pet-hero-ring pet-hero-ring-1" />
          <span className="pet-hero-ring pet-hero-ring-2" />
          <span className="pet-hero-glow" />
          <PawPrint className="pet-hero-paw" size={104} strokeWidth={1.3} />
          <span className="pet-hero-star pet-hero-star-1">✦</span>
          <span className="pet-hero-star pet-hero-star-2">✦</span>
          <span className="pet-hero-star pet-hero-star-3">✦</span>
        </div>
      </section>

      <div className="pet-flow">
        {STEPS.map((step, index) => {
          const Icon = step.icon;
          return (
            <div className="pet-flow-item" key={step.title}>
              <span className="pet-flow-icon"><Icon size={18} /></span>
              <div className="pet-flow-copy">
                <span className="pet-flow-index">0{index + 1}</span>
                <b>{step.title}</b>
                <small>{step.desc}</small>
              </div>
              {index < STEPS.length - 1 ? <ArrowRight className="pet-flow-arrow" size={16} /> : null}
            </div>
          );
        })}
      </div>

      <div className="pet-section-head">
        <div>
          <h2>正在上架</h2>
          <p>点击卡片查看桌宠介绍与详细说明</p>
        </div>
        {!loading && !error ? <span className="pet-count">{list.length} 只</span> : null}
      </div>

      {error ? (
        <div className="pet-empty">
          <PawPrint size={30} />
          <h3>没能加载到桌宠</h3>
          <p>{error}</p>
        </div>
      ) : loading ? (
        <div className="pet-tpl-grid">
          {[0, 1, 2].map((i) => (
            <div className="pet-tpl-card pet-tpl-skeleton" key={i}>
              <div className="pet-tpl-cover-skeleton" />
              <div className="pet-tpl-skeleton-lines"><i /><i /><i /></div>
            </div>
          ))}
        </div>
      ) : list.length === 0 ? (
        <div className="pet-empty">
          <PawPrint size={30} />
          <h3>暂时还没有上架的桌宠</h3>
          <p>过一阵再来看看吧，或者先去「我的桌宠」看看已有的伙伴。</p>
          <Link className="btn" to={isLogin ? '/pets' : '/login'}>去我的桌宠</Link>
        </div>
      ) : (
        <div className="pet-tpl-grid">
          {list.map((item) => (
            <article
              className={`pet-tpl-card${item.content_url ? ' is-link' : ''}`}
              key={item.id}
              role={item.content_url ? 'link' : undefined}
              tabIndex={item.content_url ? 0 : undefined}
              aria-label={item.content_url ? `查看 ${item.name} 的介绍` : undefined}
              onClick={() => openDetail(item)}
              onKeyDown={(event) => {
                if (!item.content_url) return;
                if (event.key === 'Enter' || event.key === ' ') {
                  event.preventDefault();
                  openDetail(item);
                }
              }}
            >
              <div className="pet-tpl-cover">
                {item.content_cover ? (
                  <img src={item.content_cover} alt={item.content_title || item.name} loading="lazy" />
                ) : (
                  <div className="pet-tpl-cover-art">
                    <span className="pet-tpl-cover-orbit" />
                    <PawPrint size={54} strokeWidth={1.3} />
                  </div>
                )}
                <span className="pet-tpl-cover-shade" />
                {item.version ? <span className="pet-tpl-version">v{item.version}</span> : null}
                {item.content_url ? (
                  <span className="pet-tpl-view">查看详情 <ArrowUpRight size={14} /></span>
                ) : null}
              </div>

              <div className="pet-tpl-body">
                <div className="pet-tpl-title-row">
                  <h3 className="pet-tpl-title">{item.name}</h3>
                  <span className="pet-tpl-live"><i />已上架</span>
                </div>
                <div className="pet-tpl-meta">{item.pet_type || '桌宠'} · No.{item.id}</div>
                <p className="pet-tpl-desc">
                  {item.description || item.content_summary || '这只桌宠还没有一句话介绍，点开看看详细内容吧。'}
                </p>
                {item.content_title ? (
                  <div className="pet-tpl-topic">
                    <span>关联内容</span>
                    <span className="pet-tpl-topic-title">{item.content_title}</span>
                  </div>
                ) : null}
                <div className="pet-tpl-actions" onClick={(event) => event.stopPropagation()}>
                  {item.content_url ? (
                    <Link className="btn btn-primary" to={item.content_url}>
                      查看介绍 <ArrowUpRight size={14} />
                    </Link>
                  ) : null}
                  <Link
                    className={`btn${item.content_url ? '' : ' btn-primary'}`}
                    to={isLogin ? '/pets' : '/login'}
                  >
                    <Gift size={14} /> {isLogin ? '我的桌宠' : '登录查看'}
                  </Link>
                </div>
              </div>
            </article>
          ))}
        </div>
      )}

      <p className="pet-tpl-tip">
        本页只展示桌宠信息，不提供安装包下载。安装包和激活码由卖家在开通后单独提供，
        一个激活码只能用于对应版本的安装包；换电脑时可在「我的桌宠」自助查看激活码。
      </p>
    </div>
  );
}
