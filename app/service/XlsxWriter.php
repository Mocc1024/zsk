<?php
declare (strict_types = 1);

namespace app\service;

use ZipArchive;

/**
 * 极简 XLSX 生成器
 *
 * 项目没有装 PhpSpreadsheet，后台其它导出走的都是 CSV。CSV 双击打开中文容易乱码，
 * 长订单号/激活码还会被 Excel 自动转成数字，所以这张对账表单独生成真正的 .xlsx。
 *
 * 只做一件事：表头 + 二维数组 → 单工作表文件。首行加粗冻结、列宽可指定、
 * 字符串一律按文本写入。不要往这里加公式、样式表、多工作表，需要就换专业库。
 */
class XlsxWriter
{
    public const MIME = 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet';

    /**
     * @param array $headers 表头，如 ['ID', '激活码']
     * @param array $rows    二维数组，与表头等长；int/float 写成数字，其余写成文本
     * @param array $widths  各列宽度（字符数），缺省按 14
     */
    public static function build(array $headers, array $rows, string $sheetName = 'Sheet1', array $widths = []): string
    {
        $sheetXml = self::sheetXml($headers, $rows, $widths);
        $name     = self::sheetName($sheetName);

        $parts = [
            '[Content_Types].xml' => self::contentTypes(),
            '_rels/.rels'         => self::rootRels(),
            'xl/workbook.xml'     => self::workbook($name),
            'xl/_rels/workbook.xml.rels' => self::workbookRels(),
            'xl/styles.xml'       => self::styles(),
            'xl/worksheets/sheet1.xml' => $sheetXml,
        ];

        // ZipArchive 只能写文件，先落到临时文件再读回内存
        $tmp = tempnam(sys_get_temp_dir(), 'xlsx');
        if ($tmp === false) {
            throw new \RuntimeException('无法创建临时文件');
        }

        try {
            $zip = new ZipArchive();
            if ($zip->open($tmp, ZipArchive::CREATE | ZipArchive::OVERWRITE) !== true) {
                throw new \RuntimeException('无法创建压缩包');
            }
            foreach ($parts as $path => $content) {
                $zip->addFromString($path, $content);
            }
            $zip->close();

            $binary = file_get_contents($tmp);
            if ($binary === false) {
                throw new \RuntimeException('读取导出文件失败');
            }

            return $binary;
        } finally {
            @unlink($tmp);
        }
    }

    private static function contentTypes(): string
    {
        return '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
            . '<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">'
            . '<Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/>'
            . '<Default Extension="xml" ContentType="application/xml"/>'
            . '<Override PartName="/xl/workbook.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.sheet.main+xml"/>'
            . '<Override PartName="/xl/worksheets/sheet1.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.worksheet+xml"/>'
            . '<Override PartName="/xl/styles.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.styles+xml"/>'
            . '</Types>';
    }

    private static function rootRels(): string
    {
        return '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
            . '<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">'
            . '<Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument" Target="xl/workbook.xml"/>'
            . '</Relationships>';
    }

    private static function workbook(string $sheetName): string
    {
        return '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
            . '<workbook xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main"'
            . ' xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships">'
            . '<sheets><sheet name="' . $sheetName . '" sheetId="1" r:id="rId1"/></sheets>'
            . '</workbook>';
    }

    private static function workbookRels(): string
    {
        return '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
            . '<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">'
            . '<Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/worksheet" Target="worksheets/sheet1.xml"/>'
            . '<Relationship Id="rId2" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/styles" Target="styles.xml"/>'
            . '</Relationships>';
    }

