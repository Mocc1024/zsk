import { useCallback, useEffect, useState } from 'react';
import {
  Button, Card, Form, Input, InputNumber, List, Modal, Popconfirm, Row, Col,
  Select, Space, Statistic, Table, Tag, Typography, message,
} from 'antd';
import { EditOutlined, ExportOutlined, PlusOutlined, SearchOutlined, UndoOutlined } from '@ant-design/icons';
import { fitnessStoreApi, fitnessCourseApi, exportTaskApi } from '../../api';
import { useAuth } from '../../store/AuthContext';
import { runExport } from '../../utils/export';

/** 全民健身 - 门店管理：切换门店查看实时指标 + 门店增删改 */
export default function FitnessStore() {
  const { hasPermission } = useAuth();
  const [form] = Form.useForm();
  const [searchForm] = Form.useForm();
  const [list, setList] = useState([]);
  const [total, setTotal] = useState(0);
  const [loading, setLoading] = useState(false);
  const [query, setQuery] = useState({ page: 1, limit: 10, deleted: 0 });
  const [modalOpen, setModalOpen] = useState(false);
  const [editing, setEditing] = useState(null);
  const [submitting, setSubmitting] = useState(false);
  const [currentId, setCurrentId] = useState(null);

  const [courseForm] = Form.useForm();
  const [courseOpen, setCourseOpen] = useState(false);
  const [courseStore, setCourseStore] = useState(null);
  const [courses, setCourses] = useState([]);
  const [courseEditing, setCourseEditing] = useState(null);
  const [courseLoading, setCourseLoading] = useState(false);
  const [courseSubmitting, setCourseSubmitting] = useState(false);

  const fetchList = useCallback(async () => {
    setLoading(true);
    try {
      const res = await fitnessStoreApi.list(query);
      const rows = res.data.list || [];
      setList(rows);
      setTotal(res.data.total || 0);
      setCurrentId((prev) => (prev && rows.some((r) => r.id === prev) ? prev : rows[0]?.id ?? null));
    } catch (err) {
      // 错误提示已由请求拦截器统一处理
    } finally {
      setLoading(false);
    }
  }, [query]);

  useEffect(() => { fetchList(); }, [fetchList]);

  const current = list.find((r) => r.id === currentId);
  const metrics = current?.metrics;

  const openCreate = () => {
    setEditing(null);
    form.resetFields();
    form.setFieldsValue({ sort: 0 });
    setModalOpen(true);
  };

  const openEdit = (record) => {
    setEditing(record);
    form.setFieldsValue({
      name: record.name, address: record.address,
      sort: record.sort,
    });
    setModalOpen(true);
  };

  const handleSubmit = async () => {
    setSubmitting(true);
    try {
      const values = await form.validateFields();
      const payload = { ...values };
      if (editing) {
        await fitnessStoreApi.update(editing.id, payload);
        message.success('保存成功');
      } else {
        await fitnessStoreApi.create(payload);
        message.success('新增成功');
      }
      setModalOpen(false);
      fetchList();
    } catch (err) {
      if (err?.errorFields) return;
      // 错误提示已由请求拦截器统一处理
    } finally {
      setSubmitting(false);
    }
  };

  const handleDelete = async (id) => {
    try {
      await fitnessStoreApi.remove(id);
      message.success('删除成功');
      fetchList();
    } catch (err) {
      // 错误提示已由请求拦截器统一处理
    }
  };

  const handleRestore = async (id) => {
    try {
      await fitnessStoreApi.restore(id);
      message.success('恢复成功');
      fetchList();
    } catch (err) {
      // 错误提示已由请求拦截器统一处理
    }
  };

  const handleExportPerformance = () => {
    if (!currentId) return;
    return runExport(
      () => exportTaskApi.create({
        type: 'fitness_store_performance',
        params: { id: currentId },
        filename: '门店绩效业绩.csv',
      }),
      '门店绩效业绩.csv',
    ).catch(() => {});
  };

  const handleExportCard = () => {
    if (!currentId) return;
    return runExport(
      () => exportTaskApi.create({
        type: 'fitness_store_card',
        params: { id: currentId },
        filename: '门店会员卡业绩.csv',
      }),
      '门店会员卡业绩.csv',
    ).catch(() => {});
  };

  const loadCourses = async (storeId) => {
    if (!hasPermission('fitness.course.view')) {
      setCourses([]);
      return;
    }
    setCourseLoading(true);
    try {
      const res = await fitnessCourseApi.options(storeId);
      setCourses(res.data || []);
    } catch (err) {
      // 错误提示已由请求拦截器统一处理
    } finally {
      setCourseLoading(false);
    }
  };

  const openCourses = (record) => {
    setCourseStore(record);
    setCourseEditing(null);
    courseForm.resetFields();
    setCourseOpen(true);
    loadCourses(record.id);
  };

  const handleCourseSubmit = async () => {
    setCourseSubmitting(true);
    try {
      const { name } = await courseForm.validateFields();
      if (courseEditing) {
        await fitnessCourseApi.update(courseEditing.id, { name });
        message.success('保存成功');
      } else {
        await fitnessCourseApi.create({ store_id: courseStore.id, name });
        message.success('新增成功');
      }
      setCourseEditing(null);
      courseForm.resetFields();
      loadCourses(courseStore.id);
    } catch (err) {
      if (err?.errorFields) return;
      // 错误提示已由请求拦截器统一处理
    } finally {
      setCourseSubmitting(false);
    }
  };

  const startEditCourse = (record) => {
    setCourseEditing(record);
    courseForm.setFieldsValue({ name: record.name });
  };

  const cancelEditCourse = () => {
    setCourseEditing(null);
    courseForm.resetFields();
  };

  const handleCourseDelete = async (id) => {
    try {
      await fitnessCourseApi.remove(id);
      message.success('删除成功');
      if (courseEditing?.id === id) cancelEditCourse();
      loadCourses(courseStore.id);
    } catch (err) {
      // 错误提示已由请求拦截器统一处理
    }
  };

  return (
    <div>
      <div style={{ display: 'flex', justifyContent: 'space-between', marginBottom: 16 }}>
        <Typography.Title level={4} style={{ margin: 0 }}>门店管理</Typography.Title>
        {hasPermission('fitness.store.create') && (
          <Button type="primary" icon={<PlusOutlined />} onClick={openCreate}>新增门店</Button>
        )}
      </div>

      <Card bordered={false} style={{ marginBottom: 16 }}
        title={
          <div style={{ width: '100%', display: 'flex', alignItems: 'center', justifyContent: 'space-between', gap: 16 }}>
            <Space>
              <span>当前门店概况</span>
              <Select
                value={currentId ?? undefined}
                onChange={(value) => setCurrentId(Number(value))}
                placeholder="请选择门店"
                showSearch
                optionFilterProp="label"
                style={{ minWidth: 180 }}
                options={list.map((s) => ({ label: s.name, value: s.id }))}
              />
            </Space>
            <Space>
              <Button size="small" icon={<ExportOutlined />} onClick={handleExportPerformance}>导出全部教练绩效</Button>
              <Button size="small" icon={<ExportOutlined />} onClick={handleExportCard}>导出全部会员卡业绩</Button>
            </Space>
          </div>
        }
      >
        <Row gutter={[16, 16]}>
          <Col xs={24} sm={12} md={6}><Statistic title="会员卡总业绩" value={metrics?.performance?.card?.total || 0} precision={2} prefix="¥" /></Col>
          <Col xs={24} sm={12} md={6}><Statistic title="会员卡今年业绩" value={metrics?.performance?.card?.year || 0} precision={2} prefix="¥" /></Col>
          <Col xs={24} sm={12} md={6}><Statistic title="会员卡本月业绩" value={metrics?.performance?.card?.month || 0} precision={2} prefix="¥" /></Col>
          <Col xs={24} sm={12} md={6}><Statistic title="会员卡今日业绩" value={metrics?.performance?.card?.today || 0} precision={2} prefix="¥" /></Col>
          <Col xs={24} sm={12} md={6}><Statistic title="教练绩效总业绩" value={metrics?.performance?.coach?.total || 0} precision={2} prefix="¥" /></Col>
          <Col xs={24} sm={12} md={6}><Statistic title="教练绩效今年业绩" value={metrics?.performance?.coach?.year || 0} precision={2} prefix="¥" /></Col>
          <Col xs={24} sm={12} md={6}><Statistic title="教练绩效本月业绩" value={metrics?.performance?.coach?.month || 0} precision={2} prefix="¥" /></Col>
          <Col xs={24} sm={12} md={6}><Statistic title="教练绩效今日业绩" value={metrics?.performance?.coach?.today || 0} precision={2} prefix="¥" /></Col>
          <Col xs={24} sm={12} md={6}><Statistic title="已上课时" value={metrics?.lesson_done || 0} suffix="次" /></Col>
          <Col xs={24} sm={12} md={6}><Statistic title="待上课时" value={metrics?.lesson_pending || 0} suffix="次" /></Col>
          <Col xs={24} sm={8} md={4}><Statistic title="会员数" value={metrics?.member_count || 0} /></Col>
          <Col xs={24} sm={8} md={4}><Statistic title="教练数" value={metrics?.coach_count || 0} /></Col>
          <Col xs={24} sm={8} md={4}><Statistic title="企业数" value={metrics?.enterprise_count || 0} /></Col>
        </Row>
      </Card>

      <Card bordered={false} style={{ marginBottom: 16 }}>
        <Form form={searchForm} layout="inline" initialValues={{ deleted: 0 }}
          onFinish={(v) => setQuery((p) => ({ ...p, page: 1, keyword: v.keyword || undefined, deleted: v.deleted }))} style={{ rowGap: 12 }}>
          <Form.Item name="keyword">
            <Input allowClear prefix={<SearchOutlined />} placeholder="门店名称 / 地址" style={{ width: 240 }} />
          </Form.Item>
          <Form.Item name="deleted">
            <Select placeholder="状态" style={{ width: 130 }}
              options={[{ label: '启用', value: 0 }, { label: '禁用', value: 1 }]} />
          </Form.Item>
          <Form.Item>
            <Space>
              <Button type="primary" htmlType="submit">查询</Button>
              <Button onClick={() => { searchForm.resetFields(); setQuery({ page: 1, limit: query.limit, deleted: 0 }); }}>重置</Button>
            </Space>
          </Form.Item>
        </Form>
      </Card>

      <Card bordered={false}>
        <Table
          rowKey="id"
          loading={loading}
          dataSource={list}
          scroll={{ x: 900 }}
          pagination={{
            current: query.page, pageSize: query.limit, total,
            showTotal: (t) => `共 ${t} 条`,
            onChange: (page, limit) => setQuery((p) => ({ ...p, page, limit })),
          }}
          onRow={(record) => ({ onClick: () => setCurrentId(record.id) })}
          columns={[
            { title: 'ID', dataIndex: 'id', width: 70 },
            { title: '门店名称', dataIndex: 'name', width: 160 },
            { title: '地址', dataIndex: 'address', ellipsis: true },
            { title: '排序', dataIndex: 'sort', width: 80 },
            {
              title: '状态', dataIndex: 'status', width: 90,
              render: (_, record) => record.delete_time
                ? <Tag color="red">禁用</Tag>
                : <Tag color="green">启用</Tag>,
            },
            {
              title: '操作', key: 'action', width: 240, fixed: 'right',
              render: (_, record) => (
                <Space size={4}>
                  {record.delete_time ? (hasPermission('fitness.store.delete') && (
                    <Popconfirm title="确认恢复该门店？" onConfirm={() => handleRestore(record.id)}>
                      <Button type="link" size="small" icon={<UndoOutlined />} onClick={(e) => e.stopPropagation()}>恢复</Button>
                    </Popconfirm>
                  )) : (
                    <>
                      {hasPermission('fitness.store.update') && (
                        <Button type="link" size="small" icon={<EditOutlined />} onClick={(e) => { e.stopPropagation(); openEdit(record); }}>编辑</Button>
                      )}
                      {hasPermission('fitness.store.course') && (
                        <Button type="link" size="small" onClick={(e) => { e.stopPropagation(); openCourses(record); }}>课程类型</Button>
                      )}
                      {hasPermission('fitness.store.delete') && (
                        <Popconfirm title="确认删除该门店？存在关联档案时将被拒绝" onConfirm={() => handleDelete(record.id)}>
                          <Button type="link" size="small" danger onClick={(e) => e.stopPropagation()}>删除</Button>
                        </Popconfirm>
                      )}
                    </>
                  )}
                </Space>
              ),
            },
          ]}
        />
      </Card>

      <Modal
        title={editing ? '编辑门店' : '新增门店'}
        open={modalOpen}
        onCancel={() => setModalOpen(false)}
        onOk={handleSubmit}
        confirmLoading={submitting}
        okText="保存" cancelText="取消"
        width={520} destroyOnClose
      >
        <Form form={form} layout="vertical" preserve={false}>
          <Form.Item name="name" label="门店名称" rules={[{ required: true, message: '请输入门店名称' }]}>
            <Input placeholder="如：XX健身·中心店" />
          </Form.Item>
          <Form.Item name="address" label="门店地址"><Input placeholder="选填" /></Form.Item>
          <Form.Item name="sort" label="排序"><InputNumber min={0} style={{ width: '100%' }} /></Form.Item>
        </Form>
      </Modal>

      {/* 门店课程类型：填写课程名称，删除后历史业务记录保留名称快照 */}
      <Modal title={`课程类型 - ${courseStore?.name || ''}`} open={courseOpen}
        onCancel={() => setCourseOpen(false)} footer={null} width={520} destroyOnClose>
        {!hasPermission('fitness.course.view') && (
          <Typography.Text type="warning" style={{ display: 'block', marginBottom: 8 }}>
            无查看课程类型权限，无法维护课程类型
          </Typography.Text>
        )}
        <Form form={courseForm} layout="inline" onFinish={handleCourseSubmit} style={{ marginBottom: 16 }}>
          <Form.Item name="name" rules={[{ required: true, message: '请输入课程名称' }]} style={{ flex: 1 }}>
            <Input placeholder="请输入课程名称" maxLength={100} onPressEnter={(e) => { e.preventDefault(); courseForm.submit(); }} />
          </Form.Item>
          <Form.Item style={{ marginBottom: 0 }}>
            <Space>
              <Button type="primary" htmlType="submit" loading={courseSubmitting}>{courseEditing ? '保存' : '添加'}</Button>
              {courseEditing && <Button onClick={cancelEditCourse}>取消</Button>}
            </Space>
          </Form.Item>
        </Form>
        <List
          loading={courseLoading}
          dataSource={courses}
          locale={{ emptyText: '暂无课程类型，请在上方添加' }}
          renderItem={(item) => (
            <List.Item actions={[
              <Button type="link" size="small" icon={<EditOutlined />} onClick={() => startEditCourse(item)}>编辑</Button>,
              <Popconfirm title="确认删除该课程类型？历史业务记录仍保留原课程名称" onConfirm={() => handleCourseDelete(item.id)}>
                <Button type="link" size="small" danger>删除</Button>
              </Popconfirm>,
            ]}>
              <List.Item.Meta title={item.name} />
            </List.Item>
          )}
        />
      </Modal>
    </div>
  );
}
