<?php
declare (strict_types = 1);

namespace app\controller;

use app\BaseController;
use app\service\ContentReader;
use app\service\PetClaimService;
use app\service\Setting;
use app\service\UploadService;
use think\facade\Db;

/**
 * C 端前台：桌宠集合（只展示，不提供下载）
 *
 * 列表免登录，供「桌宠集合」页展示上架中的桌宠；
 * 安装包默认不再对外开放下载（pet.template_public_download=1 时才恢复），
 * 文件本体在 runtime/pet-template，只有卖家自己掌握。
 */
class PetTemplateFrontController extends BaseController
{
    /**
     * 前台可见模板（只返回启用且未删除的）
     */
    public function index()
    {
        $list = Db::name('pet_template')
            ->field('id, name, pet_type, version, description, content_id, file_name, ext, size, downloads, sort, create_time')
            ->where('status', 1)
            ->whereNull('delete_time')
            ->order('sort', 'desc')
            ->order('id', 'desc')
            ->limit(100)
            ->select()
            ->toArray();

        // 内容后来被删/下架时不给链接，前台不会出现点进去 404 的卡片
        $ids = array_values(array_unique(array_filter(array_map(
            static fn($item) => (int) ($item['content_id'] ?? 0), $list
        ))));
        $contents = [];
        if ($ids) {
            $visible = ContentReader::scope()->whereIn('c.id', $ids)
                ->field('c.id, c.title, c.cover, c.summary')->select()->toArray();
            foreach ($visible as $row) {
                $contents[(int) $row['id']] = [
                    'title'   => (string) $row['title'],
                    'cover'   => (string) $row['cover'],
                    'summary' => (string) $row['summary'],
                ];
            }
        }

        foreach ($list as &$item) {
            $contentId = (int) ($item['content_id'] ?? 0);
            if ($contentId > 0 && isset($contents[$contentId])) {
                $content               = $contents[$contentId];
                $item['content_url']   = '/content/' . $contentId;
                $item['content_title'] = $content['title'];
                $item['content_cover'] = $content['cover'];
                $item['content_summary'] = $content['summary'];
            } else {
                $item['content_id']      = 0;
                $item['content_url']     = '';
                $item['content_title']   = '';
                $item['content_cover']   = '';
                $item['content_summary'] = '';
            }
            $item = self::format($item);
        }
        unset($item);

        return $this->success([
            'list'  => $list,
            'total' => count($list),
        ]);
    }

