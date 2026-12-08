import { useCallback, useEffect, useState } from 'react';
import {
  Button, Card, DatePicker, Empty, Form, Input, InputNumber, Modal, Popconfirm, Select,
  Space, Spin, Statistic, Table, Tag, Typography, Upload, message, Drawer, List, Transfer, Image,
} from 'antd';
import { EditOutlined, PlusOutlined, SearchOutlined, InboxOutlined, UndoOutlined, ExportOutlined } from '@ant-design/icons';
import dayjs from 'dayjs';
import { fitnessCoachApi, fitnessStoreApi, fitnessCourseApi, uploadApi, fitnessBookingApi, exportTaskApi } from '../../api';
import { useAuth } from '../../store/AuthContext';
import { CoverUpload } from '../../components/UploadFile';
import { runExport } from '../../utils/export';

const fmt = 'YYYY-MM-DD HH:mm:ss';

/** 证书照片多图上传 */
function CertificateUpload({ value = [], onChange }) {
  const [uploading, setUploading] = useState(false);
  return (
    <div>
      <Upload
        listType="picture-card"
        showUploadList={false}
        accept=".jpg,.jpeg,.png,.gif,.webp,.bmp"
        beforeUpload={async (file) => {
          if (file.size > 5 * 1024 * 1024) { message.error('图片不能超过 5MB'); return false; }
          const fd = new FormData();
          fd.append('file', file);
          fd.append('folder', 'fitness/certificate');
          setUploading(true);
          try {
            const res = await uploadApi.image(fd);
            onChange([...(value || []), res.data.url]);
            message.success('证书照片已上传');
          } catch (e) {
            // 错误提示已由请求拦截器统一处理
          }
          finally { setUploading(false); }
          return false;
        }}
      >
        <div><InboxOutlined /><div style={{ marginTop: 4 }}>{uploading ? '上传中' : '上传'}</div></div>
      </Upload>
      <Space wrap size={8} style={{ marginTop: 8 }}>
        {(value || []).map((url, idx) => (
          <div key={`${url}-${idx}`} style={{ position: 'relative' }}>
            <Image src={url} width={80} height={80} style={{ objectFit: 'cover', borderRadius: 6 }} />
            <Button
              type="link" size="small" danger
              style={{ position: 'absolute', top: -6, right: -6, padding: 0, background: '#fff', borderRadius: '50%' }}
              onClick={() => onChange(value.filter((_, i) => i !== idx))}
            >×</Button>
          </div>
        ))}
      </Space>
    </div>
  );
}

