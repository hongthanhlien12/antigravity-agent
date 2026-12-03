param([string]$TargetDir = (Get-Location).Path)

$ErrorActionPreference = "Stop"
$utf8NoBom = New-Object System.Text.UTF8Encoding($false)
$today = Get-Date -Format "dd-MM-yyyy"
$root = (Resolve-Path $TargetDir).Path
$stateDir = Join-Path $root ".agent-state"

if (-not (Test-Path $stateDir)) {
    New-Item -ItemType Directory -Path $stateDir -Force | Out-Null
    Write-Host "[CREATED] $stateDir"
}

function Write-IfMissing([string]$Path, [string]$Content) {
    if (Test-Path $Path) {
        Write-Host "[SKIPPED] $Path (đã tồn tại)"
        return
    }
    [System.IO.File]::WriteAllText($Path, $Content, $utf8NoBom)
    Write-Host "[CREATED] $Path"
}

$memoryTemplate = @"
# MEMORY.md — Bộ nhớ Riêng của Dự án (Tối đa 40 dòng)
> Cập nhật gần nhất: $today

## Thông tin & Đường dẫn Dự án
- Thư mục gốc: $root

## Kiến trúc, Repo & Quy ước Riêng

## Lưu ý Kỹ thuật Dài hạn
"@

$handoffTemplate = @"
# HANDOFF.md — Trạng thái Phiên làm việc
> Updated: $today 00:00

- **Mục tiêu hiện tại:** [Chưa có]
- **Đã chạy ổn (Verified):** [Chưa có]
- **Đang lỗi / Dở dang:** [Chưa có]
- **Ngõ cụt (CẤM thử lại):** [Chưa có]
- **Bước tiếp theo chính xác:** [Chưa có]
"@

Write-IfMissing (Join-Path $stateDir "MEMORY.md") $memoryTemplate
Write-IfMissing (Join-Path $stateDir "HANDOFF.md") $handoffTemplate