    /**
     * 两套单元格样式：0 普通、1 表头（加粗 + 浅灰底）
     */
    private static function styles(): string
    {
        return '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
            . '<styleSheet xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main">'
            . '<fonts count="2">'
            . '<font><sz val="11"/><name val="Calibri"/></font>'
            . '<font><b/><sz val="11"/><name val="Calibri"/></font>'
            . '</fonts>'
            . '<fills count="3">'
            . '<fill><patternFill patternType="none"/></fill>'
            . '<fill><patternFill patternType="gray125"/></fill>'
            . '<fill><patternFill patternType="solid"><fgColor rgb="FFF2F2F2"/><bgColor indexed="64"/></patternFill></fill>'
            . '</fills>'
            . '<borders count="1"><border><left/><right/><top/><bottom/><diagonal/></border></borders>'
            . '<cellStyleXfs count="1"><xf numFmtId="0" fontId="0" fillId="0" borderId="0"/></cellStyleXfs>'
            . '<cellXfs count="2">'
            . '<xf numFmtId="0" fontId="0" fillId="0" borderId="0" xfId="0"/>'
            . '<xf numFmtId="0" fontId="1" fillId="2" borderId="0" xfId="0" applyFont="1" applyFill="1"/>'
            . '</cellXfs>'
            // 下面三节不是必需，但缺了「Normal」这个默认样式名时，
            // 部分读者（openpyxl、WPS）会告警「工作簿没有默认样式」，补上更稳
            . '<cellStyles count="1"><cellStyle name="Normal" xfId="0" builtinId="0"/></cellStyles>'
            . '<dxfs count="0"/>'
            . '<tableStyles count="0" defaultTableStyle="TableStyleMedium2" defaultPivotStyle="PivotStyleLight16"/>'
            . '</styleSheet>';
    }

    private static function sheetXml(array $headers, array $rows, array $widths): string
    {
        $cols = '';
        foreach (array_values($headers) as $i => $_) {
            $width = (float) ($widths[$i] ?? 14);
            $cols  .= '<col min="' . ($i + 1) . '" max="' . ($i + 1) . '" width="' . $width . '" customWidth="1"/>';
        }

        $xml  = '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>';
        $xml .= '<worksheet xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main">';
        // 冻结首行，滚动时表头始终可见
        $xml .= '<sheetViews><sheetView workbookViewId="0">'
            . '<pane ySplit="1" topLeftCell="A2" activePane="bottomLeft" state="frozen"/>'
            . '</sheetView></sheetViews>';
        $xml .= '<cols>' . $cols . '</cols><sheetData>';

        $xml .= '<row r="1" ht="22" customHeight="1">';
        foreach (array_values($headers) as $i => $value) {
            $xml .= self::cell(self::colName($i) . '1', (string) $value, 1);
        }
        $xml .= '</row>';

        $rowNo = 1;
        foreach ($rows as $row) {
            $rowNo++;
            $xml .= '<row r="' . $rowNo . '">';
            $i = 0;
            foreach (array_values($row) as $value) {
                $xml .= self::cell(self::colName($i) . $rowNo, $value, 0);
                $i++;
            }
            $xml .= '</row>';
        }

        return $xml . '</sheetData></worksheet>';
    }

    private static function cell(string $ref, $value, int $style): string
    {
        if (is_int($value) || is_float($value)) {
            return '<c r="' . $ref . '" s="' . $style . '"><v>' . $value . '</v></c>';
        }

        return '<c r="' . $ref . '" s="' . $style . '" t="inlineStr"><is><t xml:space="preserve">'
            . self::esc((string) $value) . '</t></is></c>';
    }

    /** 0 → A、25 → Z、26 → AA */
    private static function colName(int $index): string
    {
        $name = '';
        $n    = $index;
        do {
            $name = chr(65 + $n % 26) . $name;
            $n    = intdiv($n, 26) - 1;
        } while ($n >= 0);

        return $name;
    }

    /** XML 转义，并去掉会把整个文件弄坏的非法控制字符 */
    private static function esc(string $value): string
    {
        $value = preg_replace('/[\x00-\x08\x0B\x0C\x0E-\x1F]/u', '', $value) ?? '';
        return htmlspecialchars($value, ENT_QUOTES | ENT_XML1, 'UTF-8');
    }

    /** 工作表名：去掉 Excel 不接受的字符，最长 31 */
    private static function sheetName(string $name): string
    {
        $name = preg_replace('/[\\\\\\/\\?\\*\\[\\]:]/u', '', $name) ?? '';
        $name = mb_substr(trim($name), 0, 31);

        return $name === '' ? 'Sheet1' : self::esc($name);
    }
}
