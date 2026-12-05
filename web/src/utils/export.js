import { createElement } from 'react';
import { Modal, Progress, Tag } from 'antd';
import { CheckCircleFilled, CloseCircleFilled, DownloadOutlined } from '@ant-design/icons';

let exporting = false;

const THEME = {
  exporting: {
    label: '导出中',
    color: '#1677ff',
    gradient: 'linear-gradient(135deg, #1677ff 0%, #0958d9 100%)',
    shadow: '0 10px 24px rgba(22, 119, 255, 0.28)',
    tag: 'blue',
  },
  success: {
    label: '已完成',
    color: '#389e0d',
    gradient: 'linear-gradient(135deg, #52c41a 0%, #237804 100%)',
    shadow: '0 10px 24px rgba(82, 196, 26, 0.26)',
    tag: 'green',
  },
  error: {
    label: '失败',
    color: '#cf1322',
    gradient: 'linear-gradient(135deg, #ff7875 0%, #cf1322 100%)',
    shadow: '0 10px 24px rgba(255, 77, 79, 0.26)',
    tag: 'red',
  },
};

/** 把后端导出的文本/二进制内容组装成文件下载 */
export function downloadExport(res, fallbackName = 'export.csv') {
  const { filename, mime, encoding, content } = res?.data || {};

  let blob;
  if (encoding === 'base64') {
    const binary = atob(content || '');
    const bytes = new Uint8Array(binary.length);
    for (let i = 0; i < binary.length; i += 1) {
      bytes[i] = binary.charCodeAt(i);
    }
    blob = new Blob([bytes], { type: mime || 'application/octet-stream' });
  } else {
    blob = new Blob([content || ''], { type: `${mime || 'text/plain'};charset=utf-8` });
  }

  const url = URL.createObjectURL(blob);
  const link = document.createElement('a');
  link.href = url;
  link.download = filename || fallbackName;
  document.body.appendChild(link);
  link.click();
  document.body.removeChild(link);
  URL.revokeObjectURL(url);
}

function statusIcon(status) {
  const style = { fontSize: 24, color: '#fff' };
  if (status === 'success') return createElement(CheckCircleFilled, { style });
  if (status === 'error') return createElement(CloseCircleFilled, { style });
  return createElement(DownloadOutlined, { style });
}

function progressContent({ status, percent, tip, detail }) {
  const theme = THEME[status] || THEME.exporting;
  const title = status === 'success' ? '导出完成' : status === 'error' ? '导出失败' : '正在导出数据';
  const subtitle = status === 'success'
    ? '文件已开始下载，点击「完成」关闭窗口'
    : status === 'error'
      ? '导出未完成，请稍后重试'
      : '请保持当前页面开启，导出期间无需重复点击';

  return createElement(
    'div',
    { style: { padding: '28px 32px 8px' } },
    createElement(
      'div',
      { style: { display: 'flex', alignItems: 'center', gap: 16, marginBottom: 22 } },
      createElement(
        'div',
        {
          style: {
            width: 56,
            height: 56,
            borderRadius: 18,
            background: theme.gradient,
            boxShadow: theme.shadow,
            display: 'flex',
            alignItems: 'center',
            justifyContent: 'center',
            flexShrink: 0,
          },
        },
        statusIcon(status),
      ),
      createElement(
        'div',
        { style: { flex: 1, minWidth: 0 } },
        createElement(
          'div',
          { style: { fontSize: 18, fontWeight: 700, color: '#1f1f1f', letterSpacing: '0.2px', marginBottom: 6 } },
          title,
        ),
        createElement('div', { style: { fontSize: 13, color: '#8c8c8c', lineHeight: 1.5 } }, subtitle),
      ),
      createElement(
        Tag,
        { color: theme.tag, style: { margin: 0, fontWeight: 600, letterSpacing: '0.5px' } },
        theme.label,
      ),
    ),
    createElement(
      'div',
      {
        style: {
          padding: '18px 20px 20px',
          borderRadius: 14,
          background: 'linear-gradient(180deg, #f8fbff 0%, #f5f8fc 100%)',
          border: '1px solid #e8eef7',
        },
      },
      createElement(
        'div',
        { style: { display: 'flex', justifyContent: 'space-between', alignItems: 'baseline', marginBottom: 12 } },
        createElement('span', { style: { fontSize: 13, color: '#595959', fontWeight: 500 } }, tip),
        createElement(
          'span',
          { style: { fontSize: 24, fontWeight: 700, color: theme.color, fontVariantNumeric: 'tabular-nums' } },
          `${percent}%`,
        ),
      ),
      createElement(Progress, {
        percent,
        showInfo: false,
        strokeWidth: 10,
        trailColor: '#e6ecf5',
        strokeColor: status === 'error'
          ? '#ff4d4f'
          : {
            from: status === 'success' ? '#95de64' : '#69b1ff',
            to: status === 'success' ? '#389e0d' : '#0958d9',
          },
        status: status === 'error' ? 'exception' : percent >= 100 ? 'success' : 'active',
      }),
      detail
        ? createElement(
          'div',
          {
            style: {
              marginTop: 14,
              paddingTop: 12,
              borderTop: '1px dashed #d9e3f0',
              fontSize: 12,
              color: '#8c8c8c',
              whiteSpace: 'nowrap',
              overflow: 'hidden',
              textOverflow: 'ellipsis',
            },
          },
          detail,
        )
        : null,
    ),
  );
}

