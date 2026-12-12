import { useCallback, useEffect, useState } from 'react';
import {
  Alert,
  Button,
  Card,
  Descriptions,
  Form,
  Input,
  InputNumber,
  Modal,
  Select,
  Space,
  Statistic,
  Table,
  Tag,
  Tooltip,
  Typography,
  message,
} from 'antd';
import { CopyOutlined, DownloadOutlined, FileExcelOutlined, PlusOutlined } from '@ant-design/icons';
import { Link } from 'react-router-dom';
import { exportTaskApi, petClaimApi } from '../api';
import { runExport } from '../utils/export';
import { useAuth } from '../store/AuthContext';

/** 领取链接状态：0 待领取 / 1 已领取 / 2 已作废（过期由后端折算成文案） */
const STATUS_OPTIONS = [
  { label: '待领取', value: 0 },
  { label: '已领取', value: 1 },
  { label: '已作废', value: 2 },
];

const statusColor = (text) => {
  if (text === '已领取') return 'green';
  if (text === '已过期') return 'orange';
  if (text === '已作废') return 'default';
  return 'blue';
};

const copyText = async (text, tip = '已复制') => {
  try {
    if (navigator.clipboard?.writeText) {
      await navigator.clipboard.writeText(text);
    } else {
      const ta = document.createElement('textarea');
      ta.value = text;
      ta.style.position = 'fixed';
      ta.style.opacity = '0';
      document.body.appendChild(ta);
      ta.select();
      document.execCommand('copy');
      document.body.removeChild(ta);
    }
    message.success(tip);
  } catch (e) {
    message.error('复制失败，请手动选中复制');
  }
};

const downloadText = (text, filename) => {
  const blob = new Blob([text], { type: 'text/plain;charset=utf-8' });
  const url = URL.createObjectURL(blob);
  const a = document.createElement('a');
  a.href = url;
  a.download = filename;
  document.body.appendChild(a);
  a.click();
  document.body.removeChild(a);
  URL.revokeObjectURL(url);
};

/**
 * 桌宠领取链接（闲鱼发卡）
 *
 * 闲鱼个人卖家没有订单 API，所以不拉订单，反过来预生成：
 * 一批链接当作卡密导入闲鱼的「自动发货 → 卡密」（或阿奇索等工具的卡种库存），
 * 买家付款后平台自动发一条专属链接，点开就建账号、建宠物、发激活码。
 */
