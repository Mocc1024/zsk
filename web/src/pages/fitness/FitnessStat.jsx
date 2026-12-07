import { useCallback, useEffect, useMemo, useState } from 'react';
import { Button, Card, Col, Row, Segmented, Statistic, Table, Typography } from 'antd';
import { ExportOutlined } from '@ant-design/icons';
import { fitnessStatApi, fitnessStoreApi, exportTaskApi } from '../../api';
import { useAuth } from '../../store/AuthContext';
import { runExport } from '../../utils/export';

const money = (v) => `¥ ${Number(v || 0).toLocaleString('zh-CN', { minimumFractionDigits: 2, maximumFractionDigits: 2 })}`;

const GROUP_TONE = { header: '#fafafa', title: '#262626' };
const CARD_TONE = { ...GROUP_TONE, underline: '#c9a45c' };
const COACH_TONE = { ...GROUP_TONE, underline: '#8c9ba5' };

/** 全民健身 - 统计管理：按门店展示业绩与课时、人数 */
export default function FitnessStat() {
  const { hasPermission } = useAuth();
  const [list, setList] = useState([]);
  const [loading, setLoading] = useState(false);
  const [view, setView] = useState('all'); // all | card | coach | lessons

  const fetchList = useCallback(async () => {
    setLoading(true);
    try {
      const res = await fitnessStatApi.list();
      setList(res.data.list || []);
    } catch (err) {
      // 错误提示已由请求拦截器统一处理
    } finally {
      setLoading(false);
    }
  }, []);

  useEffect(() => { fetchList(); }, [fetchList]);

  const handleExportStores = () => runExport(
    () => exportTaskApi.create({ type: 'fitness_store_list', params: {}, filename: '门店列表.csv' }),
    '门店列表.csv',
  ).catch(() => {});

  const totals = list.reduce(
    (acc, r) => {
      const p = r.performance || {};
      const card = p.card || {};
      const coach = p.coach || {};
      acc.cardTotal += Number(card.total || 0);
      acc.cardYear += Number(card.year || 0);
      acc.cardMonth += Number(card.month || 0);
      acc.cardToday += Number(card.today || 0);
      acc.coachTotal += Number(coach.total || 0);
      acc.coachYear += Number(coach.year || 0);
      acc.coachMonth += Number(coach.month || 0);
      acc.coachToday += Number(coach.today || 0);
      acc.done += Number(r.lesson_done || 0);
      acc.pending += Number(r.lesson_pending || 0);
      acc.member += Number(r.member_count || 0);
      acc.coachCount += Number(r.coach_count || 0);
      acc.enterprise += Number(r.enterprise_count || 0);
      return acc;
    },
    {
      cardTotal: 0, cardYear: 0, cardMonth: 0, cardToday: 0,
      coachTotal: 0, coachYear: 0, coachMonth: 0, coachToday: 0,
      done: 0, pending: 0, member: 0, coachCount: 0, enterprise: 0,
    }
  );

  const perfColumns = (type, tone, divider = false) => {
    const base = [
      {
        title: '总业绩', dataIndex: ['performance', type, 'total'], width: 120, align: 'right',
        render: (v) => money(v),
        sorter: (a, b) => Number(a.performance?.[type]?.total || 0) - Number(b.performance?.[type]?.total || 0),
      },
      { title: '今年业绩', dataIndex: ['performance', type, 'year'], width: 120, align: 'right', render: (v) => money(v) },
      { title: '本月业绩', dataIndex: ['performance', type, 'month'], width: 120, align: 'right', render: (v) => money(v) },
      { title: '今日业绩', dataIndex: ['performance', type, 'today'], width: 120, align: 'right', render: (v) => money(v) },
    ];
    const border = divider ? '1px solid #e0e0e0' : undefined;
    return base.map((col, idx) => ({
      ...col,
      onHeaderCell: () => ({
        style: {
          background: tone.header,
          color: tone.title,
          ...(idx === 0 && border ? { borderLeft: border } : {}),
        },
      }),
      onCell: () => ({ style: idx === 0 && border ? { borderLeft: border } : {} }),
    }));
  };

  const groupColumn = (title, children, tone, divider = false) => ({
    title,
    children,
    onHeaderCell: () => ({
      style: {
        background: tone.header,
        color: tone.title,
        textAlign: 'center',
        boxShadow: `inset 0 -2px 0 ${tone.underline}`,
        ...(divider ? { borderLeft: '1px solid #e0e0e0' } : {}),
      },
    }),
  });

  const columns = useMemo(() => {
    const storeColumn = { title: '门店', dataIndex: 'store_name', width: 140, fixed: 'left' };
    const cardGroup = groupColumn('会员卡业绩', perfColumns('card', CARD_TONE), CARD_TONE);
    const coachGroup = groupColumn('教练绩效业绩', perfColumns('coach', COACH_TONE, true), COACH_TONE, true);
    const otherColumns = [
      { title: '已上课时', dataIndex: 'lesson_done', width: 110, align: 'right' },
      { title: '待上课时', dataIndex: 'lesson_pending', width: 110, align: 'right' },
      { title: '会员数', dataIndex: 'member_count', width: 100, align: 'right' },
      { title: '教练数', dataIndex: 'coach_count', width: 100, align: 'right' },
      { title: '企业数', dataIndex: 'enterprise_count', width: 100, align: 'right' },
    ];
    const groups = {
      all: [storeColumn, cardGroup, coachGroup, ...otherColumns],
      card: [storeColumn, cardGroup],
      coach: [storeColumn, coachGroup],
      lessons: [storeColumn, ...otherColumns],
    };
    return groups[view] || groups.all;
  }, [view]);

  const leafColumns = columns.flatMap((col) => col.children || [col]);
  const summaryMap = {
    store_name: <strong>合计</strong>,
    'performance.card.total': <strong>{money(totals.cardTotal)}</strong>,
    'performance.card.year': money(totals.cardYear),
    'performance.card.month': money(totals.cardMonth),
    'performance.card.today': money(totals.cardToday),
    'performance.coach.total': <strong>{money(totals.coachTotal)}</strong>,
    'performance.coach.year': money(totals.coachYear),
    'performance.coach.month': money(totals.coachMonth),
    'performance.coach.today': money(totals.coachToday),
    lesson_done: totals.done,
    lesson_pending: totals.pending,
    member_count: totals.member,
    coach_count: totals.coachCount,
    enterprise_count: totals.enterprise,
  };

  return (
    <div>
      <div style={{ display: 'flex', justifyContent: 'space-between', marginBottom: 16 }}>
        <Typography.Title level={4} style={{ margin: 0 }}>统计管理</Typography.Title>
        {hasPermission('fitness.store.list') && (
          <Button icon={<ExportOutlined />} onClick={handleExportStores}>导出Excel</Button>
        )}
      </div>

      <Row gutter={[16, 16]} style={{ marginBottom: 16 }}>
        <Col xs={24} sm={12} md={6}><Card bordered={false}><Statistic title="会员卡总业绩" value={totals.cardTotal} precision={2} prefix="¥" /></Card></Col>
        <Col xs={24} sm={12} md={6}><Card bordered={false}><Statistic title="会员卡今年业绩" value={totals.cardYear} precision={2} prefix="¥" /></Card></Col>
        <Col xs={24} sm={12} md={6}><Card bordered={false}><Statistic title="会员卡本月业绩" value={totals.cardMonth} precision={2} prefix="¥" /></Card></Col>
        <Col xs={24} sm={12} md={6}><Card bordered={false}><Statistic title="会员卡今日业绩" value={totals.cardToday} precision={2} prefix="¥" /></Card></Col>
        <Col xs={24} sm={12} md={6}><Card bordered={false}><Statistic title="教练绩效总业绩" value={totals.coachTotal} precision={2} prefix="¥" /></Card></Col>
        <Col xs={24} sm={12} md={6}><Card bordered={false}><Statistic title="教练绩效今年业绩" value={totals.coachYear} precision={2} prefix="¥" /></Card></Col>
        <Col xs={24} sm={12} md={6}><Card bordered={false}><Statistic title="教练绩效本月业绩" value={totals.coachMonth} precision={2} prefix="¥" /></Card></Col>
        <Col xs={24} sm={12} md={6}><Card bordered={false}><Statistic title="教练绩效今日业绩" value={totals.coachToday} precision={2} prefix="¥" /></Card></Col>
        <Col xs={24} sm={12} md={6}><Card bordered={false}><Statistic title="已上课时" value={totals.done} suffix="次" /></Card></Col>
        <Col xs={24} sm={12} md={6}><Card bordered={false}><Statistic title="待上课时" value={totals.pending} suffix="次" /></Card></Col>
        <Col xs={24} sm={8} md={4}><Card bordered={false}><Statistic title="会员数" value={totals.member} /></Card></Col>
        <Col xs={24} sm={8} md={4}><Card bordered={false}><Statistic title="教练数（在职）" value={totals.coachCount} /></Card></Col>
        <Col xs={24} sm={8} md={4}><Card bordered={false}><Statistic title="企业数" value={totals.enterprise} /></Card></Col>
      </Row>

      <Card bordered={false}>
        <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginBottom: 12 }}>
          <Typography.Text type="secondary">按维度查看表格数据</Typography.Text>
          <Segmented
            value={view}
            onChange={setView}
            options={[
              { label: '全部数据', value: 'all' },
              { label: '会员卡业绩', value: 'card' },
              { label: '教练绩效', value: 'coach' },
              { label: '课时与人数', value: 'lessons' },
            ]}
          />
        </div>
        <Table
          rowKey="store_id"
          loading={loading}
          dataSource={list}
          columns={columns}
          scroll={{ x: 'max-content' }}
          pagination={false}
          summary={() => (
            <Table.Summary fixed>
              <Table.Summary.Row>
                {leafColumns.map((col, index) => {
                  const key = Array.isArray(col.dataIndex) ? col.dataIndex.join('.') : col.dataIndex;
                  return (
                    <Table.Summary.Cell key={key || index} index={index} align={col.align}>
                      {summaryMap[key] ?? null}
                    </Table.Summary.Cell>
                  );
                })}
              </Table.Summary.Row>
            </Table.Summary>
          )}
        />
      </Card>
    </div>
  );
}