/** 全民健身 - 教练管理 */
export default function FitnessCoach() {
  const { hasPermission } = useAuth();
  const [form] = Form.useForm();
  const [perfForm] = Form.useForm();
  const [bindForm] = Form.useForm();
  const [searchForm] = Form.useForm();

  const [list, setList] = useState([]);
  const [total, setTotal] = useState(0);
  const [loading, setLoading] = useState(false);
  const [query, setQuery] = useState({ page: 1, limit: 10, status: 1 });

  const [coachLessonOpen, setCoachLessonOpen] = useState(false);
  const [coachLessonTitle, setCoachLessonTitle] = useState('');
  const [coachLessonRows, setCoachLessonRows] = useState([]);
  const [coachLessonLoading, setCoachLessonLoading] = useState(false);

  const [stores, setStores] = useState([]);
  const [modalOpen, setModalOpen] = useState(false);
  const [editing, setEditing] = useState(null);
  const [submitting, setSubmitting] = useState(false);

  const [bindOpen, setBindOpen] = useState(false);
  const [bindCoach, setBindCoach] = useState(null);
  const [bindSubmitting, setBindSubmitting] = useState(false);
  const [bindLoading, setBindLoading] = useState(false);
  const [bindKeyword, setBindKeyword] = useState('');
  const [studentPool, setStudentPool] = useState([]);
  const [selectedStudents, setSelectedStudents] = useState([]);

  const [perfOpen, setPerfOpen] = useState(false);
  const [perfCoach, setPerfCoach] = useState(null);
  const [perfList, setPerfList] = useState([]);
  const [perfTotal, setPerfTotal] = useState(0);
  const [perfLoading, setPerfLoading] = useState(false);
  const [perfSubmitting, setPerfSubmitting] = useState(false);
  const [perfDrawerOpen, setPerfDrawerOpen] = useState(false);
  const [perfStudents, setPerfStudents] = useState([]);
  const [perfCourses, setPerfCourses] = useState([]);

  const [bookingCoach, setBookingCoach] = useState(null);
  const [bookingDrawerOpen, setBookingDrawerOpen] = useState(false);
  const [bookingRecords, setBookingRecords] = useState([]);
  const [bookingTotal, setBookingTotal] = useState(0);
  const [bookingLoading, setBookingLoading] = useState(false);

  const fetchList = useCallback(async () => {
    setLoading(true);
    try {
      const res = await fitnessCoachApi.list(query);
      setList(res.data.list || []);
      setTotal(res.data.total || 0);
    } catch (err) {
      // 错误提示已由请求拦截器统一处理
    } finally { setLoading(false); }
  }, [query]);

  const openCoachLessons = async (record, type) => {
    setCoachLessonTitle(`${record.name} - ${type === 'done' ? '已上课时' : '剩余课时'}`);
    setCoachLessonOpen(true);
    setCoachLessonLoading(true);
    try {
      const res = await fitnessCoachApi.lessonDetail(record.id);
      setCoachLessonRows(res.data[type] || []);
    } catch (err) {
      // 错误提示已由请求拦截器统一处理
    } finally {
      setCoachLessonLoading(false);
    }
  };

  useEffect(() => { fetchList(); }, [fetchList]);
  useEffect(() => { fitnessStoreApi.options().then((r) => setStores(r.data || [])).catch(() => {}); }, []);

  const fetchPerfList = useCallback(async (coachId) => {
    setPerfLoading(true);
    try {
      const res = await fitnessCoachApi.performanceList(coachId, { limit: 200 });
      setPerfList(res.data.list || []);
      setPerfTotal(Number(res.data.total || 0));
    } catch (err) {
      // 错误提示已由请求拦截器统一处理
    } finally {
      setPerfLoading(false);
    }
  }, []);

  const loadStudents = async (coachId = 0, keyword = '') => {
    setBindLoading(true);
    try {
      const res = await fitnessCoachApi.students({ keyword, bound_coach_id: coachId || undefined });
      const rows = res.data || [];
      setStudentPool((prev) => {
        const items = new Map();
        (prev || []).forEach((item) => items.set(item.key, item));
        rows.forEach((m) => {
          const boundHere = (m.coach_ids || []).map(Number).includes(Number(coachId));
          const remaining = Number(m.remaining_by_coach?.[coachId] ?? 0);
          const locked = boundHere && remaining > 0;
          const coachNames = Array.isArray(m.coach_names) ? m.coach_names : [];
          items.set(m.id, {
            key: m.id,
            disabled: locked,
            title: `${m.name}（${m.mobile || '无手机号'}）${coachNames.length ? ` · 已绑定：${coachNames.join('、')}` : ''}${locked ? ` · 剩余 ${remaining} 次，不可解绑` : ''}`,
          });
        });
        return [...items.values()];
      });
      return rows;
    } catch (err) {
      // 错误提示已由请求拦截器统一处理
      return [];
    } finally {
      setBindLoading(false);
    }
  };

  const openCreate = () => {
    setEditing(null);
    form.resetFields();
    form.setFieldsValue({ certificates: [], avatar: '', birth_date: null });
    setModalOpen(true);
  };

  const openEdit = async (record) => {
    setEditing(record);
    try {
      const res = await fitnessCoachApi.detail(record.id);
      const d = res.data;
      form.setFieldsValue({
        name: d.name, mobile: d.mobile, avatar: d.avatar,
        birth_date: d.birth_date ? dayjs(d.birth_date) : null,
        store_id: d.store_id || undefined,
        bio: d.bio, certificates: d.certificates || [],
      });
      setModalOpen(true);
    } catch (err) {
      // 错误提示已由请求拦截器统一处理
    }
  };

  const handleSubmit = async () => {
    setSubmitting(true);
    try {
      const values = await form.validateFields();
      const payload = {
        ...values,
        birth_date: values.birth_date ? values.birth_date.format('YYYY-MM-DD') : '',
      };
      if (editing) {
        await fitnessCoachApi.update(editing.id, payload);
        message.success('保存成功');
      } else {
        const res = await fitnessCoachApi.create(payload);
        message.success(res.msg || '加入成功');
        if (res.data?.initial_password) {
          Modal.success({
            title: '初始登录密码',
            content: `已为 ${values.name || '该教练'} 生成随机初始密码：${res.data.initial_password}。请保存并转告本人，关闭后不再显示。`,
          });
        }
      }
      setModalOpen(false);
      fetchList();
    } catch (err) {
      if (err?.errorFields) return;
      // 错误提示已由请求拦截器统一处理
    } finally { setSubmitting(false); }
  };

  const handleStudentSearch = async () => {
    if (!bindCoach) return;
    await loadStudents(bindCoach.id, bindKeyword.trim());
  };

  const openBind = async (record) => {
    setBindCoach(record);
    bindForm.resetFields();
    setBindKeyword('');
    setStudentPool([]);
    const rows = await loadStudents(record.id);
    const bound = (rows || []).filter((m) => (m.coach_ids || []).map(Number).includes(Number(record.id))).map((m) => m.id);
    bindForm.setFieldsValue({ member_ids: bound });
    setSelectedStudents(bound);
    setBindOpen(true);
  };

  const handleBind = async () => {
    setBindSubmitting(true);
    try {
      const values = await bindForm.validateFields();
      await fitnessCoachApi.bindStudents(bindCoach.id, values.member_ids || []);
      message.success('绑定成功');
      setBindOpen(false);
      fetchList();
    } catch (err) {
      if (err?.errorFields) return;
      // 错误提示已由请求拦截器统一处理
    } finally {
      setBindSubmitting(false);
    }
  };

  const openPerf = async (record) => {
    setPerfCoach(record);
    perfForm.resetFields();
    perfForm.setFieldsValue({ perf_date: dayjs() });
    setPerfLoading(true);
    try {
      const canViewCourses = hasPermission('fitness.course.view');
      const [studentRes, courseRes] = await Promise.all([
        fitnessCoachApi.boundStudents(record.id),
        record.store_id && canViewCourses ? fitnessCourseApi.options(record.store_id) : Promise.resolve({ data: [] }),
      ]);
      setPerfStudents(studentRes.data || []);
      setPerfCourses(courseRes.data || []);
      setPerfOpen(true);
    } catch (err) {
      // 错误提示已由请求拦截器统一处理
    } finally {
      setPerfLoading(false);
    }
  };

  const handlePerf = async () => {
    setPerfSubmitting(true);
    try {
      const values = await perfForm.validateFields();
      const res = await fitnessCoachApi.performance(perfCoach.id, {
        member_id: values.member_id,
        course_id: values.course_id,
        perf_date: values.perf_date.format(fmt),
        amount: values.amount,
        lessons: values.lessons,
      });
      message.success(res.msg || '保存成功');
      setPerfOpen(false);
      fetchPerfList(perfCoach.id);
      fetchList();
    } catch (err) {
      if (err?.errorFields) return;
      // 错误提示已由请求拦截器统一处理
    } finally {
      setPerfSubmitting(false);
    }
  };

  const handleResign = async (record) => {
    try {
      const res = await fitnessCoachApi.resign(record.id);
      message.success(res.msg || '离职办理成功');
      fetchList();
    } catch (err) {
      // 错误提示已由请求拦截器统一处理
    }
  };

  const handleRestore = async (id) => {
    try {
      const res = await fitnessCoachApi.restore(id);
      message.success(res.msg || '恢复成功');
      fetchList();
    } catch (err) {
      // 错误提示已由请求拦截器统一处理
    }
  };

  const handleReverse = async (id) => {
    try {
      const res = await fitnessCoachApi.performanceReverse(id);
      message.success(res.msg || '已冲销');
      fetchPerfList(perfCoach.id);
      fetchList();
    } catch (err) {
      // 错误提示已由请求拦截器统一处理
    }
  };

  const handleExportPerf = () => {
    if (!perfCoach) return;
    return runExport(
      () => exportTaskApi.create({
        type: 'fitness_coach_performance',
        params: { id: perfCoach.id },
        filename: '绩效记录.csv',
      }),
      '绩效记录.csv',
    ).catch(() => {});
  };

  const handleExportList = () => {
    const params = { ...query };
    delete params.page;
    delete params.limit;
    return runExport(
      () => exportTaskApi.create({ type: 'fitness_coach_list', params, filename: '教练列表.csv' }),
      '教练列表.csv',
    ).catch(() => {});
  };

  const fetchBookingList = async (coachId) => {
    setBookingLoading(true);
    try {
      const res = await fitnessBookingApi.listByCoach(coachId, { limit: 200 });
      setBookingRecords(res.data?.list || []);
      setBookingTotal(Number(res.data?.total || 0));
    } catch (err) {
      // 错误提示已由请求拦截器统一处理
    } finally {
      setBookingLoading(false);
    }
  };

  const openBookingDrawer = async (record) => {
    setBookingCoach(record);
    setBookingDrawerOpen(true);
    await fetchBookingList(record.id);
  };

  const handleBookingCancel = async (id) => {
    try {
      const res = await fitnessBookingApi.cancel(id);
      message.success(res.msg || '已取消预约');
      if (bookingCoach) await fetchBookingList(bookingCoach.id);
    } catch (err) {
      // 错误提示已由请求拦截器统一处理
    }
  };

  const handleExportBookings = () => {
    if (!bookingCoach) return;
    return runExport(
      () => exportTaskApi.create({
        type: 'fitness_booking',
        params: { coach_id: bookingCoach.id },
        filename: `约课记录_${bookingCoach.name}.csv`,
      }),
      `约课记录_${bookingCoach.name}.csv`,
    ).catch(() => {});
  };

  const groupedBookings = () => {
    const today = dayjs().format('YYYY-MM-DD');
    const tomorrow = dayjs().add(1, 'day').format('YYYY-MM-DD');
    const groups = [
      { key: 'today', title: '今天', color: 'blue', items: [] },
      { key: 'tomorrow', title: '明天', color: 'green', items: [] },
      { key: 'future', title: '之后', color: 'cyan', items: [] },
      { key: 'past', title: '历史预约', color: 'default', items: [] },
      { key: 'cancelled', title: '已取消', color: 'default', items: [] },
    ];
    bookingRecords.forEach((r) => {
      if (r.cancelled) { groups[4].items.push(r); return; }
      const d = String(r.start_time || '').slice(0, 10);
      if (d === today) groups[0].items.push(r);
      else if (d === tomorrow) groups[1].items.push(r);
      else if (d > today) groups[2].items.push(r);
      else groups[3].items.push(r);
    });
    return groups.filter((g) => g.items.length > 0);
  };

  const bookingGroups = groupedBookings();

  return (
    <div>
      <div style={{ display: 'flex', justifyContent: 'space-between', marginBottom: 16 }}>
        <Typography.Title level={4} style={{ margin: 0 }}>教练管理</Typography.Title>
        <Space>
          {hasPermission('fitness.coach.list') && (
            <Button icon={<ExportOutlined />} onClick={handleExportList}>导出Excel</Button>
          )}
          {hasPermission('fitness.coach.create') && (
            <Button type="primary" icon={<PlusOutlined />} onClick={openCreate}>加入教练</Button>
          )}
        </Space>
      </div>

      <Card bordered={false} style={{ marginBottom: 16 }}>
        <Form form={searchForm} layout="inline" initialValues={{ status: 1 }}
          onFinish={(v) => setQuery((p) => ({ ...p, page: 1, keyword: v.keyword || undefined, store_id: v.store_id, status: v.status }))} style={{ rowGap: 12 }}>
          <Form.Item name="keyword"><Input allowClear prefix={<SearchOutlined />} placeholder="姓名 / 手机号" style={{ width: 220 }} /></Form.Item>
          <Form.Item name="store_id">
            <Select allowClear placeholder="全部门店" style={{ width: 170 }}
              options={stores.map((s) => ({ label: s.name, value: s.id }))} />
          </Form.Item>
          <Form.Item name="status">
            <Select placeholder="状态" style={{ width: 130 }}
              options={[{ label: '在职', value: 1 }, { label: '离职', value: 2 }]} />
          </Form.Item>
          <Form.Item><Space>
            <Button type="primary" htmlType="submit">查询</Button>
            <Button onClick={() => { searchForm.resetFields(); setQuery({ page: 1, limit: query.limit, status: 1 }); }}>重置</Button>
          </Space></Form.Item>
        </Form>
      </Card>

      <Card bordered={false}>
        <Table
          rowKey="id" loading={loading} dataSource={list} scroll={{ x: 1370 }}
          pagination={{
            current: query.page, pageSize: query.limit, total, showTotal: (t) => `共 ${t} 条`,
            onChange: (page, limit) => setQuery((p) => ({ ...p, page, limit })),
          }}
          columns={[
            { title: 'ID', dataIndex: 'id', width: 70 },
            { title: '姓名', dataIndex: 'name', width: 110 },
            { title: '手机号', dataIndex: 'mobile', width: 130 },
            { title: '出生日期', dataIndex: 'birth_date', width: 120 },
            { title: '门店', dataIndex: 'store_name', width: 130 },
            { title: '学员数', dataIndex: 'student_count', width: 90, align: 'right' },
            {
              title: '剩余课时', dataIndex: 'lesson_pending', width: 110, align: 'right',
              render: (v, record) => (
                <Tag color="blue" style={{ cursor: 'pointer', margin: 0 }}
                  onClick={(e) => { e.stopPropagation(); openCoachLessons(record, 'remaining'); }}>
                  {v || 0} 次
                </Tag>
              ),
            },
            {
              title: '已上课时', dataIndex: 'lesson_done', width: 110, align: 'right',
              render: (v, record) => (
                <Tag style={{ cursor: 'pointer', margin: 0 }}
                  onClick={(e) => { e.stopPropagation(); openCoachLessons(record, 'done'); }}>
                  {v || 0} 次
                </Tag>
              ),
            },
            {
              title: '证书', dataIndex: 'certificates', width: 90,
              render: (urls) => <Image.PreviewGroup>{(urls || []).slice(0, 3).map((u, i) => <Image key={i} src={u} width={36} height={36} style={{ objectFit: 'cover', borderRadius: 4, marginRight: 4 }} />)}</Image.PreviewGroup>,
            },
            {
              title: '状态', dataIndex: 'status', width: 90,
              render: (v) => <Tag color={Number(v) === 1 ? 'green' : 'default'}>{Number(v) === 1 ? '在职' : '离职'}</Tag>,
            },
            {
              title: '操作', key: 'action', width: 320, fixed: 'right',
              render: (_, record) => {
                const active = Number(record.status) === 1 && record.status_text !== '离职';
                return (
                  <Space size={2} wrap>
                    {hasPermission('fitness.coach.update') && <Button type="link" size="small" icon={<EditOutlined />} onClick={() => openEdit(record)}>编辑</Button>}
                    {active && hasPermission('fitness.coach.bind-students') && <Button type="link" size="small" onClick={() => openBind(record)}>绑定学员</Button>}
                    {hasPermission('fitness.coach.performance') && <>
                      {active && <Button type="link" size="small" onClick={() => openPerf(record)}>新增绩效</Button>}
                      <Button type="link" size="small" onClick={async () => { setPerfCoach(record); await fetchPerfList(record.id); setPerfDrawerOpen(true); }}>绩效记录</Button>
                    </>}
                    {hasPermission('fitness.booking.list') && (
                      <Button type="link" size="small" onClick={() => openBookingDrawer(record)}>约课情况</Button>
                    )}
                    {active && hasPermission('fitness.coach.resign') && (
                      <Popconfirm title="确认办理离职？名下若有学员存在未上完课程将被拒绝；其余学员随离职自动解绑" onConfirm={() => handleResign(record)}>
                        <Button type="link" size="small" danger>离职</Button>
                      </Popconfirm>
                    )}
                    {!active && hasPermission('fitness.coach.resign') && (
                      <Popconfirm title="确认恢复该教练为在职？" onConfirm={() => handleRestore(record.id)}>
                        <Button type="link" size="small" icon={<UndoOutlined />}>恢复</Button>
                      </Popconfirm>
                    )}
                  </Space>
                );
              },
            },
          ]}
        />
      </Card>

      {/* 新增/编辑教练 */}
      <Modal title={editing ? '编辑教练' : '加入教练'} open={modalOpen} onCancel={() => setModalOpen(false)}
        onOk={handleSubmit} confirmLoading={submitting} okText="保存" cancelText="取消" width={620} destroyOnClose>
        <Form form={form} layout="vertical" preserve={false}>
          <Form.Item name="name" label="姓名" rules={[{ required: true, message: '请输入姓名' }]}><Input /></Form.Item>
          <Form.Item name="mobile" label="手机号" rules={[{ required: true, message: '请输入手机号' }, { pattern: /^1\d{10}$/, message: '请输入 11 位手机号' }]}
            extra={editing ? '修改手机号只影响档案，不影响前台登录' : '创建时将随机生成初始登录密码'}>
            <Input />
          </Form.Item>
          <Form.Item name="avatar" label="头像"><CoverUpload folder="fitness/avatar" /></Form.Item>
          <Form.Item name="birth_date" label="出生日期"><DatePicker style={{ width: '100%' }} picker="date" /></Form.Item>
          <Form.Item name="store_id" label="绑定门店" rules={[{ required: true, message: '请选择门店' }]}
            extra={editing && !hasPermission('fitness.coach.bind-store') ? '无门店变更权限，仅可查看' : undefined}>
            <Select placeholder="请选择门店"
              disabled={Boolean(editing) && !hasPermission('fitness.coach.bind-store')}
              options={stores.map((s) => ({ label: s.name, value: s.id }))} />
          </Form.Item>
          <Form.Item name="bio" label="个人介绍"><Input.TextArea rows={3} /></Form.Item>
          <Form.Item name="certificates" label="证书照片"><CertificateUpload /></Form.Item>
        </Form>
      </Modal>

      {/* 绑定学员 */}
      <Modal title="绑定学员" open={bindOpen} onCancel={() => setBindOpen(false)}
        className="resizable-bind-modal"
        onOk={handleBind} confirmLoading={bindSubmitting} okText="保存" cancelText="取消" width={1080} destroyOnClose>
        <Spin spinning={bindLoading}>
        <Form form={bindForm} layout="vertical" preserve={false}>
          <Input.Search allowClear placeholder="搜索姓名 / 手机号" value={bindKeyword}
            onChange={(e) => setBindKeyword(e.target.value)} onSearch={handleStudentSearch}
            style={{ width: 320, marginBottom: 8 }} />
          {studentPool.length >= 200 && (
            <Typography.Text type="warning" style={{ display: 'block', marginBottom: 8 }}>
              仅显示前 200 条筛选结果，已绑定学员会全部显示；可输入姓名 / 手机号搜索更多
            </Typography.Text>
          )}
          <Form.Item name="member_ids" label="学员列表（一个学员可绑定多个教练，允许选择已被其他教练绑定的学员）">
            <Transfer
              dataSource={studentPool}
              targetKeys={selectedStudents}
              onChange={(keys) => { setSelectedStudents(keys); bindForm.setFieldsValue({ member_ids: keys }); }}
              render={(item) => item.title}
              listStyle={{ height: '100%' }}
              titles={['可绑定', '已绑定']}
              showSearch
            />
          </Form.Item>
        </Form>
        </Spin>
      </Modal>

      {/* 新增绩效弹框（必填，单选学员） */}
      <Modal title="新增绩效" open={perfOpen} onCancel={() => setPerfOpen(false)}
        onOk={handlePerf} confirmLoading={perfSubmitting} okText="保存" cancelText="取消" width={520} destroyOnClose>
        <Form form={perfForm} layout="vertical" preserve={false}>
          <Form.Item name="perf_date" label="选择日期时间" rules={[{ required: true, message: '请选择日期时间' }]}>
            <DatePicker showTime format={fmt} style={{ width: '100%' }} />
          </Form.Item>
          <Form.Item name="member_id" label="选择学员（仅该教练名下已绑定学员）"
            extra={perfStudents.length === 0 ? '该教练暂未绑定学员，请先在「绑定学员」中绑定' : undefined}
            rules={[{ required: true, message: '请选择学员' }]}>
            <Select placeholder="请选择学员" showSearch disabled={perfStudents.length === 0} loading={perfLoading}
              options={perfStudents.map((m) => ({ label: `${m.name}（${m.mobile || '无手机号'}）`, value: m.id }))} />
          </Form.Item>
          <Form.Item name="course_id" label="课程类型（该教练绑定门店）"
            extra={!hasPermission('fitness.course.view')
              ? '无查看课程类型权限，请联系管理员'
              : (perfCourses.length === 0 ? '该门店暂未维护课程类型，请先在「门店管理 → 课程类型」中添加' : undefined)}
            rules={[{ required: true, message: '请选择课程类型' }]}>
            <Select placeholder="请选择课程类型" showSearch optionFilterProp="label"
              disabled={!hasPermission('fitness.course.view') || perfCourses.length === 0} loading={perfLoading}
              options={perfCourses.map((c) => ({ label: c.name, value: c.id }))} />
          </Form.Item>
          <Form.Item name="amount" label="金额" rules={[{ required: true, message: '请输入金额' }]}>
            <InputNumber min={0.01} precision={2} style={{ width: '100%' }} prefix="¥" />
          </Form.Item>
          <Form.Item name="lessons" label="课时（次数）" rules={[{ required: true, message: '请输入课时次数' }]}>
            <InputNumber min={1} precision={0} style={{ width: '100%' }} addonAfter="次" />
          </Form.Item>
        </Form>
      </Modal>

      <Modal title={coachLessonTitle} open={coachLessonOpen} onCancel={() => setCoachLessonOpen(false)}
        footer={null} width={520} destroyOnClose>
        <Table
          rowKey="course_id"
          size="small"
          loading={coachLessonLoading}
          dataSource={coachLessonRows}
          pagination={false}
          locale={{ emptyText: '暂无课程明细' }}
          columns={[
            { title: '课程名称', dataIndex: 'course_name', render: (v) => v || '—' },
            { title: '次数', dataIndex: 'count', width: 100, align: 'right', render: (v) => `${v} 次` },
          ]}
        />
      </Modal>

      {/* 绩效记录抽屉 */}
      <Drawer title={`绩效记录 - ${perfCoach?.name || ''}`} open={perfDrawerOpen} onClose={() => setPerfDrawerOpen(false)} width={720}
        extra={hasPermission('fitness.coach.performance') && (
          <Button size="small" icon={<ExportOutlined />} onClick={handleExportPerf}>导出Excel</Button>
        )}>
        {perfTotal > perfList.length && (
          <Typography.Text type="warning" style={{ display: 'block', marginBottom: 12 }}>
            仅显示前 200 条，完整数据请导出
          </Typography.Text>
        )}
        <List
          loading={perfLoading}
          dataSource={perfList}
          locale={{ emptyText: '暂无绩效记录' }}
          renderItem={(item) => {
            const isReversal = Number(item.reverse_of || 0) > 0 || Number(item.amount) < 0;
            const isReversed = item.is_reversed !== undefined ? Boolean(item.is_reversed) : isReversal;
            return (
              <List.Item
                style={isReversed
                  ? { background: '#fafafa', borderLeft: '3px solid #d9d9d9', paddingLeft: 12, borderRadius: 4 }
                  : isReversal
                    ? { background: '#f7f4ef', borderLeft: '3px solid #c9a45c', paddingLeft: 12, borderRadius: 4 }
                    : undefined}
                actions={[
                  isReversal ? (
                    <Tag color="orange">冲销记录</Tag>
                  ) : isReversed ? (
                    <Tag>已冲销</Tag>
                  ) : hasPermission('fitness.coach.performance') ? (
                    <Popconfirm title="确认冲销？将同步扣回该学员课时，余额不足时会被拒绝" onConfirm={() => handleReverse(item.id)}>
                      <Button type="link" size="small" danger>冲销</Button>
                    </Popconfirm>
                  ) : null,
                ]}
              >
                <List.Item.Meta
                  title={<span>{item.member_name} · ¥{Number(item.amount).toFixed(2)} · {item.lessons} 次</span>}
                  description={`门店：${item.store_name || '未知门店'}　课程：${item.course_name || '-'}　日期：${item.perf_date}　录入：${item.create_time}${isReversed ? `　冲销记录 #${item.reversal_id}` : ''}${isReversal ? `　被冲销绩效 #${item.reverse_of}` : ''}`}
                />
              </List.Item>
            );
          }}
        />
      </Drawer>

      {/* 约课情况抽屉：按时间远近分组，越近越显眼，支持导出 */}
      <Drawer title={`约课情况 - ${bookingCoach?.name || ''}`} open={bookingDrawerOpen}
        onClose={() => setBookingDrawerOpen(false)} width={820}
        extra={hasPermission('fitness.booking.list') && (
          <Button size="small" icon={<ExportOutlined />} onClick={handleExportBookings}>导出Excel</Button>
        )}>
        {bookingTotal > bookingRecords.length && (
          <Typography.Text type="warning" style={{ display: 'block', marginBottom: 12 }}>
            仅显示前 200 条，完整数据请导出
          </Typography.Text>
        )}
        <Spin spinning={bookingLoading} style={{ display: 'block', marginBottom: 8 }} />
        <div style={{ display: 'flex', gap: 32, marginBottom: 20, padding: '12px 16px', background: '#fafafa', borderRadius: 8 }}>
          <Statistic title="有预约" value={bookingRecords.filter((r) => !r.cancelled && !r.consumed).length} suffix="条"
            valueStyle={{ color: '#1677ff', fontSize: 22 }} />
          <Statistic title="已消课" value={bookingRecords.filter((r) => !r.cancelled && r.consumed).length} suffix="条"
            valueStyle={{ color: '#fa8c16', fontSize: 22 }} />
          <Statistic title="已取消" value={bookingRecords.filter((r) => r.cancelled).length} suffix="条"
            valueStyle={{ color: '#999', fontSize: 22 }} />
        </div>
        {bookingGroups.length === 0 && <Empty description="暂无预约记录" />}
        {bookingGroups.map((group) => (
          <div key={group.key} style={{ marginBottom: 20 }}>
            <div style={{ display: 'flex', alignItems: 'center', gap: 8, marginBottom: 8,
              borderLeft: `3px solid ${group.color === 'default' ? '#d9d9d9' : group.color === 'blue' ? '#1677ff' : group.color === 'green' ? '#52c41a' : '#13c2c2'}`,
              paddingLeft: 8 }}>
              <Typography.Text strong style={{ fontSize: 15 }}>{group.title}</Typography.Text>
              <Tag>{group.items.length} 条</Tag>
            </div>
            <List dataSource={group.items} loading={bookingLoading} renderItem={(item) => {
              const start = String(item.start_time || '');
              const end = String(item.end_time || '');
              const minutes = dayjs(end).diff(dayjs(start), 'minute');
              return (
                <Card size="small" style={{ marginBottom: 8, background: group.key === 'today' ? '#f0f7ff' : undefined }}
                  bodyStyle={{ padding: 12 }}>
                  <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', gap: 12 }}>
                    <div style={{ flex: 1 }}>
                      <div style={{ display: 'flex', alignItems: 'center', gap: 10, flexWrap: 'wrap' }}>
                        <Typography.Text strong style={{ fontSize: 16, color: item.cancelled ? '#999' : '#1677ff' }}>
                          {start.slice(11)} - {end.slice(11)}
                        </Typography.Text>
                        <Typography.Text strong>{item.member_name || '—'}</Typography.Text>
                        <Tag color={item.cancelled ? 'default' : group.color}>{item.status_text}</Tag>
                      </div>
                      <div style={{ color: '#666', marginTop: 4, fontSize: 12 }}>
                        {start.slice(0, 10)}　时长 {minutes} 分钟　门店：{item.store_name || '-'}　课程：{item.course_name || '-'}
                        {item.remark ? `　备注：${item.remark}` : ''}
                      </div>
                    </div>
                    {!item.cancelled && !item.consumed && hasPermission('fitness.booking.cancel') && (
                      <Popconfirm title={`确认取消 ${item.member_name} 的 ${start} 至 ${end} 预约？取消后该时间段可被再次预约`}
                        onConfirm={() => handleBookingCancel(item.id)}>
                        <Button size="small" danger>取消预约</Button>
                      </Popconfirm>
                    )}
                  </div>
                </Card>
              );
            }} />
          </div>
        ))}
      </Drawer>
    </div>
  );
}
