<?php
declare (strict_types = 1);

namespace app\controller;

use app\BaseController;
use app\service\ContentReader;
use app\service\Context;
use app\service\PetClaimService;
use app\service\UploadService;
use think\facade\Db;
use think\file\UploadedFile;

/**
 * 后台：桌面宠物安装包模板库
 *
 * 安装包不是公开静态文件：上传后落在 runtime/pet-template（Web 服务器够不到），
 * 前台只能按模板 ID 走 PetTemplateFrontController::download 取文件。
 * 这样「停用模板」能立刻生效，也能统计下载次数。
 */
class PetTemplateController extends BaseController
{
    /** 单个安装包上限：200MB，需与前端提示、php.ini 的 upload_max_filesize 配合 */
    private const MAX_SIZE = 200 * 1024 * 1024;
    private const ALLOWED_EXT = ['exe', 'msi', 'zip'];

    /**
     * 模板列表（含停用项，供后台管理与筛选）
     */
    public function index()
    {
        $this->checkPermission('pet.template.list');

        [$page, $limit] = $this->pageInfo();

        $query = Db::name('pet_template')->whereNull('delete_time');

        $keyword = trim((string) $this->input('keyword', ''));
        if ($keyword !== '') {
            $query->where('name|file_name|pet_type|version', 'like', '%' . $keyword . '%');
        }
        $status = $this->input('status', '');
        if ($status !== '' && $status !== null) {
            $query->where('status', (int) $status);
        }

        $total = (int) (clone $query)->count();
        $list  = $query->order('sort', 'desc')->order('id', 'desc')->page($page, $limit)->select()->toArray();

        $titles = self::contentTitles(array_column($list, 'content_id'));

        foreach ($list as &$item) {
            $item = self::format($item);
            $item['content_title'] = $titles[(int) ($item['content_id'] ?? 0)] ?? '';

            // 模板标识是否已锁定，规则必须与 update() 里的拦截完全一致：
            // 标识为空的老模板允许补齐一次，所以只有「标识非空且已被引用」才算锁定。
            $templateKey = (string) ($item['template_key'] ?? '');
            $used        = self::keyUsage((int) $item['id'], $templateKey);
            $item['used_pets']   = $used['pet'];
            $item['used_claims'] = $used['claim'];
            $item['key_locked']  = $templateKey !== '' && $used['total'] > 0;
        }
        unset($item);

        return $this->success([
            'list'     => $list,
            'total'    => $total,
            'page'     => $page,
            'pageSize' => $limit,
        ]);
    }

    /**
     * 给「绑定内容」下拉用：已发布且未删除的内容
     *
     * 和前台 /api/front/content/:id 共用 ContentReader::scope()，
     * 保证这里选出来的内容点进去一定能打开，不会选到草稿或已下架内容。
     */
    public function contentOptions()
    {
        $this->checkPermission('pet.template.list');

        $keyword = trim((string) $this->input('keyword', ''));
        $query   = ContentReader::scope()->field('c.id, c.title, c.publish_time');
        if ($keyword !== '') {
            $query->where('c.title|c.summary', 'like', '%' . $keyword . '%');
        }

        $list = $query->order('c.publish_time', 'desc')->order('c.id', 'desc')
            ->limit(100)->select()->toArray();

        return $this->success(['list' => $list, 'total' => count($list)]);
    }

    /**
     * 给「新增宠物 / 发码」下拉用：只返回启用的模板
     * 读接口复用 pet.create 权限，避免有发码权但没模板查看权的管理员用不了。
     */
    public function enabled()
    {
        $this->checkPermission('pet.create');

        $list = Db::name('pet_template')
            ->field('id, name, pet_type, version, template_key, size')
            ->where('status', 1)
            ->whereNull('delete_time')
            ->order('sort', 'desc')
            ->order('id', 'desc')
            ->select()
            ->toArray();

        foreach ($list as &$item) {
            $item['size_text'] = UploadService::formatSize((int) $item['size']);
            unset($item['size']);
        }
        unset($item);

        return $this->success(['list' => $list, 'total' => count($list)]);
    }

