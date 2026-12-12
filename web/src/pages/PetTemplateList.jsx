import { useCallback, useEffect, useRef, useState } from 'react';
import {
  Alert,
  Button,
  Card,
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
  Upload,
  message,
} from 'antd';
import { UploadOutlined } from '@ant-design/icons';
import { petTemplateApi } from '../api';
import { useAuth } from '../store/AuthContext';
import { ENABLE_OPTIONS, formatFileSize } from '../utils/constants';

const MAX_SIZE = 200 * 1024 * 1024;
const ALLOWED = ['exe', 'msi', 'zip'];

const statusTag = (status) =>
  Number(status) === 1 ? <Tag color="green">启用</Tag> : <Tag color="default">停用</Tag>;

/**
 * 桌宠模板库
 *
 * 这里只上传安装包：文件落到服务端私有目录，前台「桌宠集合」页只展示启用项，不提供下载。
 * 「谁买的 / 发哪个激活码」仍在「桌宠管理」里按用户绑定，两者职责分开。
 */
export default function PetTemplateList() {
  const { hasPermission } = useAuth();
  const [list, setList] = useState([]);
  const [total, setTotal] = useState(0);
  const [page, setPage] = useState(1);
  const [pageSize, setPageSize] = useState(10);
  const [loading, setLoading] = useState(false);

  const [draft, setDraft] = useState({ keyword: '', status: '' });
  const [query, setQuery] = useState({ keyword: '', status: '' });

  const [editing, setEditing] = useState(null);
  const [saving, setSaving] = useState(false);
  const [pickedFile, setPickedFile] = useState(null);
  const [form] = Form.useForm();

  // 详情页绑定内容：只列已发布且未删除的内容，搜索走后端
  const [contentOptions, setContentOptions] = useState([]);
  const searchTimer = useRef(0);

  const loadContentOptions = useCallback(async (keyword = '') => {
    try {
      const res = await petTemplateApi.contentOptions({ keyword: keyword || undefined });
      setContentOptions(res.data?.list || []);
    } catch (e) {
      // 错误提示已由拦截器统一处理
    }
  }, []);

  useEffect(() => {
    loadContentOptions();
    return () => {
      if (searchTimer.current) clearTimeout(searchTimer.current);
    };
  }, [loadContentOptions]);

  const handleContentSearch = (keyword) => {
    if (searchTimer.current) clearTimeout(searchTimer.current);
    searchTimer.current = setTimeout(() => loadContentOptions(keyword), 250);
  };

  const loadList = useCallback(async () => {
    setLoading(true);
    try {
      const res = await petTemplateApi.list({
        page,
        limit: pageSize,
        keyword: query.keyword.trim() || undefined,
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

  const openUpload = () => {
    setEditing({});
    setPickedFile(null);
    form.resetFields();
    form.setFieldsValue({ pet_type: 'xmas-tree', version: '', content_id: undefined, sort: 0, status: 1 });
  };

  const openEdit = (row) => {
    setEditing(row);
    setPickedFile(null);
    form.setFieldsValue({
      name: row.name,
      pet_type: row.pet_type,
      version: row.version,
      description: row.description,
      download_links: row.download_links || '',
      content_id: row.content_id ? Number(row.content_id) : undefined,
      sort: row.sort,
      status: Number(row.status),
    });
  };

  const handleSave = async () => {
    const values = await form.validateFields();
    if (!editing?.id && !pickedFile) {
      message.error('请先选择安装包文件');
      return;
    }

    setSaving(true);
    try {
      if (editing?.id) {
        await petTemplateApi.update(editing.id, values);
        message.success('已保存');
      } else {
        const formData = new FormData();
        formData.append('file', pickedFile, pickedFile.name);
        Object.entries(values).forEach(([key, value]) => formData.append(key, String(value ?? '')));
        await petTemplateApi.upload(formData);
        message.success('安装包已上传，启用后前台「桌宠集合」即可看到');
      }
      setEditing(null);
      setPickedFile(null);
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
      await petTemplateApi.setStatus(row.id, next);
      message.success(next === 1 ? '已启用，前台可见' : '已停用，前台不再显示');
      loadList();
    } catch (e) {
      // 错误提示已由拦截器统一处理
    }
  };

  const handleDelete = (row) =>
    Modal.confirm({
      title: `确认删除模板「${row.name}」？`,
      content: '记录与服务器上的安装包文件都会删除，前台不再展示这只桌宠，已安装的客户端不受影响。',
      okText: '确认删除',
      okButtonProps: { danger: true },
      cancelText: '取消',
      onOk: async () => {
        try {
          await petTemplateApi.remove(row.id);
          message.success('模板已删除');
          loadList();
        } catch (e) {
          // 错误提示已由拦截器统一处理
        }
      },
    });

  const columns = [
    { title: 'ID', dataIndex: 'id', width: 60 },
    {
      title: '模板',
      key: 'name',
      render: (_, row) => (
        <div style={{ lineHeight: 1.45 }}>
          <div>{row.name}</div>
          <Typography.Text type="secondary" style={{ fontSize: 12 }}>
            {row.template_key || `${row.pet_type}${row.version ? `@${row.version}` : ''}`}
          </Typography.Text>
          {row.key_locked ? (
            <Tag style={{ marginLeft: 6 }} color="orange" title="已有宠物或领取链接使用该模板，标识不可修改">
              已锁定
            </Tag>
          ) : null}
        </div>
      ),
    },
    {
      title: '安装包',
      key: 'file',
      render: (_, row) => (
        <div style={{ lineHeight: 1.45 }}>
          <Typography.Text style={{ fontSize: 12 }} ellipsis>
            {row.file_name}
          </Typography.Text>
          <div>
            <Typography.Text type="secondary" style={{ fontSize: 12 }}>
              {row.size_text}
            </Typography.Text>
          </div>
        </div>
      ),
    },
    {
      title: '绑定内容',
      key: 'content',
      render: (_, row) =>
        row.content_title ? (
          <Typography.Text style={{ fontSize: 12 }} ellipsis>
            {row.content_title}
          </Typography.Text>
        ) : (
          <Typography.Text type="secondary" style={{ fontSize: 12 }}>
            {row.content_id ? `内容 #${row.content_id}` : '未绑定'}
          </Typography.Text>
        ),
    },
    { title: '状态', dataIndex: 'status', width: 80, render: (v) => statusTag(v) },
    {
      title: '上传时间',
      dataIndex: 'create_time',
      width: 125,
      render: (v) => String(v || '').slice(5, 16),
    },
    {
      title: '操作',
      key: 'action',
      width: 190,
      render: (_, row) => (
        <Space size={2} wrap={false}>
          {hasPermission('pet.template.update') && (
            <Button type="link" size="small" onClick={() => openEdit(row)}>
              编辑
            </Button>
          )}
          {hasPermission('pet.template.status') && (
            <Button type="link" size="small" onClick={() => handleStatus(row)}>
              {Number(row.status) === 1 ? '停用' : '启用'}
            </Button>
          )}
          {hasPermission('pet.template.delete') && (
            <Button type="link" size="small" danger onClick={() => handleDelete(row)}>
              删除
            </Button>
          )}
        </Space>
      ),
    },
  ];

  return (
    <>
      <Card
        title="桌宠模板库"
        extra={
          hasPermission('pet.template.upload') && (
            <Button type="primary" icon={<UploadOutlined />} onClick={openUpload}>
              上传安装包
            </Button>
          )
        }
      >
        <Alert
          type="info"
          showIcon
          style={{ marginBottom: 16 }}
          message="前台只展示桌宠信息，不再提供安装包下载：上传并启用后，前台「桌宠集合」页会出现这只桌宠，点击即可查看绑定的内容详情；安装包请你自己发给买家（连同激活码）。停用后前台立即不可见。"
          description="每个模板都必须绑定一篇已发布且未删除的内容，作为前台桌宠详情页。安装包保存在服务器私有目录（runtime/pet-template，不在公开静态目录）。下载接口默认关闭；确实需要临时开放时，把 zsk_setting 里 group=pet、key=template_public_download 设为 1 并清缓存。"
        />
        <Space wrap style={{ marginBottom: 16 }}>
          <Input.Search
            allowClear
            placeholder="模板名 / 文件名 / 类型 / 版本"
            style={{ width: 260 }}
            value={draft.keyword}
            onChange={(e) => setDraft((d) => ({ ...d, keyword: e.target.value }))}
            onSearch={(v) => {
              setDraft((d) => ({ ...d, keyword: v }));
              setQuery((q) => ({ ...q, keyword: v }));
              setPage(1);
            }}
          />
          <Select
            allowClear
            placeholder="状态"
            style={{ width: 120 }}
            options={ENABLE_OPTIONS}
            value={draft.status === '' ? undefined : draft.status}
            onChange={(v) => {
              const next = { ...draft, status: v === undefined ? '' : v };
              setDraft(next);
              setQuery(next);
              setPage(1);
            }}
          />
          <Button
            onClick={() => {
              const next = { keyword: '', status: '' };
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
          locale={{ emptyText: <Empty description="还没有模板，点右上角上传安装包" /> }}
          pagination={{
            current: page,
            pageSize,
            total,
            showSizeChanger: true,
            showTotal: (t) => `共 ${t} 个模板`,
            onChange: (p, s) => {
              setPage(p);
              setPageSize(s);
            },
          }}
        />
      </Card>

      <Modal
        title={editing?.id ? `编辑模板 - ${editing.name}` : '上传桌宠安装包'}
        open={!!editing}
        onCancel={() => setEditing(null)}
        onOk={handleSave}
        confirmLoading={saving}
        okText={editing?.id ? '保存' : '上传'}
        cancelText="取消"
        destroyOnClose
      >
        <Form form={form} layout="vertical" preserve={false}>
          {!editing?.id && (
            <Form.Item label="安装包文件" required extra={`支持 exe / msi / zip，单个最大 ${formatFileSize(MAX_SIZE)}`}>
              <Upload
                accept=".exe,.msi,.zip"
                showUploadList={false}
                beforeUpload={(file) => {
                  const ext = String(file.name || '').split('.').pop()?.toLowerCase();
                  if (!ALLOWED.includes(ext)) {
                    message.error('只支持 exe / msi / zip 安装包');
                    return false;
                  }
                  if (file.size > MAX_SIZE) {
                    message.error(`安装包不能超过 ${formatFileSize(MAX_SIZE)}`);
                    return false;
                  }
                  setPickedFile(file);
                  return false;
                }}
              >
                <Button icon={<UploadOutlined />}>
                  {pickedFile ? `已选择：${pickedFile.name}` : '选择安装包'}
                </Button>
              </Upload>
            </Form.Item>
          )}
          <Form.Item
            name="name"
            label="模板名称"
            extra="前台展示给用户，如「圣诞树桌宠」"
            rules={[{ required: true, message: '请输入模板名称' }]}
          >
            <Input maxLength={80} placeholder="如：圣诞树桌宠" />
          </Form.Item>
          <Form.Item
            name="pet_type"
            label="宠物类型标识"
            extra={
              editing?.key_locked ? (
                <span style={{ color: '#d4380d' }}>
                  该模板已有 {editing.used_pets || 0} 个宠物、{editing.used_claims || 0} 条领取链接，
                  类型标识与版本号已锁定，不能再改（改了存量激活码会全部失效）。发布新版本请重新上传安装包。
                </span>
              ) : (
                '需与安装包内的类型一致，如 xmas-tree'
              )
            }
          >
            <Input maxLength={50} placeholder="xmas-tree" disabled={!!editing?.key_locked} />
          </Form.Item>
          <Form.Item
            name="version"
            label="版本号"
            extra={
              editing?.key_locked
                ? '已锁定：与宠物类型一起构成模板标识，不可修改'
                : '必须与安装包 package.json 的 version 完全一致（如 2.0.1）；它与宠物类型一起构成模板标识，决定激活码能用在哪一个安装包上，不是仅展示用'
            }
          >
            <Input maxLength={30} placeholder="2.0.1" disabled={!!editing?.key_locked} />
          </Form.Item>
          <Form.Item name="description" label="一句话说明">
            <Input maxLength={255} placeholder="前台卡片上显示，可留空" />
          </Form.Item>
          <Form.Item
            name="download_links"
            label="程序下载地址（网盘）"
            extra={
              <>
                每行一项：<code>名称|链接|提取码</code>，提取码可省略；也可以只贴一条链接。
                这里的地址会显示在该模板的领取页上，买家从网盘自行下载，不走本站服务器。留空则领取页提示联系卖家。
              </>
            }
          >
            <Input.TextArea
              rows={5}
              placeholder={'阿里云盘|https://www.alipan.com/s/xxxx\n百度网盘|https://pan.baidu.com/s/xxxx|y27p'}
            />
          </Form.Item>
          <Form.Item
            name="content_id"
            label="绑定内容（详情页）"
            extra="前台点击这只桌宠会打开这里选择的内容；只列出已发布且未删除的内容"
            rules={[{ required: true, message: '请选择一篇内容作为桌宠详情页' }]}
          >
            <Select
              showSearch
              placeholder="搜索并选择内容"
              filterOption={false}
              onSearch={handleContentSearch}
              options={contentOptions.map((item) => ({
                value: item.id,
                label: `#${item.id} ${item.title}`,
              }))}
            />
          </Form.Item>
          <Space size={16} style={{ width: '100%' }}>
            <Form.Item name="sort" label="排序" extra="越大越靠前" style={{ flex: 1 }}>
              <InputNumber min={0} max={9999} style={{ width: '100%' }} />
            </Form.Item>
            <Form.Item name="status" label="状态" extra="停用后前台不可见" style={{ flex: 1 }}>
              <Select options={ENABLE_OPTIONS} />
            </Form.Item>
          </Space>
        </Form>
      </Modal>
    </>
  );
}
