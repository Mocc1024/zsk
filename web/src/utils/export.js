import { createElement } from 'react';
import { Modal, Progress, Tag, message } from 'antd';
import { CheckCircleFilled, CloseCircleFilled, DownloadOutlined } from '@ant-design/icons';
import { exportTaskApi } from '../api';

let exporting = false;

// 轮询上限：500ms * 240 ≈ 2 分钟；到点后主动放弃并让服务端标记失败
const POLL_INTERVAL_MS = 500;
const POLL_TIMEOUT_MS = 120000;
const POLL_MAX_TIMES = 240;

const TASK_STATUS = {
  WAITING: 0,
  RUNNING: 1,
  SUCCESS: 2,
  FAILED: 3,
};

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

/** 把后端导出的文本/二进制内容组装成文件下载（兼容旧接口） */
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
    ? '文件已生成，点击「完成」开始下载并关闭窗口'
    : status === 'error'
      ? '导出未完成，请稍后重试'
      : '正在后台分批生成，完成后需点击「完成」关闭';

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

/** 用 Authorization 头携带 JWT（不进 URL），URL 只带短 TTL 下载票据 */
async function triggerDownload(url, filename) {
  const token = localStorage.getItem('zsk_token') || '';
  const response = await fetch(url, {
    headers: token ? { Authorization: `Bearer ${token}` } : {},
    credentials: 'same-origin',
  });
  if (!response.ok) {
    throw new Error(`下载失败（HTTP ${response.status}），请重新发起导出`);
  }
  const contentType = response.headers.get('content-type') || '';
  if (contentType.includes('application/json')) {
    const payload = await response.json().catch(() => ({}));
    throw new Error(payload.msg || '下载凭证无效或已过期，请重新发起导出');
  }
  const blob = await response.blob();
  const objectUrl = URL.createObjectURL(blob);
  const link = document.createElement('a');
  link.href = objectUrl;
  link.download = filename || '导出文件.csv';
  document.body.appendChild(link);
  link.click();
  document.body.removeChild(link);
  URL.revokeObjectURL(objectUrl);
}

/**
 * 统一执行导出请求：全局锁 + 真实进度弹窗。
 * 新接口返回 task_id 时轮询服务端真实进度；完成后由用户点击“完成”触发文件直链下载。
 * 旧接口直接返回文件内容时仍走一次性下载，保持兼容。
 * @param {() => Promise} task 发起导出请求的函数
 * @param {string} fallbackName 默认文件名
 * @param {{ successMessage?: string | ((res: any) => string) }} options
 */
export async function runExport(task, fallbackName = 'export.csv', options = {}) {
  if (exporting) return null;

  exporting = true;

  let pollTimer = null;
  let finished = false;

  const modal = Modal.info({
    title: null,
    icon: null,
    content: progressContent({
      status: 'exporting',
      percent: 0,
      tip: '正在准备导出，请稍候...',
      detail: '正在创建导出任务',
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
      if (pollTimer) clearTimeout(pollTimer);
      exporting = false;
    },
  });

  const safeUpdate = (config) => {
    try {
      modal.update(config);
    } catch (e) {
      // 弹窗已被关闭时忽略
    }
  };

  const finish = ({ status, content, okText, onOk }) => {
    finished = true;
    if (pollTimer) clearTimeout(pollTimer);
    safeUpdate({
      content,
      okText,
      // 失败时允许右上角关闭和点遮罩退出，afterClose 会释放全局锁
      closable: status === 'error',
      maskClosable: status === 'error',
      keyboard: status === 'error',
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
      onOk,
    });
  };

  const markTaskFailed = (taskId) => {
    try {
      exportTaskApi.markFailed(taskId).catch(() => {});
    } catch (e) {
      // 通知服务端失败是尽力而为，本地仍按失败展示
    }
  };

  const waitTask = (taskId) => new Promise((resolve, reject) => {
    let stopped = false;
    let polls = 0;
    const startedAt = Date.now();

    const poll = async () => {
      if (stopped || finished) return;

      polls += 1;
      const timedOut = polls > POLL_MAX_TIMES || Date.now() - startedAt >= POLL_TIMEOUT_MS;
      if (timedOut) {
        stopped = true;
        markTaskFailed(taskId);
        reject(new Error('导出超时（超过 2 分钟），任务已取消，请缩小范围后重试'));
        return;
      }

      try {
        const res = await exportTaskApi.status(taskId);
        const info = res?.data || {};
        const percent = Number(info.percent || 0);
        const tip = info.total
          ? `正在导出，已完成 ${info.processed || 0} / ${info.total} 条`
          : '正在准备导出，请稍候...';
        safeUpdate({
          content: progressContent({
            status: 'exporting',
            percent,
            tip,
            detail: '服务端正在分批生成文件，请勿重复点击',
          }),
        });

        if (info.status === TASK_STATUS.SUCCESS) {
          stopped = true;
          resolve(info);
          return;
        }
        if (info.status === TASK_STATUS.FAILED) {
          stopped = true;
          reject(new Error(info.error || '导出失败，请稍后重试'));
          return;
        }
        pollTimer = setTimeout(poll, POLL_INTERVAL_MS);
      } catch (error) {
        stopped = true;
        reject(error);
      }
    };
    poll();
  });

  try {
    const res = await task();
    const info = res?.data || {};

    if (info.task_id) {
      const taskInfo = await waitTask(info.task_id);
      const { successMessage } = options;
      const text = typeof successMessage === 'function'
        ? successMessage(taskInfo)
        : successMessage ?? `已导出 ${taskInfo.total ?? 0} 条记录`;

      const fileName = taskInfo.filename || fallbackName;
      const detail = [`文件：${fileName}`, `共 ${taskInfo.total ?? 0} 条记录`].join('  ·  ');
      const url = exportTaskApi.fileUrl(info.task_id, taskInfo.download_token || info.download_token);

      finish({
        status: 'success',
        content: progressContent({ status: 'success', percent: 100, tip: text || '导出完成', detail }),
        okText: '完成',
        onOk: () => {
          triggerDownload(url, fileName).catch((error) => {
            message.error(error?.message || '下载失败，请重新发起导出');
          });
        },
      });
      return taskInfo;
    }

    // 兼容旧接口：一次性返回文件内容
    downloadExport(res, fallbackName);
    const { successMessage } = options;
    const text = typeof successMessage === 'function'
      ? successMessage(res)
      : successMessage ?? `已导出 ${res?.data?.count ?? 0} 条记录`;
    finish({
      status: 'success',
      content: progressContent({
        status: 'success',
        percent: 100,
        tip: text || '导出完成',
        detail: `文件：${res?.data?.filename || fallbackName}`,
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
        detail: error?.message || '请求未成功完成',
      }),
      okText: '关闭',
      onOk: () => {},
    });
    // 不向调用方抛出：页面里的 runExport(...).catch 组合不会产生未捕获 Promise
    return null;
  }
}