export default function PetClaimList() {
  const { hasPermission } = useAuth();

  const [list, setList] = useState([]);
  const [total, setTotal] = useState(0);
  const [page, setPage] = useState(1);
  const [pageSize, setPageSize] = useState(10);
  const [loading, setLoading] = useState(false);
  const [stats, setStats] = useState({ pending: 0, claimed: 0 });

  const [draft, setDraft] = useState({ keyword: '', status: '', batch_no: '' });
  const [query, setQuery] = useState({ keyword: '', status: '', batch_no: '' });

  const [templates, setTemplates] = useState([]);
  const [generateOpen, setGenerateOpen] = useState(false);
  const [generating, setGenerating] = useState(false);
  const [generated, setGenerated] = useState(null);
  const [form] = Form.useForm();

  const [selectedKeys, setSelectedKeys] = useState([]);

  const loadTemplates = useCallback(async () => {
    try {
      const res = await petClaimApi.templates();
      setTemplates(res.data?.list || []);
    } catch (e) {
      // 错误提示由拦截器统一处理
    }
  }, []);

  const loadList = useCallback(async () => {
    setLoading(true);
    try {
      const res = await petClaimApi.list({
        page,
        limit: pageSize,
        keyword: query.keyword.trim() || undefined,
        status: query.status === '' ? undefined : query.status,
        batch_no: query.batch_no.trim() || undefined,
      });
      setList(res.data.list || []);
      setTotal(Number(res.data.total || 0));
      setStats(res.data.stats || { pending: 0, claimed: 0 });
    } catch (e) {
      // 错误提示由拦截器统一处理
    } finally {
      setLoading(false);
    }
  }, [page, pageSize, query]);

  useEffect(() => {
    loadTemplates();
  }, [loadTemplates]);

  useEffect(() => {
    loadList();
  }, [loadList]);

  const openGenerate = () => {
    form.resetFields();
    form.setFieldsValue({
      template_id: templates[0]?.id,
      count: 10,
      pet_name: '圣诞树',
      max_devices: 1,
      expire_hours: 168,
      order_no: '',
      remark: '',
    });
    setGenerateOpen(true);
  };

  const handleGenerate = async () => {
    const values = await form.validateFields();
    setGenerating(true);
    try {
      const res = await petClaimApi.create(values);
      setGenerateOpen(false);
      setGenerated({
        batch_no: res.data.batch_no,
        links: res.data.links || [],
        expire_time: res.data.expire_time,
      });
      message.success(`已生成 ${res.data.count} 条链接`);
      setPage(1);
      loadList();
    } catch (e) {
      // 错误提示由拦截器统一处理
    } finally {
      setGenerating(false);
    }
  };

  const handleExport = () => {
    const payload = selectedKeys.length
      ? { ids: selectedKeys }
      : { ...query, batch_no: query.batch_no.trim() || undefined };

    // 和后台其它导出一致：服务端建分片任务 → 弹窗显示真实进度 →
    // 点「完成」才下载 txt（一行一条链接）。
    return runExport(
      () => exportTaskApi.create({
        type: 'pet_claim_links',
        params: payload,
        filename: '领取链接.txt',
      }),
      '领取链接.txt',
      { successMessage: (res) => `已导出 ${res.total ?? 0} 条链接` },
    ).catch(() => {
      // 错误提示由拦截器统一处理
    });
  };

  /**
   * 导出 Excel（对账用）
   *
   * 与上面的「导出待领取」区分：那个是给闲鱼卡密库导入的纯文本链接，
   * 这个按当前筛选条件（或勾选行）导出完整表格，含已领取记录和激活码。
   */
  const handleExportExcel = () => {
    const payload = selectedKeys.length
      ? { ids: selectedKeys }
      : { ...query, batch_no: query.batch_no.trim() || undefined };
    const filename = `领取链接-${Date.now()}.xlsx`;

    return runExport(
      () => exportTaskApi.create({
        type: 'pet_claim_list',
        params: payload,
        filename,
      }),
      filename,
      { successMessage: (res) => `已导出 ${res.total ?? 0} 条记录` },
    ).catch(() => {
      // 错误提示已由请求拦截器统一处理
    });
  };

  const handleVoid = (ids) =>
    Modal.confirm({
      title: `确认作废 ${ids.length} 条链接？`,
      content: '作废后买家点开只会看到「已作废」，不会建号。已领取的链接不受影响。',
      okText: '确认作废',
      okButtonProps: { danger: true },
      cancelText: '取消',
      onOk: async () => {
        try {
          const res = await petClaimApi.voidLinks(ids);
          message.success(`已作废 ${res.data.count} 条`);
          setSelectedKeys([]);
          loadList();
        } catch (e) {
          // 错误提示由拦截器统一处理
        }
      },
    });

  /** 保存单条链接的第三方订单号（空字符串 = 清空） */
  const saveOrderNo = async (id, next, old) => {
    const value = String(next ?? '').trim();
    if (value === String(old ?? '')) return;
    try {
      await petClaimApi.updateOrderNo(id, value);
      message.success(value === '' ? '已清空第三方订单号' : '第三方订单号已保存');
    } catch (e) {
      // 错误提示由拦截器统一处理
    } finally {
      // 成功失败都重新拉一次：失败时把界面上被改掉的文字还原成数据库里的值
      loadList();
    }
  };

  const columns = [
    { title: 'ID', dataIndex: 'id', width: 64 },
    {
      title: '批次',
      dataIndex: 'batch_no',
      width: 150,
      render: (v) => (
        <Typography.Text copyable={{ tooltips: ['复制批次号', '已复制'] }} style={{ fontSize: 12 }}>
          {v}
        </Typography.Text>
      ),
    },
    {
      // 闲管家自动发卡时写入第三方（闲鱼）订单号，人工批次为空；有权限可直接点铅笔改
      title: '第三方订单号',
      dataIndex: 'order_no',
      width: 200,
      render: (v, row) => {
        const text = v || '';
        const copyable = text ? { text, tooltips: ['复制订单号', '已复制'] } : false;

        if (!hasPermission('pet.claim.edit')) {
          return text ? (
            <Typography.Text copyable={copyable} style={{ fontSize: 12 }}>
              {text}
            </Typography.Text>
          ) : (
            '-'
          );
        }

        return (
          <Typography.Text
            editable={{
              maxLength: 64,
              tooltip: '编辑第三方订单号',
              triggerType: ['icon'],
              onChange: (next) => saveOrderNo(row.id, next, text),
            }}
            copyable={copyable}
            style={{ maxWidth: 180, fontSize: 12 }}
          >
            {text || <span style={{ color: '#bfbfbf' }}>未填写</span>}
          </Typography.Text>
        );
      },
    },
    {
      title: '模板',
      dataIndex: 'template_name',
      width: 140,
      render: (v) => <Tag color="blue">{v || '-'}</Tag>,
    },
    {
      // 生成链接时填的「宠物默认名字」：买家领到后宠物就叫这个名字
      title: '宠物默认名字',
      dataIndex: 'pet_name',
      width: 120,
      render: (v) => v || '-',
    },
    {
      title: '状态',
      dataIndex: 'status_text',
      width: 88,
      render: (v) => <Tag color={statusColor(v)}>{v}</Tag>,
    },
    {
      title: '激活码',
      dataIndex: 'license_code',
      width: 200,
      render: (v, row) =>
        v ? (
          <Space size={2}>
            {Number(row.pet_id) > 0 && hasPermission('pet.list') ? (
              <Tooltip title="到「桌宠管理」定位这一条">
                <Link to={`/pet?keyword=${encodeURIComponent(v)}&focus=${row.pet_id}`}>
                  <Typography.Text code style={{ fontSize: 12 }}>
                    {v}
                  </Typography.Text>
                </Link>
              </Tooltip>
            ) : (
              <Typography.Text code style={{ fontSize: 12 }}>
                {v}
              </Typography.Text>
            )}
            <Tooltip title="复制激活码">
              <Button
                size="small"
                type="text"
                icon={<CopyOutlined />}
                onClick={() => copyText(v, '激活码已复制')}
              />
            </Tooltip>
          </Space>
        ) : (
          '-'
        ),
    },
    {
      title: '账号',
      dataIndex: 'username',
      width: 110,
      render: (v) => v || '-',
    },
    {
      title: '领取链接',
      dataIndex: 'link',
      render: (v, row) => (
        <Space size={4}>
          <Typography.Text ellipsis style={{ maxWidth: 260, fontSize: 12 }}>
            {v}
          </Typography.Text>
          <Button size="small" type="link" icon={<CopyOutlined />} onClick={() => copyText(v, '链接已复制')}>
            复制
          </Button>
          {Number(row.status) === 0 && (
            <Button size="small" type="link" danger onClick={() => handleVoid([row.id])}>
              作废
            </Button>
          )}
        </Space>
      ),
    },
    {
      title: '领取时间',
      dataIndex: 'claim_time',
      width: 160,
      render: (v) => v || '-',
    },
    {
      title: '过期时间',
      dataIndex: 'expire_time',
      width: 160,
      render: (v) => v || '长期有效',
    },
  ];

  return (
    <Card
      title="领取链接"
      extra={
        <Space>
          {hasPermission('pet.claim.export') && (
            <Button icon={<DownloadOutlined />} onClick={handleExport} disabled={!list.length}>
              {selectedKeys.length ? `导出选中（${selectedKeys.length}）` : '导出待领取'}
            </Button>
          )}
          {hasPermission('pet.claim.export') && (
            <Button icon={<FileExcelOutlined />} onClick={handleExportExcel} disabled={!list.length}>
              {selectedKeys.length ? `导出 Excel（${selectedKeys.length}）` : '导出 Excel'}
            </Button>
          )}
          {hasPermission('pet.claim.void') && selectedKeys.length > 0 && (
            <Button danger onClick={() => handleVoid(selectedKeys)}>
              作废选中（{selectedKeys.length}）
            </Button>
          )}
          {hasPermission('pet.claim.create') && (
            <Button type="primary" icon={<PlusOutlined />} onClick={openGenerate}>
              生成链接
            </Button>
          )}
        </Space>
      }
    >
      <Alert
        type="info"
        showIcon
        style={{ marginBottom: 16 }}
        message="闲鱼收款后自动发链接：把导出的链接当卡密导入闲鱼的「自动发货」"
        description="个人卖家没有闲鱼订单接口，所以先批量生成一次性链接，导入闲鱼卖家中心 → 商品 → 交易设置 → 付款后自动发货 → 卡密（或阿奇索等工具的卡种库存）。买家付款后平台自动发一条专属链接，点开即自动建账号、建宠物、发激活码。链接一次性、默认 7 天有效，只有拿到链接的买家能领。"
      />

      <div style={{ display: 'flex', gap: 12, flexWrap: 'wrap', marginBottom: 16 }}>
        <Card
          size="small"
          style={{ flex: '1 1 180px', maxWidth: 260, background: '#e6f4ff', borderColor: '#91caff' }}
        >
          <Statistic
            title={<span style={{ color: '#1d39c4' }}>待领取</span>}
            value={stats.pending}
            suffix="条"
            valueStyle={{ color: '#1677ff', fontSize: 28, fontWeight: 600 }}
          />
        </Card>
        <Card
          size="small"
          style={{ flex: '1 1 180px', maxWidth: 260, background: '#f6ffed', borderColor: '#b7eb8f' }}
        >
          <Statistic
            title={<span style={{ color: '#237804' }}>已领取</span>}
            value={stats.claimed}
            suffix="条"
            valueStyle={{ color: '#52c41a', fontSize: 28, fontWeight: 600 }}
          />
        </Card>
      </div>

      <Space wrap style={{ marginBottom: 16 }}>
        <Input.Search
          allowClear
          placeholder="搜索第三方订单号 / 激活码 / 账号 / 备注"
          style={{ width: 260 }}
          value={draft.keyword}
          onChange={(e) => setDraft({ ...draft, keyword: e.target.value })}
          onSearch={() => {
            setPage(1);
            setQuery({ ...draft });
          }}
        />
        <Input
          allowClear
          placeholder="批次号"
          style={{ width: 180 }}
          value={draft.batch_no}
          onChange={(e) => setDraft({ ...draft, batch_no: e.target.value })}
        />
        <Select
          allowClear
          placeholder="状态"
          style={{ width: 120 }}
          value={draft.status === '' ? undefined : draft.status}
          options={STATUS_OPTIONS}
          onChange={(v) => setDraft({ ...draft, status: v === undefined ? '' : v })}
        />
        <Button
          type="primary"
          onClick={() => {
            setPage(1);
            setQuery({ ...draft });
          }}
        >
          查询
        </Button>
        <Button
          onClick={() => {
            const empty = { keyword: '', status: '', batch_no: '' };
            setDraft(empty);
            setPage(1);
            setQuery(empty);
          }}
        >
          重置
        </Button>
      </Space>

      <Table
        rowKey="id"
        size="small"
        loading={loading}
        columns={columns}
        dataSource={list}
        rowSelection={{
          selectedRowKeys: selectedKeys,
          onChange: setSelectedKeys,
          getCheckboxProps: (row) => ({ disabled: Number(row.status) !== 0 }),
        }}
        pagination={{
          current: page,
          pageSize,
          total,
          showSizeChanger: true,
          showTotal: (t) => `共 ${t} 条链接`,
          onChange: (p, s) => {
            setPage(p);
            setPageSize(s);
          },
        }}
      />

      <Modal
        open={generateOpen}
        title="生成领取链接"
        onCancel={() => setGenerateOpen(false)}
        onOk={handleGenerate}
        confirmLoading={generating}
        okText="生成"
        cancelText="取消"
        destroyOnClose
      >
        <Form form={form} layout="vertical" preserve={false}>
          <Form.Item
            name="template_id"
            label="桌宠模板"
            rules={[{ required: true, message: '请选择模板' }]}
            extra="链接里会带上这个模板，买家领取后只能激活该模板的安装包"
          >
            <Select
              options={templates.map((t) => ({
                label: `${t.name}（${t.template_key}）`,
                value: t.id,
              }))}
            />
          </Form.Item>
          <div
            style={{
              display: 'grid',
              gridTemplateColumns: 'repeat(3, minmax(0, 1fr))',
              gap: 16,
              marginBottom: 16,
            }}
          >
            <Form.Item
              name="count"
              label="生成数量"
              rules={[{ required: true }]}
              style={{ marginBottom: 0, minWidth: 0 }}
            >
              <InputNumber min={1} max={200} style={{ width: '100%' }} />
            </Form.Item>
            <Form.Item name="max_devices" label="可激活设备数" style={{ marginBottom: 0, minWidth: 0 }}>
              <InputNumber min={1} max={20} style={{ width: '100%' }} />
            </Form.Item>
            <Form.Item
              name="expire_hours"
              label="有效期（小时）"
              style={{ marginBottom: 0, minWidth: 0 }}
              extra="0 = 长期有效"
            >
              <InputNumber min={0} max={8760} style={{ width: '100%' }} />
            </Form.Item>
          </div>
          <Form.Item name="pet_name" label="宠物默认名字">
            <Input maxLength={20} placeholder="圣诞树" />
          </Form.Item>
          <Form.Item
            name="order_no"
            label="第三方订单号（可选）"
            extra="填闲鱼等第三方平台的订单号，便于日后对账；批量生成可留空"
          >
            <Input maxLength={64} placeholder="例如 2226688164543566229" />
          </Form.Item>
          <Form.Item name="remark" label="备注（可选）">
            <Input maxLength={100} placeholder="例如 买家昵称 / 商品规格" />
          </Form.Item>
        </Form>
      </Modal>

      <Modal
        open={!!generated}
        title="链接已生成，导入闲鱼卡密库即可自动发货"
        width={720}
        onCancel={() => setGenerated(null)}
        footer={[
          <Button key="copy" icon={<CopyOutlined />} onClick={() => copyText(generated?.links.join('\n') || '', '全部链接已复制')}>
            复制全部
          </Button>,
          <Button
            key="download"
            icon={<DownloadOutlined />}
            onClick={() => downloadText(generated?.links.join('\n') || '', `领取链接-${generated?.batch_no}.txt`)}
          >
            下载 TXT
          </Button>,
          <Button key="close" type="primary" onClick={() => setGenerated(null)}>
            知道了
          </Button>,
        ]}
      >
        <Descriptions column={2} size="small" style={{ marginBottom: 12 }}>
          <Descriptions.Item label="批次号">{generated?.batch_no}</Descriptions.Item>
          <Descriptions.Item label="截止领取">{generated?.expire_time || '长期有效'}</Descriptions.Item>
        </Descriptions>
        <Alert
          type="warning"
          showIcon
          style={{ marginBottom: 12 }}
          message="一行一条，直接粘进闲鱼「卡密」库存"
          description="闲鱼卖家中心 → 商品编辑 → 交易设置 → 付款后自动发货 → 选「卡密/有卡券」方式，批量粘贴。也可导入阿奇索等工具的卡种库存。每条链接只能领一次，导出后请勿重复导入。"
        />
        <Input.TextArea
          readOnly
          rows={8}
          value={generated?.links.join('\n') || ''}
          style={{ fontFamily: 'Consolas, monospace', fontSize: 12 }}
        />
      </Modal>
    </Card>
  );
}
