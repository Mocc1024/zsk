import { useCallback, useEffect, useState } from 'react';
import {
  Button, Card, DatePicker, Divider, Form, Input, InputNumber, Modal, Popconfirm, Select,
  Space, Statistic, Table, Tag, TimePicker, Typography, message, Drawer, List,
} from 'antd';
import { EditOutlined, PlusOutlined, SearchOutlined, UndoOutlined, ExportOutlined } from '@ant-design/icons';
import dayjs from 'dayjs';
import {
  fitnessMemberApi, fitnessStoreApi, fitnessEnterpriseApi, fitnessCoachApi, fitnessCourseApi, fitnessBookingApi, exportTaskApi,
} from '../../api';
import { useAuth } from '../../store/AuthContext';
import { CoverUpload } from '../../components/UploadFile';
import { runExport } from '../../utils/export';

const fmt = 'YYYY-MM-DD HH:mm:ss';

/** 全民健身 - 会员（学员）管理 */
export default function FitnessMember() {
  const { hasPermission } = useAuth();
  const [form] = Form.useForm();
  const [consumeForm] = Form.useForm();
  const [cardForm] = Form.useForm();
  const [searchForm] = Form.useForm();

  const [list, setList] = useState([]);
  const [total, setTotal] = useState(0);
  const [loading, setLoading] = useState(false);
  const [query, setQuery] = useState({ page: 1, limit: 10, deleted: 0 });

  const [stores, setStores] = useState([]);
  const [coaches, setCoaches] = useState([]);
  const [enterprises, setEnterprises] = useState([]);
  const [modalOpen, setModalOpen] = useState(false);
  const [editing, setEditing] = useState(null);
  const [submitting, setSubmitting] = useState(false);

  const [activeMember, setActiveMember] = useState(null);
  const [consumeOpen, setConsumeOpen] = useState(false);
  const [consumeSubmitting, setConsumeSubmitting] = useState(false);
  const [consumeLoading, setConsumeLoading] = useState(false);
  const [consumeBookings, setConsumeBookings] = useState([]);
  const [consumeTruncated, setConsumeTruncated] = useState(false);
  const [cardOpen, setCardOpen] = useState(false);
  const [cardSubmitting, setCardSubmitting] = useState(false);
  const [drawerOpen, setDrawerOpen] = useState(false);
  const [drawerType, setDrawerType] = useState('consume'); // consume | card
  const [records, setRecords] = useState([]);
  const [recordLoading, setRecordLoading] = useState(false);
  const [recordTotal, setRecordTotal] = useState(0);

  const [lessonOpen, setLessonOpen] = useState(false);
  const [lessonMember, setLessonMember] = useState(null);
  const [lessonRows, setLessonRows] = useState([]);
  const [lessonTotal, setLessonTotal] = useState(0);
  const [lessonBalance, setLessonBalance] = useState(0);
  const [lessonLoading, setLessonLoading] = useState(false);

  const [bookingOpen, setBookingOpen] = useState(false);
  const [bookingDate, setBookingDate] = useState(dayjs());
  const [bookingRange, setBookingRange] = useState([dayjs(), dayjs().add(1, 'hour')]);
  const [bookedRanges, setBookedRanges] = useState([]);
  const [bookingCoachId, setBookingCoachId] = useState(0);
  const [bookingCoachOptions, setBookingCoachOptions] = useState([]);
  const [bookingCoachName, setBookingCoachName] = useState('');
  const [bookingCourses, setBookingCourses] = useState([]);
  const [bookingCourseId, setBookingCourseId] = useState(0);
  const [bookingRecords, setBookingRecords] = useState([]);
  const [bookingTotal, setBookingTotal] = useState(0);
  const [bookingLoading, setBookingLoading] = useState(false);
  const [bookingSubmitting, setBookingSubmitting] = useState(false);

  const fetchList = useCallback(async () => {
    setLoading(true);
    try {
      const res = await fitnessMemberApi.list(query);
      setList(res.data.list || []);
      setTotal(res.data.total || 0);
    } catch (err) {
      // 错误提示已由请求拦截器统一处理
    } finally { setLoading(false); }
  }, [query]);

  useEffect(() => { fetchList(); }, [fetchList]);
  useEffect(() => {
    fitnessStoreApi.options().then((r) => setStores(r.data || [])).catch(() => {});
    fitnessCoachApi.options().then((r) => setCoaches(r.data || [])).catch(() => {});
    fitnessEnterpriseApi.options().then((r) => setEnterprises(r.data || [])).catch(() => {});
  }, []);

  const openCreate = () => {
    setEditing(null);
    form.resetFields();
    form.setFieldsValue({ avatar: '', birth_date: null, store_id: undefined, enterprise_id: undefined });
    setModalOpen(true);
  };

  const openEdit = async (record) => {
    setEditing(record);
    try {
      const res = await fitnessMemberApi.detail(record.id);
      const d = res.data;
      form.setFieldsValue({
        name: d.name, mobile: d.mobile, avatar: d.avatar,
        birth_date: d.birth_date ? dayjs(d.birth_date) : null,
        bio: d.bio, store_id: d.store_id,
        enterprise_id: d.enterprise_id || undefined,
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
      const payload = { ...values, birth_date: values.birth_date ? values.birth_date.format('YYYY-MM-DD') : '' };
      if (editing) {
        await fitnessMemberApi.update(editing.id, payload);
        message.success('保存成功');
      } else {
        const res = await fitnessMemberApi.create(payload);
        message.success(res.msg || '新增成功');
        if (res.data?.initial_password) {
          Modal.success({
            title: '初始登录密码',
            content: `已为 ${values.name || '该会员'} 生成随机初始密码：${res.data.initial_password}。请保存并转告本人，关闭后不再显示。`,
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

  const handleDelete = async (id) => {
    try {
      await fitnessMemberApi.remove(id);
      message.success('禁用成功');
      fetchList();
    } catch (err) {
      // 错误提示已由请求拦截器统一处理
    }
  };

  const handleRestore = async (id) => {
    try {
      await fitnessMemberApi.restore(id);
      message.success('启用成功');
      fetchList();
    } catch (err) {
      // 错误提示已由请求拦截器统一处理
    }
  };

  const handleExportRecords = () => {
    if (!activeMember) return;
    const fallbackName = drawerType === 'consume' ? '消课记录.csv' : '办卡记录.csv';
    const type = drawerType === 'consume' ? 'fitness_member_consume' : 'fitness_member_card';
    return runExport(
      () => exportTaskApi.create({ type, params: { id: activeMember.id }, filename: fallbackName }),
      fallbackName,
    ).catch(() => {});
  };

  const handleExportList = () => {
    const params = { ...query };
    delete params.page;
    delete params.limit;
    return runExport(
      () => exportTaskApi.create({ type: 'fitness_member_list', params, filename: '会员列表.csv' }),
      '会员列表.csv',
    ).catch(() => {});
  };

  const openLessonDetail = async (record) => {
    setLessonMember(record);
    setLessonOpen(true);
    setLessonLoading(true);
    try {
      const res = await fitnessMemberApi.lessonDetail(record.id);
      setLessonRows(res.data.list || []);
      setLessonTotal(Number(res.data.total || 0));
      setLessonBalance(res.data.balance || 0);
    } catch (err) {
      // 错误提示已由请求拦截器统一处理
    } finally {
      setLessonLoading(false);
    }
  };

  const handleExportLessonDetail = () => {
    if (!lessonMember) return;
    return runExport(
      () => exportTaskApi.create({
        type: 'fitness_member_lesson_detail',
        params: { id: lessonMember.id },
        filename: '课时余额明细.csv',
      }),
      '课时余额明细.csv',
    ).catch(() => {});
  };

  const openConsume = async (record) => {
    setActiveMember(record);
    consumeForm.resetFields();
    setConsumeLoading(true);
    try {
      const res = await fitnessBookingApi.listByMember(record.id, { limit: 200 });
      const rows = res.data?.list || [];
      setConsumeTruncated(Number(res.data?.total || 0) > rows.length);
      setConsumeBookings(rows.filter((item) => !item.cancelled && !item.consumed));
      setConsumeOpen(true);
    } catch (err) {
      // 错误提示已由请求拦截器统一处理
    } finally {
      setConsumeLoading(false);
    }
  };

  const handleConsume = async () => {
    setConsumeSubmitting(true);
    try {
      const values = await consumeForm.validateFields();
      const res = await fitnessMemberApi.consume(activeMember.id, {
        booking_id: values.booking_id,
        remark: values.remark,
      });
      message.success(res.msg || '消课成功');
      setConsumeOpen(false);
      fetchList();
    } catch (err) {
      if (err?.errorFields) return;
      // 错误提示已由请求拦截器统一处理
    } finally {
      setConsumeSubmitting(false);
    }
  };

  const openCard = (record) => {
    setActiveMember(record);
    cardForm.resetFields();
    cardForm.setFieldsValue({
      card_date: dayjs(),
      store_id: Number(searchForm.getFieldValue('store_id')) || record.store_id || undefined,
    });
    setCardOpen(true);
  };

  const handleCard = async () => {
    setCardSubmitting(true);
    try {
      const values = await cardForm.validateFields();
      const res = await fitnessMemberApi.cardCreate(activeMember.id, {
        store_id: values.store_id,
        card_date: values.card_date.format(fmt),
        start_date: values.start_date.format('YYYY-MM-DD'),
        end_date: values.end_date.format('YYYY-MM-DD'),
        amount: values.amount,
      });
      message.success(res.msg || '保存成功');
      setCardOpen(false);
      fetchList();
    } catch (err) {
      if (err?.errorFields) return;
      // 错误提示已由请求拦截器统一处理
    } finally {
      setCardSubmitting(false);
    }
  };

  const openRecords = async (record, type) => {
    setActiveMember(record);
    setDrawerType(type);
    setRecordLoading(true);
    try {
      const res = type === 'consume'
        ? await fitnessMemberApi.consumeList(record.id, { limit: 200 })
        : await fitnessMemberApi.cardList(record.id, { limit: 200 });
      setRecords(res.data.list || []);
      setRecordTotal(Number(res.data.total || 0));
      setDrawerOpen(true);
    } catch (err) {
      // 错误提示已由请求拦截器统一处理
    } finally {
      setRecordLoading(false);
    }
  };

  const handleReverseCard = async (id) => {
    try {
      const res = await fitnessMemberApi.cardReverse(id);
      message.success(res.msg || '已冲销');
      openRecords(activeMember, 'card');
      fetchList();
    } catch (err) {
      // 错误提示已由请求拦截器统一处理
    }
  };

  const handleConsumeDelete = async (id) => {
    try {
      const res = await fitnessMemberApi.consumeDelete(id);
      message.success(res.msg || '已撤销');
      openRecords(activeMember, 'consume');
      fetchList();
    } catch (err) {
      // 错误提示已由请求拦截器统一处理
    }
  };

  const loadBookingCourses = async (coachId, member = activeMember) => {
    if (!hasPermission('fitness.course.view')) {
      setBookingCourses([]);
      setBookingCourseId(0);
      return;
    }
    try {
      let storeId = coaches.find((c) => Number(c.id) === Number(coachId))?.store_id;
      if (!storeId) {
        const coachRes = await fitnessCoachApi.options();
        const options = coachRes.data || [];
        setCoaches(options);
        storeId = options.find((c) => Number(c.id) === Number(coachId))?.store_id;
      }
      if (!storeId) {
        setBookingCourses([]);
        setBookingCourseId(0);
        return;
      }
      const res = await fitnessCourseApi.options(storeId, {
        member_id: member?.id || 0,
        coach_id: coachId,
      });
      const rows = res.data || [];
      setBookingCourses(rows);
      setBookingCourseId((prev) => (rows.some((c) => c.id === prev && Number(c.remaining) > 0) ? prev : 0));
    } catch (err) {
      // 错误提示已由请求拦截器统一处理
      setBookingCourses([]);
    }
  };

  const loadBooking = async (date, member = activeMember, coachId = bookingCoachId) => {
    if (!member || !coachId) {
      setBookedRanges([]);
      setBookingRecords([]);
      setBookingTotal(0);
      return;
    }
    setBookingLoading(true);
    try {
      const [timeRes, recordRes] = await Promise.all([
        fitnessBookingApi.times({ coach_id: coachId, date }),
        fitnessBookingApi.listByMember(member.id, { limit: 200 }),
      ]);
      setBookedRanges(timeRes.data?.booked_ranges || []);
      setBookingCoachName(timeRes.data?.coach_name || '');
      setBookingRecords(recordRes.data?.list || []);
      setBookingTotal(Number(recordRes.data?.total || 0));
    } catch (err) {
      // 错误提示已由请求拦截器统一处理
    } finally {
      setBookingLoading(false);
    }
  };

  // 按教练 ID 从原始教练列表映射姓名，避免与过滤后的姓名数组按下标配对错位
  const buildCoachOptions = (record, coachList) => {
    const ids = (record.coach_ids || []).map(Number);
    if (!ids.length && Number(record.coach_id) > 0) ids.push(Number(record.coach_id));
    const nameById = new Map(
      (coachList || []).map((c) => [Number(c.id), c.name]).filter(([id, name]) => id && name),
    );
    const names = Array.isArray(record.coach_names)
      ? record.coach_names.filter(Boolean)
      : String(record.coach_names || '').split('、').filter(Boolean);
    const mappedNames = [...nameById.values()];
    const usedNames = new Set(names.filter((name) => mappedNames.includes(name)));
    return ids.map((id) => {
      const mapped = nameById.get(id);
      if (mapped) return { value: id, label: mapped };
      const fallback = names.find((name) => !usedNames.has(name));
      if (fallback) usedNames.add(fallback);
      return { value: id, label: fallback || `教练 ${id}` };
    });
  };

  const openBooking = async (record) => {
    setActiveMember(record);
    let coachList = coaches;
    const hasMissing = (record.coach_ids || []).some((id) => !coaches.some((c) => Number(c.id) === Number(id)));
    if (hasMissing) {
      try {
        const coachRes = await fitnessCoachApi.options();
        coachList = coachRes.data || [];
        setCoaches(coachList);
      } catch (err) {
        // 错误提示已由请求拦截器统一处理
      }
    }
    const options = buildCoachOptions(record, coachList);
    setBookingCoachOptions(options);
    const firstCoach = options[0]?.value || 0;
    setBookingCoachId(firstCoach);
    const today = dayjs();
    setBookingDate(today);
    setBookingRange([today, today.add(1, 'hour')]);
    setBookingOpen(true);
    loadBooking(today.format('YYYY-MM-DD'), record, firstCoach);
    loadBookingCourses(firstCoach, record);
  };

  const handleBookingCreate = async () => {
    if (!activeMember || !bookingCoachId || !bookingCourseId || !bookingDate || !bookingRange?.[0] || !bookingRange?.[1]) return;
    const dateStr = bookingDate.format('YYYY-MM-DD');
    const start = `${dateStr} ${bookingRange[0].format('HH:mm')}`;
    const end = `${dateStr} ${bookingRange[1].format('HH:mm')}`;
    if (bookingRange[1].isBefore(bookingRange[0]) || start === end) {
      message.warning('结束时间必须晚于开始时间');
      return;
    }
    setBookingSubmitting(true);
    try {
      const res = await fitnessBookingApi.create({
        member_id: activeMember.id,
        coach_id: bookingCoachId,
        course_id: bookingCourseId,
        start_time: start,
        end_time: end,
      });
      message.success(res.msg || '预约成功');
      await loadBooking(dateStr, activeMember, bookingCoachId);
    } catch (err) {
      // 错误提示已由请求拦截器统一处理
    } finally { setBookingSubmitting(false); }
  };

  // 支持补录历史预约：不禁用过去日期和时间，只禁用该教练已占用的时间段。
  // RangePicker 的 disabledTime 第二参数是 start / end，开始与结束面板的边界规则不同。
  const disabledRangeTime = (date, range) => {
    const isEnd = range === 'end';
    const dateStr = bookingDate?.format('YYYY-MM-DD');
    const disabledMinutes = (hour) => {
      const minutes = new Set();
      bookedRanges.forEach((r) => {
        if (!r.start || !r.end || !dateStr) return;
        // 已有预约可能跨天，按所选日期裁剪后再判断区间端点
        const startDay = r.start.slice(0, 10);
        const endDay = r.end.slice(0, 10);
        if (endDay < dateStr || startDay > dateStr) return;
        const dayStart = `${dateStr} 00:00:00`;
        const dayEnd = `${dateStr} 23:59:59`;
        const rawStart = r.start.length === 16 ? `${r.start}:00` : r.start;
        const rawEnd = r.end.length === 16 ? `${r.end}:00` : r.end;
        const effStart = rawStart < dayStart ? dayStart : rawStart;
        const effEnd = rawEnd > dayEnd ? dayEnd : rawEnd;
        const sh = Number(effStart.slice(11, 13));
        const sm = Number(effStart.slice(14, 16));
        const eh = Number(effEnd.slice(11, 13));
        const em = Number(effEnd.slice(14, 16));
        if (hour < sh || hour > eh) return;
        // 开始时间：禁用已占用区间；结束时间：禁用区间内部及结束分钟，
        // 但允许结束时间等于已有预约开始时间，与后端左闭右开规则一致。
        const from = hour === sh ? (isEnd ? sm + 1 : sm) : 0;
        const to = hour === eh ? (isEnd ? em : em - 1) : 59;
        for (let m = from; m <= to; m++) minutes.add(m);
      });
      return [...minutes];
    };
    return { disabledMinutes };
  };

  return (
    <div>
      <div style={{ display: 'flex', justifyContent: 'space-between', marginBottom: 16 }}>
        <Typography.Title level={4} style={{ margin: 0 }}>会员管理</Typography.Title>
        <Space>
          {hasPermission('fitness.member.list') && (
            <Button icon={<ExportOutlined />} onClick={handleExportList}>导出Excel</Button>
          )}
          {hasPermission('fitness.member.create') && (
            <Button type="primary" icon={<PlusOutlined />} onClick={openCreate}>新增会员</Button>
          )}
        </Space>
      </div>

      <Card bordered={false} style={{ marginBottom: 16 }}>
        <Form form={searchForm} layout="inline" initialValues={{ deleted: 0 }}
          onFinish={(v) => setQuery((p) => ({ ...p, page: 1, keyword: v.keyword || undefined, store_id: v.store_id, coach_id: v.coach_id, deleted: v.deleted }))} style={{ rowGap: 12 }}>
          <Form.Item name="keyword"><Input allowClear prefix={<SearchOutlined />} placeholder="姓名 / 手机号" style={{ width: 220 }} /></Form.Item>
          <Form.Item name="store_id">
            <Select allowClear placeholder="全部门店" style={{ width: 170 }}
              options={stores.map((s) => ({ label: s.name, value: s.id }))} />
          </Form.Item>
          <Form.Item name="coach_id">
            <Select allowClear placeholder="全部教练" style={{ width: 170 }}
              options={coaches.map((c) => ({ label: c.name, value: c.id }))} />
          </Form.Item>
          <Form.Item name="deleted">
            <Select placeholder="状态" style={{ width: 130 }}
              options={[{ label: '启用', value: 0 }, { label: '禁用', value: 1 }]} />
          </Form.Item>
          <Form.Item><Space>
            <Button type="primary" htmlType="submit">查询</Button>
            <Button onClick={() => { searchForm.resetFields(); setQuery({ page: 1, limit: query.limit, deleted: 0 }); }}>重置</Button>
          </Space></Form.Item>
        </Form>
      </Card>

      <Card bordered={false}>
        <Table
          rowKey="id" loading={loading} dataSource={list} scroll={{ x: 1460 }}
          pagination={{
            current: query.page, pageSize: query.limit, total, showTotal: (t) => `共 ${t} 条`,
            onChange: (page, limit) => setQuery((p) => ({ ...p, page, limit })),
          }}
          columns={[
            { title: 'ID', dataIndex: 'id', width: 70 },
            { title: '姓名', dataIndex: 'name', width: 100 },
            { title: '手机号', dataIndex: 'mobile', width: 130 },
            { title: '出生日期', dataIndex: 'birth_date', width: 120 },
            { title: '门店', dataIndex: 'store_name', width: 120 },
            { title: '教练', dataIndex: 'coach_names', width: 140, render: (v) => v || <span style={{ color: '#999' }}>未绑定</span> },
            { title: '企业', dataIndex: 'enterprise_name', width: 120, render: (v) => v || <span style={{ color: '#999' }}>未绑定</span> },
            {
              title: '课时余额', dataIndex: 'lesson_balance', width: 100, align: 'right',
              render: (v, record) => (
                <Tag color={Number(v) > 0 ? 'blue' : 'default'} style={{ cursor: 'pointer' }}
                  onClick={(e) => { e.stopPropagation(); openLessonDetail(record); }}>
                  {v} 次
                </Tag>
              ),
            },
            {
              title: '最晚卡到期（按门店）', dataIndex: 'max_card_end_date', width: 220,
              render: (v) => {
                if (!v) return <span style={{ color: '#999' }}>—</span>;
                const now = new Date();
                const today = `${now.getFullYear()}-${String(now.getMonth() + 1).padStart(2, '0')}-${String(now.getDate()).padStart(2, '0')}`;
                return (
                  <div>
                    {String(v).split('；').filter(Boolean).map((part) => {
                      const end = part.slice(-10);
                      return <div key={part} style={{ color: end < today ? '#cf1322' : undefined }}>{part}</div>;
                    })}
                  </div>
                );
              },
            },
            {
              title: '状态', dataIndex: 'delete_time', width: 90,
              render: (v) => v ? <Tag color="red">禁用</Tag> : <Tag color="green">启用</Tag>,
            },
            {
              title: '操作', key: 'action', width: 340, fixed: 'right',
              render: (_, record) => {
                const hasCoach = (record.coach_ids || []).length > 0 || Number(record.coach_id) > 0;
                return (
                  <Space size={2} wrap>
                    {record.delete_time ? (hasPermission('fitness.member.delete') && (
                      <Popconfirm title="确认启用该会员？" onConfirm={() => handleRestore(record.id)}>
                        <Button type="link" size="small" icon={<UndoOutlined />}>启用</Button>
                      </Popconfirm>
                    )) : (
                      <>
                        {hasPermission('fitness.member.update') && <Button type="link" size="small" icon={<EditOutlined />} onClick={() => openEdit(record)}>编辑</Button>}
                        {hasPermission('fitness.member.consume') && <>
                          {hasCoach && <Button type="link" size="small" onClick={() => openConsume(record)}>消课</Button>}
                          <Button type="link" size="small" onClick={() => openRecords(record, 'consume')}>消课记录</Button>
                        </>}
                        {hasPermission('fitness.member.card') && <>
                          <Button type="link" size="small" onClick={() => openCard(record)}>会员卡</Button>
                          <Button type="link" size="small" onClick={() => openRecords(record, 'card')}>办卡记录</Button>
                        </>}
                        {hasPermission('fitness.booking.list') && hasPermission('fitness.booking.create') && hasCoach && (
                          <Button type="link" size="small" onClick={() => openBooking(record)}>预约课程</Button>
                        )}
                        {hasPermission('fitness.member.delete') && (
                          <Popconfirm title="确认禁用该会员？绑定教练或课时未上完时将被拒绝，同时停用其前台账号" onConfirm={() => handleDelete(record.id)}>
                            <Button type="link" size="small" danger>禁用</Button>
                          </Popconfirm>
                        )}
                      </>
                    )}
                  </Space>
                );
              },
            },
          ]}
        />
      </Card>

      {/* 新增/编辑会员 */}
      <Modal title={editing ? '编辑会员' : '新增会员'} open={modalOpen} onCancel={() => setModalOpen(false)}
        onOk={handleSubmit} confirmLoading={submitting} okText="保存" cancelText="取消" width={600} destroyOnClose>
        <Form form={form} layout="vertical" preserve={false}>
          <Form.Item name="name" label="姓名" rules={[{ required: true, message: '请输入姓名' }]}><Input /></Form.Item>
          <Form.Item name="mobile" label="手机号" rules={[{ required: true, message: '请输入手机号' }, { pattern: /^1\d{10}$/, message: '请输入 11 位手机号' }]}
            extra={editing ? '修改手机号只影响档案，不影响前台登录' : '创建时将随机生成初始登录密码'}>
            <Input />
          </Form.Item>
          <Form.Item name="avatar" label="头像"><CoverUpload folder="fitness/avatar" /></Form.Item>
          <Form.Item name="birth_date" label="出生日期"><DatePicker style={{ width: '100%' }} /></Form.Item>
          <Form.Item name="store_id" label="绑定门店" rules={[{ required: true, message: '请选择门店' }]}>
            <Select placeholder="请选择门店" options={stores.map((s) => ({ label: s.name, value: s.id }))} />
          </Form.Item>
          <Form.Item name="enterprise_id" label="绑定企业">
            <Select allowClear placeholder="可选" options={enterprises.map((e) => ({ label: e.name, value: e.id }))} />
          </Form.Item>
          <Form.Item name="bio" label="个人介绍"><Input.TextArea rows={3} /></Form.Item>
        </Form>
      </Modal>

      {/* 消课弹框 */}
      <Modal title={`消课 - ${activeMember?.name || ''}`} open={consumeOpen} onCancel={() => setConsumeOpen(false)}
        onOk={handleConsume} confirmLoading={consumeSubmitting} okText="确认消课" cancelText="取消" width={480} destroyOnClose>
        <Typography.Text type="secondary">消课时间以提交时的系统时间为准，无需填写</Typography.Text>
        <Form form={consumeForm} layout="vertical" preserve={false} style={{ marginTop: 12 }}>
          <Form.Item name="booking_id" label="预约记录" rules={[{ required: true, message: '请选择预约记录' }]}
            extra={consumeBookings.length === 0 ? '该会员暂无可消课的预约记录' : undefined}>
            <Select placeholder="请选择预约记录" showSearch optionFilterProp="label" loading={consumeLoading}
              disabled={consumeBookings.length === 0}
              options={consumeBookings.map((item) => ({
                value: item.id,
                label: `${item.start_time} 至 ${item.end_time} · ${item.coach_name || '未知教练'} · ${item.course_name || '未记录课程'}`,
              }))} />
          </Form.Item>
          {consumeTruncated && (
            <Typography.Text type="warning" style={{ display: 'block', marginBottom: 12 }}>
              仅显示前 200 条，完整数据请导出
            </Typography.Text>
          )}
          <Form.Item name="remark" label="备注"><Input placeholder="选填" /></Form.Item>
        </Form>
      </Modal>

      {/* 会员卡弹框 */}
      <Modal title={`会员卡管理 - ${activeMember?.name || ''}`} open={cardOpen} onCancel={() => setCardOpen(false)}
        onOk={handleCard} confirmLoading={cardSubmitting} okText="保存" cancelText="取消" width={520} destroyOnClose>
        <Form form={cardForm} layout="vertical" preserve={false}>
          <Form.Item name="store_id" label="办理门店" rules={[{ required: true, message: '请选择办理门店' }]}>
            <Select placeholder="请选择办理门店" options={stores.map((s) => ({ label: s.name, value: s.id }))} />
          </Form.Item>
          <Form.Item name="card_date" label="办理时间" rules={[{ required: true, message: '请选择办理时间' }]}>
            <DatePicker showTime format={fmt} style={{ width: '100%' }} />
          </Form.Item>
          <Form.Item name="start_date" label="有效期开始" rules={[{ required: true, message: '请选择开始日期' }]}>
            <DatePicker style={{ width: '100%' }} />
          </Form.Item>
          <Form.Item name="end_date" label="有效期结束" rules={[{ required: true, message: '请选择结束日期' }]}>
            <DatePicker style={{ width: '100%' }} />
          </Form.Item>
          <Form.Item name="amount" label="金额" rules={[{ required: true, message: '请输入金额' }]}>
            <InputNumber min={0.01} precision={2} style={{ width: '100%' }} prefix="¥" />
          </Form.Item>
        </Form>
      </Modal>

      {/* 记录抽屉 */}
      <Drawer
        title={drawerType === 'consume' ? `消课记录 - ${activeMember?.name || ''}` : `办卡记录 - ${activeMember?.name || ''}`}
        open={drawerOpen} onClose={() => setDrawerOpen(false)} width={720}
        extra={hasPermission(drawerType === 'consume' ? 'fitness.member.consume' : 'fitness.member.card') && (
          <Button size="small" icon={<ExportOutlined />} onClick={handleExportRecords}>导出Excel</Button>
        )}
      >
        {recordTotal > records.length && (
          <Typography.Text type="warning" style={{ display: 'block', marginBottom: 12 }}>
            仅显示前 200 条，完整数据请导出
          </Typography.Text>
        )}
        <List
          loading={recordLoading}
          dataSource={records}
          locale={{ emptyText: '暂无记录' }}
          renderItem={(item) => (
            <List.Item actions={[
              drawerType === 'consume'
                ? hasPermission('fitness.member.consume') && (
                    <Popconfirm title="撤销该消课记录并返还课时？" onConfirm={() => handleConsumeDelete(item.id)}>
                      <Button type="link" size="small" danger>撤销</Button>
                    </Popconfirm>
                  )
                : (item.is_reversed !== undefined
                    ? Boolean(item.is_reversed)
                    : Number(item.reverse_of || 0) > 0 || Number(item.amount) < 0)
                  ? <Tag>已冲销</Tag>
                  : hasPermission('fitness.member.card') && (
                      <Popconfirm title="确认冲销该办卡记录？将按负数计入业绩" onConfirm={() => handleReverseCard(item.id)}>
                        <Button type="link" size="small" danger>冲销</Button>
                      </Popconfirm>
                    ),
            ]}>
              <List.Item.Meta
                title={drawerType === 'consume'
                  ? <span>{item.start_time && item.end_time ? `${item.start_time} 至 ${item.end_time}` : item.consume_date} · 消耗 {item.lessons} 次</span>
                  : <span>¥{Number(item.amount).toFixed(2)} · 有效期 {item.start_date} 至 {item.end_date}</span>}
                description={drawerType === 'consume'
                  ? `${item.coach_name ? `教练：${item.coach_name}　` : ''}门店：${item.store_name || '-'}　课程：${item.course_name || '-'}　录入：${item.create_time || '—'}${item.remark ? '　备注：' + item.remark : ''}`
                  : `门店：${item.store_name || '未知门店'}　办卡日期：${item.card_date}　录入：${item.create_time}`}
              />
            </List.Item>
          )}
        />
      </Drawer>

      {/* 课时余额明细：按教练 + 课程类型拆分 */}
      <Modal title={`课时余额明细 - ${lessonMember?.name || ''}`} open={lessonOpen}
        onCancel={() => setLessonOpen(false)} width={720} destroyOnClose
        footer={
          <div style={{ display: 'flex', justifyContent: 'flex-end' }}>
            <Button size="small" icon={<ExportOutlined />} onClick={handleExportLessonDetail}>导出明细</Button>
          </div>
        }>
        <div style={{ marginBottom: 16, padding: '12px 16px', background: '#fafafa', borderRadius: 8 }}>
          <Statistic title="会员总课时余额" value={lessonBalance} suffix="次" />
        </div>
        {lessonTotal > lessonRows.length && (
          <Typography.Text type="warning" style={{ display: 'block', marginBottom: 12 }}>
            仅显示前 200 条，完整数据请导出
          </Typography.Text>
        )}
        <Table
          rowKey={(row) => `${row.coach_id}-${row.course_id}`}
          loading={lessonLoading}
          dataSource={lessonRows}
          size="small"
          pagination={false}
          locale={{ emptyText: '暂无按课程统计的剩余课时（历史无课程类型的课时不计入）' }}
          columns={[
            { title: '门店', dataIndex: 'store_name', width: 160, render: (v) => v || '—' },
            { title: '教练', dataIndex: 'coach_name', width: 160, render: (v) => v || '—' },
            { title: '课程类型', dataIndex: 'course_name', render: (v) => v || '—' },
            { title: '总课时', dataIndex: 'total', width: 120, align: 'right', render: (v) => `${v} 次` },
            { title: '剩余课时', dataIndex: 'remaining', width: 120, align: 'right', render: (v) => `${v} 次` },
          ]}
        />
      </Modal>

      {/* 预约课程抽屉：会员选具体年月日时分预约绑定教练 */}
      <Drawer title={`预约课程 - ${activeMember?.name || ''}`} open={bookingOpen}
        onClose={() => setBookingOpen(false)} width={720}
        extra={<Tag color="blue">绑定教练：{bookingCoachName || '—'}</Tag>}>
        <Typography.Text strong>选择预约日期与时间段（同一天内）</Typography.Text>
        <div style={{ marginTop: 8, display: 'flex', gap: 12, alignItems: 'center', flexWrap: 'wrap' }}>
          <Select placeholder="请选择教练" style={{ width: 180 }} value={bookingCoachId || undefined}
            options={bookingCoachOptions} disabled={bookingCoachOptions.length === 0}
            onChange={(v) => {
              setBookingCoachId(v);
              setBookingCourseId(0);
              loadBookingCourses(v, activeMember);
              if (bookingDate) loadBooking(bookingDate.format('YYYY-MM-DD'), activeMember, v);
            }} />
          <Select placeholder="请选择课程类型" style={{ width: 200 }} value={bookingCourseId || undefined}
            options={bookingCourses.map((c) => {
              const remaining = Number(c.remaining ?? 0);
              return {
                label: `${c.name}（剩余 ${remaining} 次）`,
                value: c.id,
                disabled: remaining <= 0,
              };
            })}
            disabled={bookingCourses.length === 0}
            onChange={(v) => setBookingCourseId(v)} />
          <DatePicker format="YYYY-MM-DD" placeholder="预约日期" value={bookingDate}
            onChange={(d) => { setBookingDate(d); if (d) loadBooking(d.format('YYYY-MM-DD'), activeMember, bookingCoachId); }} style={{ width: 160 }} />
          <TimePicker.RangePicker format="HH:mm" minuteStep={1}
            placeholder={['开始时间', '结束时间']} value={bookingRange}
            onChange={(v) => setBookingRange(v)} disabledTime={disabledRangeTime} disabled={bookingLoading} />
          {hasPermission('fitness.booking.create') && (
            <Button type="primary" onClick={handleBookingCreate} loading={bookingSubmitting}
              disabled={!hasPermission('fitness.course.view') || !bookingCoachId || !bookingCourseId || !bookingDate
                || !bookingRange?.[0] || !bookingRange?.[1]
                || Number(bookingCourses.find((c) => c.id === bookingCourseId)?.remaining ?? 0) <= 0}>确认预约</Button>
          )}
        </div>
        {!hasPermission('fitness.course.view') && (
          <div style={{ marginTop: 8 }}>
            <Typography.Text type="warning">无查看课程类型权限，无法选择课程并预约</Typography.Text>
          </div>
        )}
        {bookingCourses.some((c) => Number(c.remaining ?? 0) <= 0) && (
          <div style={{ marginTop: 8 }}>
            <Typography.Text type="warning">
              灰色课程表示当前教练名下该课程剩余次数为 0，请先为该会员新增对应课程绩效后再预约。
            </Typography.Text>
          </div>
        )}
        {bookedRanges.length > 0 && (
          <div style={{ marginTop: 12 }}>
            <Typography.Text type="secondary">该日已被约（不能重叠）：</Typography.Text>
            <Space wrap size={4} style={{ marginTop: 6 }}>
              {bookedRanges.map((r, i) => <Tag key={i}>{r.start.slice(11)} - {r.end.slice(11)}</Tag>)}
            </Space>
          </div>
        )}
        <Divider orientation="left" plain>预约记录</Divider>
        {bookingTotal > bookingRecords.length && (
          <Typography.Text type="warning" style={{ display: 'block', marginBottom: 12 }}>
            仅显示前 200 条，完整数据请导出
          </Typography.Text>
        )}
        <List dataSource={bookingRecords} loading={bookingLoading} locale={{ emptyText: '暂无预约记录' }}
          renderItem={(item) => (
            <List.Item>
              <List.Item.Meta
                title={<span>{item.start_time} 至 {item.end_time} · {item.coach_name || '—'} <Tag color={item.cancelled ? 'default' : item.consumed ? 'orange' : 'green'}>{item.status_text}</Tag></span>}
                description={`门店：${item.store_name || '-'}　课程：${item.course_name || '-'}　预约时间：${item.create_time || '—'}${item.cancelled ? `　取消时间：${item.delete_time}` : ''}${item.remark ? `　备注：${item.remark}` : ''}`}
              />
            </List.Item>
          )} />
      </Drawer>
    </div>
  );
}