    /**
     * 上传模板：multipart/form-data，字段 file + name/version/pet_type/description/sort/status
     */
    public function save()
    {
        $this->checkPermission('pet.template.upload');

        $file = $this->request->file('file');
        if (!$file) {
            // 请求体超过 PHP 的 post_max_size 时，PHP 会同时清空 $_POST 与 $_FILES，
            // 此时报「请选择安装包」会误导排查方向，单独给出可操作的提示。
            $contentLength = (int) ($_SERVER['CONTENT_LENGTH'] ?? 0);
            if ($contentLength > 0 && empty($_POST) && empty($_FILES)) {
                return $this->fail(
                    '上传内容超过服务器限制（PHP 的 post_max_size / upload_max_filesize），'
                    . '请联系运维调整到 post_max_size=210M、upload_max_filesize=200M 后重试'
                );
            }

            return $this->fail('请选择要上传的安装包');
        }
        if (is_array($file) || !$file instanceof UploadedFile) {
            return $this->fail('一次只能上传一个文件');
        }

        $originalName = trim((string) $file->getOriginalName());
        $ext          = strtolower((string) $file->getOriginalExtension());
        $size         = (int) $file->getSize();
        $error        = self::checkFile($ext, $size, $file->getPathname());
        if ($error !== '') {
            return $this->fail($error);
        }

        $data       = $this->params();
        $name       = trim((string) ($data['name'] ?? '')) ?: (pathinfo($originalName, PATHINFO_FILENAME) ?: '桌宠安装包');
        $petType    = trim((string) ($data['pet_type'] ?? '')) ?: 'xmas-tree';
        $version    = trim((string) ($data['version'] ?? ''));
        $descript   = trim((string) ($data['description'] ?? ''));
        $links      = PetClaimService::normalizeDownloadLinks((string) ($data['download_links'] ?? ''));
        $sort       = (int) ($data['sort'] ?? 0);
        $status     = (int) ($data['status'] ?? 1) === 1 ? 1 : 0;

        if ($version === '') {
            return $this->fail('请填写版本号，需与客户端 package.json 的 version 一致');
        }
        if (!preg_match('/^[A-Za-z0-9._-]{1,30}$/', $version)) {
            return $this->fail('版本号只能包含字母、数字、点、下划线和短横线');
        }

        // 每个模板必须绑定一篇可对外访问的内容，前台点桌宠就是打开这篇内容
        $contentId = self::validContentId($data['content_id'] ?? 0);
        if ($contentId === 0) {
            return $this->fail('请选择一篇已发布且未删除的内容作为桌宠详情页');
        }

        $templateKey = $petType . '@' . $version;
        $duplicate   = Db::name('pet_template')
            ->where('template_key', $templateKey)
            ->whereNull('delete_time')
            ->find();
        if ($duplicate) {
            return $this->fail('模板标识 ' . $templateKey . ' 已存在，请修改版本号后再上传');
        }

        $dir      = self::dir() . DIRECTORY_SEPARATOR . date('Ymd');
        $fileName = date('His') . '_' . bin2hex(random_bytes(6)) . '.' . $ext;
        if (!is_dir($dir) && !mkdir($dir, 0755, true) && !is_dir($dir)) {
            return $this->fail('模板目录创建失败，请检查 runtime 目录权限');
        }

        $absolute = $dir . DIRECTORY_SEPARATOR . $fileName;
        try {
            $file->move($dir, $fileName);
            $id = (int) Db::name('pet_template')->insertGetId([
                'name'        => mb_substr($name, 0, 80),
                'pet_type'    => mb_substr($petType, 0, 50),
                'version'     => mb_substr($version, 0, 30),
                'content_id'  => $contentId,
                'template_key' => mb_substr($templateKey, 0, 120),
                'description' => mb_substr($descript, 0, 255),
                'download_links' => $links,
                'file_name'   => mb_substr($originalName, 0, 255),
                'path'        => date('Ymd') . '/' . $fileName,
                'ext'         => $ext,
                'size'        => $size,
                'sort'        => $sort,
                'status'      => $status,
                'admin_id'    => Context::adminId(),
                'create_time' => date('Y-m-d H:i:s'),
                'update_time' => date('Y-m-d H:i:s'),
            ]);
        } catch (\Throwable $e) {
            if (is_file($absolute)) {
                @unlink($absolute);
            }
            return $this->fail('上传失败：' . $e->getMessage());
        }

        $this->log('pet-template', 'upload', '上传模板 #' . $id . '：' . $name . '（' . $size . ' 字节）');

        $row = Db::name('pet_template')->where('id', $id)->find();

        return $this->success(self::format($row ?: []), '上传成功');
    }