/**
 * 统一执行导出请求：全局锁 + 进度弹窗。
 * 后端导出接口一次性返回完整文件，所以进度条为前端模拟，请求完成后直接置为 100%。
 * 导出完成后弹窗不会自动关闭，必须由用户点击“完成”按钮关闭并释放锁。
 * @param {() => Promise} task 发起导出请求的函数
 * @param {string} fallbackName 后端未返回文件名时使用的默认文件名
 * @param {{ successMessage?: string | ((res: any) => string) }} options
 */
export async function runExport(task, fallbackName = 'export.csv', options = {}) {
  if (exporting) return null;

  exporting = true;

  let percent = 0;
  let timer = null;
  let finished = false;

  const modal = Modal.info({
    title: null,
    icon: null,
    content: progressContent({
      status: 'exporting',
      percent: 0,
      tip: '正在准备导出，请稍候...',
      detail: '导出过程中请勿关闭页面或重复点击',
    }),
    centered: true,
    width: 520,
    style: { borderRadius: 18, overflow: 'hidden' },
    bodyStyle: { padding: 0 },
    closable: false,
    maskClosable: false,
    keyboard: false,
    autoFocusButton: null,
    okText: '完成',
    okButtonProps: { style: { display: 'none' } },
    afterClose: () => {
      if (timer) clearInterval(timer);
      exporting = false;
    },
  });

  timer = setInterval(() => {
    if (finished) return;
    percent = Math.min(percent + 6, 90);
    modal.update({
      content: progressContent({
        status: 'exporting',
        percent,
        tip: '正在导出，请稍候...',
        detail: '数据正在生成，完成后需点击「完成」关闭',
      }),
    });
  }, 300);

  const finish = ({ status, ...config }) => {
    finished = true;
    if (timer) clearInterval(timer);
    modal.update({
      ...config,
      okButtonProps: {
        type: 'primary',
        shape: 'round',
        danger: status === 'error',
        style: {
          display: 'block',
          margin: '0 auto',
          minWidth: 120,
          height: 40,
          fontWeight: 600,
          letterSpacing: '1px',
          boxShadow: status === 'error'
            ? '0 8px 18px rgba(255, 77, 79, 0.28)'
            : '0 8px 18px rgba(22, 119, 255, 0.28)',
        },
      },
    });
  };

  try {
    const res = await task();
    downloadExport(res, fallbackName);

    const { successMessage } = options;
    const text = typeof successMessage === 'function'
      ? successMessage(res)
      : successMessage ?? `已导出 ${res?.data?.count ?? 0} 条记录`;

    const fileName = res?.data?.filename || fallbackName;
    const count = res?.data?.count;
    const detail = [`文件：${fileName}`];
    if (count !== undefined) detail.push(`共 ${count} 条记录`);

    finish({
      status: 'success',
      content: progressContent({
        status: 'success',
        percent: 100,
        tip: text || '导出完成，文件已开始下载',
        detail: detail.join('  ·  '),
      }),
      okText: '完成',
    });
    return res;
  } catch (error) {
    finish({
      status: 'error',
      content: progressContent({
        status: 'error',
        percent: 100,
        tip: '导出失败，请稍后重试',
        detail: '请求未成功完成，错误详情已在页面提示中显示',
      }),
      okText: '关闭',
    });
    throw error;
  }
}