    /**
     * 流式下载安装包：路径只来自数据库，不接收前端传来的路径
     */
    public function download($id = 0)
    {
        $id = (int) ($id ?: $this->input('id', 0));

        // 前台默认只展示：避免安装包被直接拿走。
        // 但通过领取链接买下的买家必须能直接下到对应模板的安装包，
        // 所以带 ?claim=<token> 且该链接已领取、模板对得上时单独放行。
        // 需要临时全量开放时把 zsk_setting 里 pet.template_public_download 设为 1。
        $claimToken = trim((string) $this->input('claim', ''));
        if (!self::publicDownloadEnabled() && !PetClaimService::allowsDownload($claimToken, $id)) {
            return $this->fail('安装包暂不对外开放下载，请联系卖家获取', 1, null, 404);
        }

        $row = Db::name('pet_template')
            ->where('id', $id)
            ->where('status', 1)
            ->whereNull('delete_time')
            ->find();
        if (!$row) {
            return $this->fail('安装包不存在或已下架', 1, null, 404);
        }
        $row = is_array($row) ? $row : $row->toArray();

        $base = realpath(app()->getRuntimePath() . 'pet-template');
        $abs  = realpath(app()->getRuntimePath() . 'pet-template/' . str_replace(['/', '\\'], DIRECTORY_SEPARATOR, (string) $row['path']));
        if ($base === false || $abs === false || !str_starts_with($abs, $base . DIRECTORY_SEPARATOR) || !is_file($abs)) {
            return $this->fail('安装包文件丢失，请联系卖家', 1, null, 404);
        }

        $ext      = strtolower((string) $row['ext']);
        $name     = str_replace(["\r", "\n", '"', '/', '\\'], '', basename((string) $row['file_name']));
        $fallback = 'pet-template-' . $id . ($ext !== '' ? '.' . $ext : '.exe');
        $encoded  = rawurlencode($name !== '' ? $name : $fallback);

        while (ob_get_level() > 0) {
            ob_end_clean();
        }

        set_time_limit(0);
        ignore_user_abort(true);

        $size  = (int) filesize($abs);
        $start = 0;
        $end   = $size - 1;
        $partial = false;

        // 支持 Range：断点续传、多线程下载器都靠它。
        // 安装包几十 MB，弱网下一次中断就从头再来，体验极差。
        $range = trim((string) $this->request->header('range', ''));
        if ($range !== '' && preg_match('/^bytes=(\d*)-(\d*)$/i', $range, $m)) {
            $from = $m[1] === '' ? null : (int) $m[1];
            $to   = $m[2] === '' ? null : (int) $m[2];
            if ($from === null && $to !== null) {
                // bytes=-N：最后 N 个字节
                $start   = max(0, $size - $to);
                $partial = true;
            } elseif ($from !== null) {
                $start   = $from;
                $end     = $to === null ? $size - 1 : min($to, $size - 1);
                $partial = true;
            }
            if ($partial && ($start > $end || $start >= $size)) {
                header('Content-Range: bytes */' . $size);
                http_response_code(416);
                exit;
            }
        }

        $length = $partial ? ($end - $start + 1) : $size;

        // 只记次数，不阻塞下载；计数失败不影响用户取文件。
        // 分片请求（多线程下载器）与 HEAD 探测都不算一次下载，否则次数会被灌水。
        if (!$partial && strtoupper((string) $this->request->method()) !== 'HEAD') {
            try {
                Db::name('pet_template')->where('id', $id)->inc('downloads')->update();
            } catch (\Throwable $e) {
                // 忽略
            }
        }

        header('Content-Type: application/octet-stream');
        header('Content-Disposition: attachment; filename="' . $fallback . '"; filename*=UTF-8\'\'' . $encoded);
        header('Accept-Ranges: bytes');
        header('Content-Length: ' . $length);
        header('Cache-Control: no-store, no-cache, must-revalidate');
        header('X-Content-Type-Options: nosniff');
        if ($partial) {
            http_response_code(206);
            header('Content-Range: bytes ' . $start . '-' . $end . '/' . $size);
        }

        // 下载器常用 HEAD 先取文件大小，只回头不回正文
        if (strtoupper((string) $this->request->method()) === 'HEAD') {
            exit;
        }

        $handle = fopen($abs, 'rb');
        if (!$handle) {
            return $this->fail('安装包打开失败', 1, null, 500);
        }
        if ($start > 0) {
            fseek($handle, $start);
        }

        // 分块输出：1MB 一块，避免 fpassthru 之外的额外缓冲与内存占用
        $remain = $length;
        while ($remain > 0 && !feof($handle)) {
            $chunk = fread($handle, min(1048576, $remain));
            if ($chunk === false || $chunk === '') {
                break;
            }
            echo $chunk;
            flush();
            $remain -= strlen($chunk);
        }
        fclose($handle);
        exit;
    }

    private static function format(array $row): array
    {
        $row['size_text'] = UploadService::formatSize((int) $row['size']);
        if (self::publicDownloadEnabled()) {
            $row['download_url'] = '/api/front/pet-template/' . (int) $row['id'] . '/download';
        }
        return $row;
    }

    /** 前台是否开放安装包下载：默认关闭，只展示 */
    private static function publicDownloadEnabled(): bool
    {
        return Setting::int('pet.template_public_download', 0) === 1;
    }
}
