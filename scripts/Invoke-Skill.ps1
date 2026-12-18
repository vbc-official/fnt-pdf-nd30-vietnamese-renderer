<#
.SYNOPSIS
PowerShell runner for standalone skill repository fnt-pdf-nd30-vietnamese-renderer.
#>
[CmdletBinding()]
param(
    [ValidateSet('Info', 'Checklist', 'Template', 'Validate', 'InstallLocal', 'Playbook')]
    [string]$Mode = 'Info',
    [string]$Path = '',
    [string]$TargetDir = '.agents/skills/fnt-pdf-nd30-vietnamese-renderer'
)

$ErrorActionPreference = 'Stop'
$SkillId = '420'
$SkillSlug = 'fnt-pdf-nd30-vietnamese-renderer'
$RepoUrl = 'https://github.com/vbc-official/fnt-pdf-nd30-vietnamese-renderer.git'

$RequiredInputs = @(
    @{ Field = 'Mẫu HTML/CSS văn bản (Template)'; Detail = 'Template Handlebars/EJS/React SSR chứa Quốc hiệu, Tiêu ngữ, Số ký hiệu, Nội dung và Khối chữ ký.' },
    @{ Field = 'Dữ liệu đầu vào (JSON Payload)'; Detail = 'Thông tin các bên, bảng hàng hóa/điều khoản, ngày tháng và chữ ký số/ảnh con dấu.' },
    @{ Field = 'Môi trường chạy Headless Browser'; Detail = 'Playwright hoặc Puppeteer kèm gói font Times New Roman / Liberation Serif cài sẵn trên container Linux.' },
    @{ Field = 'Cấu hình bảo mật XSS & SSRF'; Detail = 'Cơ chế escape dữ liệu người dùng và chặn tải tài nguyên mạng ngoài khi render HTML.' }
)
$Checklist = @(
    'Dockerfile đã cài đủ font tiếng Việt chuẩn (Liberation Serif / Noto Serif / Times New Roman) và Playwright.',
    'Template HTML/CSS mẫu chuẩn thể thức Nghị định 30/2020/NĐ-CP (Quốc hiệu, Tiêu ngữ, bảng lặp header, khối chữ ký chống cắt).',
    'PdfRendererService có Browser Pool, chặn network ngoài (chống SSRF) và escape XSS.',
    'Mẫu file PDF đầu ra đã kiểm tra hiển thị tốt trên Chrome, Adobe Acrobat và khi in A4.'
)

$WorkflowSteps = @(
    @{ Step = 'Cài đặt Font chuẩn tiếng Việt và cấu hình CSS @page'; Actions = @('Cài đặt font Times New Roman (hoặc font tương thích chuẩn metric Liberation Serif / Noto Serif) trực tiếp trong Docker image để không bị fallback sang font xấu trên Linux.', 'Khai báo CSS `@page { size: A4; margin: 20mm 15mm 20mm 30mm; }` và sử dụng `font-family: ''Times New Roman'', ''Liberation Serif'', serif;` với `font-size: 13.5pt; line-height: 1.4;`.') },
    @{ Step = 'Thiết kế Header Quốc hiệu - Tiêu ngữ và Khối chữ ký chuẩn NĐ 30'; Actions = @('Dùng layout bảng 2 cột cho phần đầu: cột trái là Tên cơ quan/Doanh nghiệp và Số ký hiệu; cột phải là ''CỘNG HÒA XÃ HỘI CHỦ NGHĨA VIỆT NAM'' (in hoa, đậm) và ''Độc lập - Tự do - Hạnh phúc'' (in thường, đậm, có gạch chân ngắn phía dưới).', 'Đặt thuộc tính CSS `break-inside: avoid; page-break-inside: avoid;` cho khối chữ ký và các dòng bảng `tr` để không bao giờ bị ngắt đôi chữ ký sang trang mới.') },
    @{ Step = 'Chống lỗi vỡ bảng nhiều trang và đánh số trang'; Actions = @('Với bảng dài nhiều trang, đặt `thead { display: table-header-group; }` để tiêu đề bảng tự động lặp lại ở đầu trang mới.', 'Dùng tùy chọn `displayHeaderFooter: true` của Playwright `page.pdf()` với `footerTemplate` để đánh số trang tự động (`Trang <span class="pageNumber"></span> / <span class="totalPages"></span>`).') },
    @{ Step = 'Tối ưu hiệu năng và bảo mật khi Render bằng Playwright'; Actions = @('Tái sử dụng một instance Chromium Browser (hoặc Browser Pool) và mở `BrowserContext` mới cho mỗi request thay vì khởi động lại trình duyệt mỗi lần.', 'Chặn tất cả request ra mạng ngoài (route.abort) và chỉ cho phép tải tài nguyên nội bộ/base64, đồng thời escape toàn bộ biến người dùng để chống XSS/SSRF.') },
    @{ Step = 'Chuẩn hóa Unicode NFC và kiểm thử bản in thực tế'; Actions = @('Chạy `.normalize(''NFC'')` trên toàn bộ chuỗi văn bản đầu vào để tránh lỗi rớt dấu tiếng Việt khi dữ liệu copy từ macOS (NFD).', 'Xuất thử mẫu PDF dài 1 trang, 3 trang và 10 trang có bảng dài, kiểm tra trực quan lề in, dấu tiếng Việt và vị trí chữ ký số.') }
)
$Rules = @(
    'Lề chuẩn A4 theo Nghị định 30/2020/NĐ-CP: Top 20mm, Right 15mm, Bottom 20mm, Left 30mm (lề trái rộng hơn để đóng gáy/lưu trữ).',
    'Mọi chuỗi đầu vào render PDF phải chuẩn hóa Unicode NFC (`text.normalize(''NFC'')`) trước khi đưa vào template.',
    'Bắt buộc đặt `break-inside: avoid` cho khối chữ ký và `thead { display: table-header-group; }` cho bảng dữ liệu dài.'
)