    /**
     * 编辑模板资料（不换文件；换文件请重新上传）
     */
    public function update($id = 0)
    {
        $this->checkPermission('pet.template.update');

        $id   = (int) ($id ?: $this->request->param('id'));
        $row  = Db::name('pet_template')->where('id', $id)->whereNull('delete_time')->find();
        if (!$row) {
            return $this->fail('模板不存在', 404);
        }
        $row  = is_array($row) ? $row : $row->toArray();
        $data = $this->params();
        $this->checkFieldChange($data, $row, 'status', 'pet.template.status', '模板状态');

        // 编辑同样必须选中一篇有效内容；历史模板 content_id=0 时会在这里被拦住，
        // 管理员补选后才能保存。
        $contentId = self::validContentId($data['content_id'] ?? 0);
        if ($contentId === 0) {
            return $this->fail('请选择一篇已发布且未删除的内容作为桌宠详情页');
        }

        $update = ['update_time' => date('Y-m-d H:i:s'), 'content_id' => $contentId];
        foreach (['name', 'pet_type', 'version', 'description'] as $field) {
            if (array_key_exists($field, $data)) {
                $limit = $field === 'description' ? 255 : ($field === 'version' ? 30 : 80);
                $update[$field] = mb_substr(trim((string) $data[$field]), 0, $limit);
            }
        }
        if (array_key_exists('download_links', $data)) {
            $update['download_links'] = PetClaimService::normalizeDownloadLinks((string) $data['download_links']);
        }

        // 改类型/版本会改变模板标识；标识必须唯一，否则激活码无法区分安装包
        $nextType = (string) ($update['pet_type'] ?? $row['pet_type']);
        $nextVer  = (string) ($update['version'] ?? $row['version']);
        if ($nextType === '') {
            return $this->fail('宠物类型标识不能为空');
        }
        if ($nextVer === '') {
            return $this->fail('版本号不能为空，需与客户端 package.json 的 version 一致');
        }
        if (!preg_match('/^[A-Za-z0-9._-]{1,30}$/', $nextVer)) {
            return $this->fail('版本号只能包含字母、数字、点、下划线和短横线');
        }

        $nextKey = $nextType . '@' . $nextVer;
        $oldKey  = (string) $row['template_key'];
        if ($nextKey !== $oldKey) {
            // 模板标识是「已发出的宠物 / 激活码 / 领取链接」里保存的快照。
            // 它一旦被引用就不能再改：改了以后，存量激活码绑的是旧标识，
            // 新安装包带的是新标识，激活会直接报 426，等于把老客户全部锁死。
            // 旧数据标识为空时不算「被引用」（激活校验本来就会跳过空标识），允许补齐一次。
            if ($oldKey !== '') {
                $used = self::keyUsage($id, $oldKey);
                if ($used['total'] > 0) {
                    return $this->fail(
                        '该模板已被使用（宠物 ' . $used['pet'] . ' 个、领取链接 ' . $used['claim']
                        . ' 条），模板标识不能再修改。需要发布新版本请重新上传安装包，'
                        . '这样会生成一个新模板，老客户继续用原来的码。'
                    );
                }
            }

            $duplicate = Db::name('pet_template')
                ->where('template_key', $nextKey)
                ->where('id', '<>', $id)
                ->whereNull('delete_time')
                ->find();
            if ($duplicate) {
                return $this->fail('模板标识 ' . $nextKey . ' 已被其他模板占用');
            }
            $update['template_key'] = mb_substr($nextKey, 0, 120);
        }
        if (array_key_exists('sort', $data)) {
            $update['sort'] = (int) $data['sort'];
        }
        if (array_key_exists('status', $data)) {
            $update['status'] = (int) $data['status'] === 1 ? 1 : 0;
        }

        Db::name('pet_template')->where('id', $id)->update($update);
        $this->log('pet-template', 'update', '编辑模板 #' . $id);

        return $this->success(null, '已保存');
    }

    /**
     * 启停：停用后前台立即不可见、不可下载
     */
    public function status($id = 0)
    {
        $this->checkPermission('pet.template.status');

        $id     = (int) ($id ?: $this->request->param('id'));
        $status = (int) $this->input('status', 0) === 1 ? 1 : 0;

        Db::name('pet_template')->where('id', $id)->update([
            'status'      => $status,
            'update_time' => date('Y-m-d H:i:s'),
        ]);
        $this->log('pet-template', 'status', ($status ? '启用' : '停用') . '模板 #' . $id);

        return $this->success(null, $status ? '已启用，前台可见' : '已停用，前台不再显示');
    }

