import { useCallback, useEffect, useMemo, useRef, useState } from 'react';
import {
  Alert,
  Button,
  Card,
  Descriptions,
  Empty,
  Form,
  Input,
  InputNumber,
  Modal,
  Select,
  Space,
  Table,
  Tag,
  Typography,
  message,
} from 'antd';
import { FileExcelOutlined } from '@ant-design/icons';
import { Link, useLocation, useNavigate } from 'react-router-dom';
import { exportTaskApi, petManageApi, petTemplateApi, userManageApi } from '../api';
import { useAuth } from '../store/AuthContext';
import { ENABLE_OPTIONS } from '../utils/constants';
import { runExport } from '../utils/export';

/** 宠物状态：1 正常 / 0 停用 */
const petStatusTag = (status) =>
  Number(status) === 1 ? <Tag color="green">正常</Tag> : <Tag color="red">停用</Tag>;

/** 激活码状态：1 启用 / 0 停用 */
const licenseStatusTag = (status) =>
  Number(status) === 1 ? <Tag color="green">启用</Tag> : <Tag color="default">停用</Tag>;

/**
 * 桌面宠物管理
 *
 * 业务流程：用户下单 → 管理员在这里为该用户创建宠物 → 拿到激活码
 * → 把安装包和激活码发给用户 → 用户在自己电脑上输入激活码，成长数据存在服务端。
 *
 * 新建后弹窗会显著展示明文并支持复制；列表和「详情」里也都直接显示当前激活码。
 */