switch ($Mode) {
    'Info' {
        [PSCustomObject]@{
            Id = $SkillId
            Slug = $SkillSlug
            Title = 'Xuất file PDF tiếng Việt chuẩn thể thức Nghị định 30/2020 từ HTML/Playwright'
            Category = 'Tích hợp Web/App & Fintech Việt Nam'
            RequiredInputs = $RequiredInputs.Count
            ChecklistItems = $Checklist.Count
            CloneCommand = "git clone $RepoUrl $TargetDir"
        } | Format-List
    }
    'Checklist' {
        for ($i = 0; $i -lt $Checklist.Count; $i++) {
            Write-Output ("{0}. [ ] {1}" -f ($i + 1), $Checklist[$i])
        }
    }
    'Playbook' {
        Write-Output "Playbook for $SkillSlug ($SkillId)"
        for ($i = 0; $i -lt $WorkflowSteps.Count; $i++) {
            Write-Output ("{0}. {1}" -f ($i + 1), $WorkflowSteps[$i].Step)
            foreach ($act in $WorkflowSteps[$i].Actions) { Write-Output "   - $act" }
        }
        Write-Output "Rules:"
        foreach ($r in $Rules) { Write-Output "  * $r" }
    }
    'Template' {
        $outPath = if ($Path) { $Path } else { "$SkillSlug-input.json" }
        $tpl = [ordered]@{}
        foreach ($item in $RequiredInputs) { $tpl[$item.Field] = '' }
        $tpl | ConvertTo-Json -Depth 4 | Set-Content -Path $outPath -Encoding UTF8
        Write-Output "Created template at $outPath"
    }
    'Validate' {
        if (-not $Path -or -not (Test-Path $Path)) { throw "Provide an existing JSON file via -Path." }
        $payload = Get-Content -Path $Path -Raw -Encoding UTF8 | ConvertFrom-Json
        $missing = @()
        $present = @()
        foreach ($item in $RequiredInputs) {
            $f = $item.Field
            $val = $payload.$f
            if ($null -eq $val -or [string]::IsNullOrWhiteSpace([string]$val)) { $missing += $f } else { $present += $f }
        }
        [PSCustomObject]@{ Skill = $SkillSlug; Ready = ($missing.Count -eq 0); Present = $present; Missing = $missing } | ConvertTo-Json -Depth 4
        if ($missing.Count -gt 0) { exit 2 }
    }
    'InstallLocal' {
        git clone $RepoUrl $TargetDir
    }
}