    /**
     * 删除：软删记录并删除物理文件，释放磁盘空间
     */
    public function delete($id = 0)
    {
        $this->checkPermission('pet.template.delete');

        $id  = (int) ($id ?: $this->request->param('id'));
        $row = Db::name('pet_template')->where('id', $id)->whereNull('delete_time')->find();
        if (!$row) {
            return $this->fail('模板不存在', 404);
        }
        $row = is_array($row) ? $row : $row->toArray();

        Db::name('pet_template')->where('id', $id)->update([
            'delete_time' => date('Y-m-d H:i:s'),
            'update_time' => date('Y-m-d H:i:s'),
        ]);
        self::unlinkFile((string) $row['path']);

        $this->log('pet-template', 'delete', '删除模板 #' . $id . '：' . $row['name']);

        return $this->success(null, '模板已删除');
    }

    /**
     * 模板标识被谁引用了（宠物 / 领取链接）
     *
     * 宠物和领取链接都会把模板标识快照存下来（激活码跟着宠物走），
     * 所以只要任意一处有记录，就说明这个标识已经发到外面去了。
     */
    private static function keyUsage(int $templateId, string $templateKey): array
    {
        $pet = (int) Db::name('pet')
            ->where(function ($q) use ($templateId, $templateKey) {
                $q->where('template_id', $templateId);
                if ($templateKey !== '') {
                    $q->whereOr('template_key', $templateKey);
                }
            })
            ->count();

        $claim = (int) Db::name('pet_claim')
            ->where(function ($q) use ($templateId, $templateKey) {
                $q->where('template_id', $templateId);
                if ($templateKey !== '') {
                    $q->whereOr('template_key', $templateKey);
                }
            })
            ->count();

        return ['pet' => $pet, 'claim' => $claim, 'total' => $pet + $claim];
    }

    /**
     * 内容是否可作为桌宠详情页：未软删 + 已发布 + 发布时间已到
     *
     * 返回规范化后的 ID，无效一律 0。口径与前台内容详情接口一致，
     * 避免后台绑到草稿/已下架内容后，前台点进去是 404。
     */
    private static function validContentId($value): int
    {
        $id = (int) $value;
        if ($id <= 0) {
            return 0;
        }
        $row = ContentReader::scope()->where('c.id', $id)->field('c.id')->find();
        return $row ? $id : 0;
    }

    /** 一批内容 ID 取标题，供后台列表展示「绑定内容」 */
    private static function contentTitles(array $ids): array
    {
        $ids = array_values(array_unique(array_filter(array_map('intval', $ids))));
        if (!$ids) {
            return [];
        }
        return Db::name('content')->whereIn('id', $ids)
            ->whereNull('delete_time')->column('title', 'id');
    }

    /**
     * 扩展名 + 体积 + 文件头校验：不信任客户端 MIME
     */
    private static function checkFile(string $ext, int $size, string $path): string
    {
        if (!in_array($ext, self::ALLOWED_EXT, true)) {
            return '只支持 exe / msi / zip 安装包';
        }
        if ($size <= 0) {
            return '文件内容为空';
        }
        if ($size > self::MAX_SIZE) {
            return '安装包不能超过 ' . UploadService::formatSize(self::MAX_SIZE);
        }

        $head = @file_get_contents($path, false, null, 0, 2);
        if ($head === false) {
            return '无法读取上传文件';
        }
        if (in_array($ext, ['exe', 'msi'], true) && $head !== 'MZ') {
            return '文件头不是有效的 Windows 可执行程序';
        }
        if ($ext === 'zip' && substr($head, 0, 2) !== 'PK') {
            return '文件头不是有效的 zip 压缩包';
        }

        return '';
    }

    /** 私有存储根目录（不在 public 下，Web 服务器无法直接访问） */
    private static function dir(): string
    {
        $dir = app()->getRuntimePath() . 'pet-template';
        if (!is_dir($dir) && !mkdir($dir, 0755, true) && !is_dir($dir)) {
            throw new \RuntimeException('模板目录创建失败');
        }
        return $dir;
    }

    /** 删除物理文件：路径只来自数据库，并限定在模板目录内 */
    private static function unlinkFile(string $relative): void
    {
        if ($relative === '') {
            return;
        }
        $base = realpath(self::dir());
        $abs  = realpath(self::dir() . DIRECTORY_SEPARATOR . str_replace('/', DIRECTORY_SEPARATOR, $relative));
        if ($base !== false && $abs !== false && str_starts_with($abs, $base . DIRECTORY_SEPARATOR) && is_file($abs)) {
            @unlink($abs);
        }
    }

    /** 后台列表字段：不暴露物理路径 */
    private static function format(array $row): array
    {
        $size = (int) ($row['size'] ?? 0);
        $row['size_text']   = UploadService::formatSize($size);
        $row['status_text'] = (int) ($row['status'] ?? 0) === 1 ? '启用' : '停用';
        unset($row['path']);
        return $row;
    }
}