export default function PetManageList() {
  const { hasPermission } = useAuth();
  const location = useLocation();
  const navigate = useNavigate();

  /**
   * 从「领取链接」页点激活码会带 ?keyword=激活码&focus=宠物ID 进来，
   * 这里把它当成初始筛选条件，做到「点一下就直接看到这一条」。
   */
  const jump = useMemo(() => {
    const params = new URLSearchParams(location.search);
    return { keyword: params.get('keyword') || '', focus: params.get('focus') || '' };
  }, [location.search]);

  const [list, setList] = useState([]);
  const [total, setTotal] = useState(0);
  const [page, setPage] = useState(1);
  const [pageSize, setPageSize] = useState(10);
  const [loading, setLoading] = useState(false);
  const [focusId, setFocusId] = useState(jump.focus);

  // 输入框与「已生效的查询条件」分开：否则每敲一个字都触发一次请求
  const [draft, setDraft] = useState({ keyword: jump.keyword, pet_type: '', status: '' });
  const [query, setQuery] = useState({ keyword: jump.keyword, pet_type: '', status: '' });

  // 只有还在看跳转词时才保留提示与高亮；管理员改了查询条件后它们就该消失
  const jumping = jump.keyword !== '' && query.keyword === jump.keyword;

  const [editing, setEditing] = useState(null);
  const [saving, setSaving] = useState(false);
  const [codeTip, setCodeTip] = useState(null);
  const [detail, setDetail] = useState(null);
  const [userOptions, setUserOptions] = useState([]);
  const [userTotal, setUserTotal] = useState(0);
  const [usersLoading, setUsersLoading] = useState(false);
  const [templateOptions, setTemplateOptions] = useState([]);
  const [templatesLoading, setTemplatesLoading] = useState(false);
  const [form] = Form.useForm();

  const loadList = useCallback(async () => {
    setLoading(true);
    try {
      const res = await petManageApi.list({
        page,
        limit: pageSize,
        keyword: query.keyword.trim() || undefined,
        pet_type: query.pet_type.trim() || undefined,
        status: query.status === '' ? undefined : query.status,
      });
      setList(res.data.list || []);
      setTotal(Number(res.data.total || 0));
    } catch (e) {
      // 错误提示已由拦截器统一处理
    } finally {
      setLoading(false);
    }
  }, [page, pageSize, query]);

  useEffect(() => {
    loadList();
  }, [loadList]);

  // 地址栏参数变化（包括点「查看全部宠物」清空）时同步筛选条件。
  // 首次进来 lastSearch 与当前一致，直接跳过，不会多发一次请求。
  const lastSearch = useRef(location.search);
  useEffect(() => {
    if (lastSearch.current === location.search) return;
    lastSearch.current = location.search;
    setDraft((d) => ({ ...d, keyword: jump.keyword }));
    setQuery((q) => ({ ...q, keyword: jump.keyword }));
    setFocusId(jump.focus);
    setPage(1);
  }, [jump, location.search]);

  /**
   * 用户下拉：拉全部未删除的用户
   *
   * user.list 接口每页最多 200 条，且不排除已注销用户（返回 deleted 标记），
   * 所以这里先取总数再补齐后续页，最后自己过滤；筛选交给 Select 本地做，
   * 这样按 ID、用户名、昵称都能直接搜到，不受关键词接口限制。
   */
  const loadAllUsers = useCallback(async () => {
    setUsersLoading(true);
    try {
      const first = await userManageApi.list({ page: 1, limit: 200 });
      const total = Number(first.data.total || 0);
      const rows = [...(first.data.list || [])];
      const pages = Math.min(Math.ceil(total / 200), 50);
      if (pages > 1) {
        const rest = await Promise.all(
          Array.from({ length: pages - 1 }, (_, i) =>
            userManageApi.list({ page: i + 2, limit: 200 })
          )
        );
        rest.forEach((res) => rows.push(...(res.data.list || [])));
      }
      const options = rows
        .filter((u) => !u.deleted)
        .map((u) => ({
          value: u.id,
          label: `#${u.id} ${u.username}${u.nickname ? `（${u.nickname}）` : ''}`,
        }));
      setUserOptions(options);
      setUserTotal(options.length);
    } catch (e) {
      // 错误提示已由拦截器统一处理
    } finally {
      setUsersLoading(false);
    }
  }, []);

  /**
   * 模板下拉：只取模板库中启用的模板
   *
   * 宠物类型由模板决定，发码时锁定模板标识（pet_type@version），
   * 生成的激活码只能在对应安装包上激活，避免发错安装包。
   */
  const loadTemplates = useCallback(async () => {
    setTemplatesLoading(true);
    try {
      const res = await petTemplateApi.enabled();
      const options = (res.data.list || []).map((t) => ({
        value: t.id,
        label: `${t.name}（${t.template_key}）`,
        petType: t.pet_type,
        templateKey: t.template_key,
      }));
      setTemplateOptions(options);
    } catch (e) {
      setTemplateOptions([]);
    } finally {
      setTemplatesLoading(false);
    }
  }, []);

  const openCreate = () => {
    setEditing({});
    setUserOptions([]);
    setUserTotal(0);
    setTemplateOptions([]);
    loadAllUsers();
    loadTemplates();
  };

  const handleSave = async () => {
    const values = await form.validateFields();
    setSaving(true);
    try {
      const res = await petManageApi.create(values);
      message.success('宠物已创建');
      setEditing(null);
      if (res?.data?.code) {
        setCodeTip({ title: '请把激活码发给用户', code: res.data.code });
      }
      loadList();
    } catch (e) {
      // 错误提示已由拦截器统一处理
    } finally {
      setSaving(false);
    }
  };

  const handleStatus = async (row) => {
    const next = Number(row.status) === 1 ? 0 : 1;
    try {
      await petManageApi.setStatus(row.id, next);
      message.success(next === 1 ? '已启用' : '已停用');
      loadList();
    } catch (e) {
      // 错误提示已由拦截器统一处理
    }
  };

  /**
   * 导出 Excel：按当前已生效的筛选条件导出全部宠物（不只是当前页）
   * 和后台其它导出统一：建分片任务 → 弹窗看进度 → 点「完成」再下载。
   */
  const handleExportExcel = () => {
    const filename = `桌宠管理-${Date.now()}.xlsx`;

    return runExport(
      () => exportTaskApi.create({
        type: 'pet_manage_list',
        params: {
          keyword: query.keyword.trim() || undefined,
          pet_type: query.pet_type.trim() || undefined,
          status: query.status === '' ? undefined : query.status,
        },
        filename,
      }),
      filename,
      { successMessage: (res) => `已导出 ${res.total ?? 0} 条宠物` },
    ).catch(() => {
      // 错误提示已由拦截器统一处理
    });
  };

  const handleLicenseStatus = async (row) => {
    const next = Number(row.license_status) === 1 ? 0 : 1;
    try {
      await petManageApi.setLicenseStatus(row.id, next);
      message.success(next === 1 ? '激活码已启用' : '激活码已停用');
      loadList();
    } catch (e) {
      // 错误提示已由拦截器统一处理
    }
  };

  const openDetail = async (row) => {
    try {
      const res = await petManageApi.detail(row.id);
      setDetail(res.data);
    } catch (e) {
      // 错误提示已由拦截器统一处理
    }
  };

  const columns = useMemo(
    () => [
      { title: 'ID', dataIndex: 'id', width: 60 },
      {
        title: '宠物 / 归属用户',
        key: 'pet',
        render: (_, row) => {
          const owner = `${row.username || `#${row.user_id}`}${
            row.nickname && row.nickname !== row.username ? `（${row.nickname}）` : ''
          }`;
          return (
            <div style={{ lineHeight: 1.45 }}>
              <div>
                {row.name}{' '}
                <Typography.Text type="secondary" style={{ fontSize: 12 }}>
                  {row.template_key || row.pet_type}
                </Typography.Text>
              </div>
              {hasPermission('user.list') ? (
                // 用户接口只支持用户名/昵称/手机号模糊查，所以带用户名过去做关键词，
                // focus 只用于在用户列表里高亮那一行
                <Link
                  to={`/user?keyword=${encodeURIComponent(row.username || String(row.user_id))}&focus=${row.user_id}`}
                  title="在用户管理中查看该用户"
                  style={{ fontSize: 12 }}
                >
                  {owner}
                </Link>
              ) : (
                <Typography.Text type="secondary" style={{ fontSize: 12 }}>
                  {owner}
                </Typography.Text>
              )}
            </div>
          );
        },
      },
      {
        title: '成长',
        key: 'grow',
        width: 140,
        render: (_, row) => (
          <div style={{ lineHeight: 1.45 }}>
            <div>Lv.{row.level} · {row.exp} 经验</div>
            <Typography.Text type="secondary" style={{ fontSize: 12 }}>
              饱食 {row.hunger} / 心情 {row.mood}
            </Typography.Text>
          </div>
        ),
      },
      {
        title: '激活码',
        key: 'license',
        width: 200,
        render: (_, row) => (
          <div style={{ lineHeight: 1.45 }}>
            <Typography.Text code style={{ fontSize: 12 }}>
              {row.license_code || '-'}
            </Typography.Text>
            <div>{licenseStatusTag(row.license_status)}</div>
          </div>
        ),
      },
      {
        title: '已绑定设备',
        key: 'devices',
        width: 110,
        render: (_, row) => {
          const count = Number(row.device_count || 0);
          const max = Number(row.max_devices || 0);
          return (
            <div style={{ lineHeight: 1.45 }}>
              <div>
                {count > 0 ? (
                  <Tag color={max > 0 && count >= max ? 'orange' : 'blue'}>已绑定 {count} 台</Tag>
                ) : (
                  <Typography.Text type="secondary">未绑定</Typography.Text>
                )}
              </div>
              <Typography.Text type="secondary" style={{ fontSize: 12 }}>
                {max > 0 ? `上限 ${max} 台` : '未设置上限'}
              </Typography.Text>
            </div>
          );
        },
      },
      { title: '宠物状态', dataIndex: 'status', width: 80, render: (v) => petStatusTag(v) },
      {
        title: '创建时间',
        dataIndex: 'create_time',
        width: 125,
        render: (v) => String(v || '').slice(5, 16),
      },
      {
        title: '操作',
        key: 'action',
        width: 220,
        render: (_, row) => (
          <Space size={2} wrap={false}>
            {hasPermission('pet.list') && (
              <Button type="link" size="small" onClick={() => openDetail(row)}>
                详情
              </Button>
            )}
            {hasPermission('pet.status') && (
              <Button type="link" size="small" onClick={() => handleStatus(row)}>
                {Number(row.status) === 1 ? '停用' : '启用'}
              </Button>
            )}
            {hasPermission('pet.license') && (
              <Button type="link" size="small" onClick={() => handleLicenseStatus(row)}>
                {Number(row.license_status) === 1 ? '停用码' : '启用码'}
              </Button>
            )}
          </Space>
        ),
      },
    ],
    // openDetail/handleXxx 只依赖闭包里的 loadList，随 list 变化重建即可
    // eslint-disable-next-line react-hooks/exhaustive-deps
    [loadList, hasPermission]
  );

  return (
    <>
      <Card
        title="桌面宠物"
        extra={
          <Space>
            {hasPermission('pet.list') && (
              <Button icon={<FileExcelOutlined />} onClick={handleExportExcel} disabled={!list.length}>
                导出 Excel
              </Button>
            )}
            {hasPermission('pet.create') && (
              <Button type="primary" onClick={openCreate}>
                新增宠物 / 发码
              </Button>
            )}
          </Space>
        }
      >
        {jumping && (
          <Alert
            type="info"
            showIcon
            style={{ marginBottom: 12 }}
            message={`正在定位激活码 ${jump.keyword} 对应的宠物（从「领取链接」页跳转）`}
            action={
              <Button size="small" type="link" onClick={() => navigate('/pet', { replace: true })}>
                查看全部宠物
              </Button>
            }
          />
        )}
        <Space wrap style={{ marginBottom: 16 }}>
          <Input
            allowClear
            placeholder="用户名 / 昵称 / 宠物名 / 激活码"
            style={{ width: 220 }}
            value={draft.keyword}
            onChange={(e) => setDraft((d) => ({ ...d, keyword: e.target.value }))}
            onPressEnter={() => {
              setPage(1);
              setQuery(draft);
            }}
          />
          <Input
            allowClear
            placeholder="宠物类型，如 xmas-tree"
            style={{ width: 200 }}
            value={draft.pet_type}
            onChange={(e) => setDraft((d) => ({ ...d, pet_type: e.target.value }))}
            onPressEnter={() => {
              setPage(1);
              setQuery(draft);
            }}
          />
          <Select
            allowClear
            placeholder="宠物状态"
            style={{ width: 140 }}
            options={ENABLE_OPTIONS.map((o) => ({
              value: o.value,
              label: o.value === 1 ? '正常' : '停用',
            }))}
            value={draft.status === '' ? undefined : draft.status}
            onChange={(v) => {
              const next = { ...draft, status: v === undefined ? '' : v };
              setDraft(next);
              setPage(1);
              setQuery(next);
            }}
          />
          <Button
            type="primary"
            onClick={() => {
              setPage(1);
              setQuery(draft);
            }}
          >
            查询
          </Button>
          <Button
            onClick={() => {
              const next = { keyword: '', pet_type: '', status: '' };
              setDraft(next);
              setQuery(next);
              setPage(1);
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
          rowClassName={(row) => (jumping && focusId && String(row.id) === String(focusId) ? 'row-focus' : '')}
          locale={{ emptyText: <Empty description="还没有宠物，点右上角新增并给用户发码" /> }}
          pagination={{
            current: page,
            pageSize,
            total,
            showSizeChanger: true,
            showTotal: (t) => `共 ${t} 只宠物`,
            onChange: (p, s) => {
              setPage(p);
              setPageSize(s);
            },
          }}
        />
      </Card>

      <Modal
        title="新增宠物并发放激活码"
        open={!!editing}
        onCancel={() => setEditing(null)}
        onOk={handleSave}
        confirmLoading={saving}
        okText="创建并生成激活码"
        cancelText="取消"
        destroyOnClose
      >
        <Form
          form={form}
          layout="vertical"
          preserve={false}
          initialValues={{ max_devices: 3 }}
        >
          <Form.Item
            name="user_id"
            label="归属用户"
            extra={`全部 ${userTotal} 位未删除用户，可直接输入 ID / 用户名 / 昵称筛选；宠物归属该账号，用户登录网站即可看到`}
            rules={[{ required: true, message: '请选择归属用户' }]}
          >
            <Select
              showSearch
              optionFilterProp="label"
              placeholder="输入 ID / 用户名 / 昵称筛选"
              loading={usersLoading}
              options={userOptions}
              notFoundContent={usersLoading ? '加载中…' : '没有未删除的用户'}
            />
          </Form.Item>
          <Form.Item
            name="template_id"
            label="使用模板"
            extra="只能选模板库中启用的模板；宠物类型和激活码适用范围都由它决定，激活码只能在对应安装包上激活"
            rules={[{ required: true, message: '请选择模板库中启用的模板' }]}
          >
            <Select
              showSearch
              optionFilterProp="label"
              placeholder="选择模板库中已启用的模板"
              loading={templatesLoading}
              options={templateOptions}
              notFoundContent={
                templatesLoading ? '加载中…' : '模板库没有启用的模板，请先到「模板库」上传并启用'
              }
            />
          </Form.Item>
          <Form.Item name="name" label="宠物名称" extra="不填则默认与模板名称相同，用户之后可自己改名">
            <Input placeholder="如：小圣诞树" maxLength={20} />
          </Form.Item>
          <Form.Item
            name="max_devices"
            label="可激活电脑数"
            extra="默认 3 台；达到上限后需要用户在网站解绑旧电脑或联系你处理"
          >
            <InputNumber min={1} max={20} style={{ width: '100%' }} />
          </Form.Item>
        </Form>
      </Modal>

      <Modal
        title={codeTip?.title}
        open={!!codeTip}
        onCancel={() => setCodeTip(null)}
        footer={[
          <Button key="close" type="primary" onClick={() => setCodeTip(null)}>
            我已保存
          </Button>,
        ]}
      >
        <Alert
          type="warning"
          showIcon
          style={{ marginBottom: 12 }}
          message="请及时复制并通过自己的渠道发给用户，激活码后续可在宠物详情里查看。"
        />
        <p style={{ marginBottom: 4 }}>激活码</p>
        <Typography.Paragraph copyable={{ text: codeTip?.code }}>
          <Typography.Text code style={{ fontSize: 16 }}>
            {codeTip?.code}
          </Typography.Text>
        </Typography.Paragraph>
        <Typography.Text type="secondary">
          用户在宠物窗口的激活框里粘贴该码即可绑定本机，成长数据会保存到该账号下。
        </Typography.Text>
      </Modal>

      <Modal
        title="宠物详情"
        open={!!detail}
        onCancel={() => setDetail(null)}
        footer={[
          <Button key="close" onClick={() => setDetail(null)}>
            关闭
          </Button>,
        ]}
        width={680}
      >
        {detail?.pet && (
          <>
            <Descriptions size="small" column={2} bordered style={{ marginBottom: 16 }}>
              <Descriptions.Item label="宠物 ID">{detail.pet.id}</Descriptions.Item>
              <Descriptions.Item label="归属用户">#{detail.pet.user_id}</Descriptions.Item>
              <Descriptions.Item label="名称">{detail.pet.name}</Descriptions.Item>
              <Descriptions.Item label="类型">{detail.pet.pet_type}</Descriptions.Item>
              <Descriptions.Item label="模板">{detail.pet.template_key || '-'}</Descriptions.Item>
              <Descriptions.Item label="等级">Lv.{detail.pet.level}</Descriptions.Item>
              <Descriptions.Item label="经验">{detail.pet.exp}</Descriptions.Item>
              <Descriptions.Item label="饱食度">{detail.pet.hunger}</Descriptions.Item>
              <Descriptions.Item label="心情">{detail.pet.mood}</Descriptions.Item>
              <Descriptions.Item label="状态">{petStatusTag(detail.pet.status)}</Descriptions.Item>
              <Descriptions.Item label="创建时间">{detail.pet.create_time}</Descriptions.Item>
            </Descriptions>

            <p style={{ marginBottom: 4 }}>当前激活码（可复制发给用户）</p>
            {detail.license ? (
              <Space wrap style={{ marginBottom: 16 }}>
                <Typography.Paragraph copyable={{ text: detail.license.code }} style={{ margin: 0 }}>
                  <Typography.Text code>{detail.license.code}</Typography.Text>
                </Typography.Paragraph>
                <span>可激活 {detail.license.max_devices} 台</span>
                {licenseStatusTag(detail.license.status)}
                <Typography.Text type="secondary">
                  最近使用：{detail.license.last_used_time || '从未使用'}
                </Typography.Text>
              </Space>
            ) : (
              <p className="placeholder">该宠物没有激活码</p>
            )}

            <p style={{ marginBottom: 4 }}>已绑定电脑</p>
            <Table
              rowKey="id"
              size="small"
              pagination={false}
              dataSource={detail.devices || []}
              locale={{ emptyText: '还没有电脑激活过' }}
              columns={[
                { title: '设备标识', dataIndex: 'device_id', ellipsis: true },
                { title: '设备名', dataIndex: 'device_name', render: (v) => v || '-' },
                { title: '最近 IP', dataIndex: 'last_ip', width: 130 },
                { title: '最近活跃', dataIndex: 'last_seen_time', width: 170 },
                {
                  title: '状态',
                  dataIndex: 'status',
                  width: 80,
                  render: (v) => (Number(v) === 1 ? <Tag color="green">已绑定</Tag> : <Tag>已解绑</Tag>),
                },
              ]}
            />
          </>
        )}
      </Modal>
    </>
  );
}
