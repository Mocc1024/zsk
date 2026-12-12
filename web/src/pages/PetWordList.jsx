import { useCallback, useEffect, useState } from 'react';
import {
  Alert,
  Button,
  Card,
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
import { FileExcelOutlined, PlusOutlined } from '@ant-design/icons';
import { exportTaskApi, petWordApi } from '../api';
import { useAuth } from '../store/AuthContext';
import { ENABLE_OPTIONS } from '../utils/constants';
import { runExport } from '../utils/export';

const statusTag = (status) =>
  Number(status) === 1 ? <Tag color="green">启用</Tag> : <Tag color="default">停用</Tag>;

/** 「全部模板通用」在筛选/表单里的内部值；提交时转换回空字符串 */
const ALL_TYPES = '__all__';

/**
 * 桌宠词库管理
 *
 * 词库是桌宠「说句话」与自动说话的内容源：
 * 绑定类型留空表示全部模板通用，填了则只对同类桌宠生效。
 * 自动说话的频率在「成长规则」里配置，不在此页。
 */
export default function PetWordList() {
  const { hasPermission } = useAuth();

  const [list, setList] = useState([]);
  const [total, setTotal] = useState(0);
  const [page, setPage] = useState(1);
  const [pageSize, setPageSize] = useState(10);
  const [loading, setLoading] = useState(false);

  const [draft, setDraft] = useState({ keyword: '', pet_type: '', status: '' });
  const [query, setQuery] = useState({ keyword: '', pet_type: '', status: '' });

  const [types, setTypes] = useState([]);
  const [editing, setEditing] = useState(null);
  const [saving, setSaving] = useState(false);
  const [form] = Form.useForm();

  const loadTypes = useCallback(async () => {
    try {
      const res = await petWordApi.types();
      setTypes(res.data?.list || []);
    } catch (e) {
      // 错误提示由拦截器统一处理
    }
  }, []);

  const loadList = useCallback(async () => {
    setLoading(true);
    try {
      const res = await petWordApi.list({
        page,
        limit: pageSize,
        keyword: query.keyword.trim() || undefined,
        pet_type: query.pet_type || undefined,
        status: query.status === '' ? undefined : query.status,
      });
      setList(res.data.list || []);
      setTotal(Number(res.data.total || 0));
    } catch (e) {
      // 错误提示由拦截器统一处理
    } finally {
      setLoading(false);
    }
  }, [page, pageSize, query]);

  useEffect(() => {
    loadTypes();
  }, [loadTypes]);

  useEffect(() => {
    loadList();
  }, [loadList]);

  const typeOptions = [
    { label: '全部模板通用', value: ALL_TYPES },
    ...types.map((t) => ({ label: t, value: t })),
  ];

  /** 导出 Excel：按当前已生效的筛选条件导出全部词条（不只是当前页） */
  const handleExportExcel = () => {
    const filename = `桌宠词库-${Date.now()}.xlsx`;

    return runExport(
      () => exportTaskApi.create({
        type: 'pet_word_list',
        params: {
          keyword: query.keyword.trim() || undefined,
          pet_type: query.pet_type || undefined,
          status: query.status === '' ? undefined : query.status,
        },
        filename,
      }),
      filename,
      { successMessage: (res) => `已导出 ${res.total ?? 0} 条词条` },
    ).catch(() => {
      // 错误提示已由拦截器统一处理
    });
  };

  const openCreate = () => {
    setEditing({});
    form.resetFields();
    form.setFieldsValue({ content: '', pet_type: ALL_TYPES, sort: 0, status: 1 });
  };

  const openEdit = (row) => {
    setEditing(row);
    form.setFieldsValue({
      content: row.content,
      pet_type: row.pet_type ? row.pet_type : ALL_TYPES,
      sort: row.sort,
      status: Number(row.status),
    });
  };

  const handleSave = async () => {
    const values = await form.validateFields();
    const payload = {
      content: values.content,
      pet_type: values.pet_type === ALL_TYPES ? '' : values.pet_type,
      sort: values.sort,
      status: values.status,
    };

    setSaving(true);
    try {
      if (editing?.id) {
        await petWordApi.update(editing.id, payload);
        message.success('已保存');
      } else {
        await petWordApi.create(payload);
        message.success('已添加');
      }
      setEditing(null);
      loadList();
      loadTypes();
    } catch (e) {
      // 错误提示由拦截器统一处理
    } finally {
      setSaving(false);
    }
  };

  const handleStatus = async (row) => {
    const next = Number(row.status) === 1 ? 0 : 1;
    try {
      await petWordApi.setStatus(row.id, next);
      message.success(next === 1 ? '已启用' : '已停用');
      loadList();
    } catch (e) {
      // 错误提示由拦截器统一处理
    }
  };

  const handleDelete = (row) =>
    Modal.confirm({
      title: '确认删除这条词条？',
      content: `「${row.content}」删除后桌宠不会再说到它，已安装的客户端下次同步生效。`,
      okText: '确认删除',
      okButtonProps: { danger: true },
      cancelText: '取消',
      onOk: async () => {
        await petWordApi.remove(row.id);
        message.success('词条已删除');
        loadList();
      },
    });

  const columns = [
    { title: 'ID', dataIndex: 'id', width: 64 },
    {
      title: '词条内容',
      dataIndex: 'content',
      render: (v) => <Typography.Text>{v}</Typography.Text>,
    },
    {
      title: '绑定模板',
      dataIndex: 'pet_type',
      width: 150,
      render: (_, row) =>
        row.pet_type ? <Tag color="blue">{row.pet_type}</Tag> : <Tag>全部模板</Tag>,
    },
    { title: '排序', dataIndex: 'sort', width: 72 },
    {
      title: '状态',
      dataIndex: 'status',
      width: 80,
      render: (v) => statusTag(v),
    },
    {
      title: '更新时间',
      dataIndex: 'update_time',
      width: 160,
      render: (v) => v || '-',
    },
    {
      title: '操作',
      key: 'action',
      width: 160,
      render: (_, row) => (
        <Space size={2} wrap={false}>
          {hasPermission('pet.word.update') && (
            <Button type="link" size="small" onClick={() => openEdit(row)}>
              编辑
            </Button>
          )}
          {hasPermission('pet.word.status') && (
            <Button type="link" size="small" onClick={() => handleStatus(row)}>
              {Number(row.status) === 1 ? '停用' : '启用'}
            </Button>
          )}
          {hasPermission('pet.word.delete') && (
            <Button type="link" size="small" danger onClick={() => handleDelete(row)}>
              删除
            </Button>
          )}
        </Space>
      ),
    },
  ];

  return (
    <Card
      title="桌宠词库"
      extra={
        <Space>
          {hasPermission('pet.word.list') && (
            <Button icon={<FileExcelOutlined />} onClick={handleExportExcel} disabled={!list.length}>
              导出 Excel
            </Button>
          )}
          {hasPermission('pet.word.create') && (
            <Button type="primary" icon={<PlusOutlined />} onClick={openCreate}>
              新增词条
            </Button>
          )}
        </Space>
      }
    >
      <Alert
        type="info"
        showIcon
        style={{ marginBottom: 16 }}
        message="桌宠「说句话」和自动说话都会从词库随机取一条"
        description="绑定模板留空表示全部模板通用；填了类型则只对同类桌宠生效。自动说话的间隔在「成长规则」里设置。"
      />

      <Space wrap style={{ marginBottom: 16 }}>
        <Input.Search
          allowClear
          placeholder="搜索词条内容"
          style={{ width: 240 }}
          value={draft.keyword}
          onChange={(e) => setDraft({ ...draft, keyword: e.target.value })}
          onSearch={() => {
            setPage(1);
            setQuery({ ...draft });
          }}
        />
        <Select
          allowClear
          placeholder="绑定模板"
          style={{ width: 160 }}
          value={draft.pet_type || undefined}
          options={typeOptions}
          onChange={(v) => setDraft({ ...draft, pet_type: v || '' })}
        />
        <Select
          allowClear
          placeholder="状态"
          style={{ width: 120 }}
          value={draft.status === '' ? undefined : draft.status}
          options={ENABLE_OPTIONS}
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
            const empty = { keyword: '', pet_type: '', status: '' };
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
        pagination={{
          current: page,
          pageSize,
          total,
          showSizeChanger: true,
          showTotal: (t) => `共 ${t} 条词`,
          onChange: (p, s) => {
            setPage(p);
            setPageSize(s);
          },
        }}
      />

      <Modal
        open={!!editing}
        title={editing?.id ? `编辑词条 #${editing.id}` : '新增词条'}
        onCancel={() => setEditing(null)}
        onOk={handleSave}
        confirmLoading={saving}
        okText="保存"
        cancelText="取消"
        destroyOnClose
      >
        <Form form={form} layout="vertical" preserve={false}>
          <Form.Item
            name="content"
            label="词条内容"
            rules={[{ required: true, message: '请输入桌宠要说的话' }]}
            extra="最多 255 个字符，桌宠会随机挑一条显示在气泡里"
          >
            <Input.TextArea rows={3} maxLength={255} showCount placeholder="例如：今天也要闪闪发光呀。" />
          </Form.Item>
          <Form.Item name="pet_type" label="绑定模板" extra="留空则全部模板通用">
            <Select options={typeOptions} />
          </Form.Item>
          <Form.Item name="sort" label="排序" extra="数值越大越靠前，不影响随机取词">
            <InputNumber min={0} max={65535} style={{ width: '100%' }} />
          </Form.Item>
          <Form.Item name="status" label="状态">
            <Select options={ENABLE_OPTIONS} />
          </Form.Item>
        </Form>
      </Modal>
    </Card>
  );
}
