# Áp dụng toàn bộ thay đổi (patches\fantasy-manager-christmas-fixes.patch) lên
# bản upstream MỚI NHẤT của Fantasy Manager — dành cho Windows/PowerShell.
#
# Cách dùng:
#   powershell -ExecutionPolicy Bypass -File .\apply_to_latest.ps1 [-Dest fantasy-manager-latest] [-Test]
#
#   -Dest  Thư mục sẽ chứa bản game sau khi áp patch (mặc định: .\fantasy-manager-latest).
#          Thư mục phải trống hoặc chưa tồn tại.
#   -Test  Chạy test hợp đồng của bản vá sau khi áp xong (yêu cầu pytest trong PATH).
#
# Script tải bản upstream mới nhất từ GitHub, kiểm tra độ lệch với base của patch
# (3421a17...), rồi áp patch theo thứ tự: git apply --3way -> git apply -> patch.
# Nếu thất bại, giữ lại các file .rej để xử lý tay theo docs\APPLYING_CHANGES_VI.md.
[CmdletBinding()]
param(
    [string]$Dest = "fantasy-manager-latest",
    [switch]$Test
)

$ErrorActionPreference = "Stop"
$UpstreamUrl = "https://github.com/Horologist1/fantasy-manager.git"
$BaseSha = "3421a17f44432a6c4337a65cf28814e0d6374643"  # base của patch hiện tại

function Say($msg) { Write-Host $msg }
function Die($msg) { Write-Host "LỖI: $msg" -ForegroundColor Red; exit 1 }

if (-not (Get-Command git -ErrorAction SilentlyContinue)) {
    Die "Chưa cài git. Cài tại https://git-scm.com rồi chạy lại."
}

$Root = Split-Path -Parent $MyInvocation.MyCommand.Path
$Patch = Join-Path $Root "patches\fantasy-manager-christmas-fixes.patch"
if (-not (Test-Path $Patch)) { Die "Không thấy patch: $Patch" }

if (Test-Path $Dest) {
    if ((Get-ChildItem -Force $Dest | Select-Object -First 1)) {
        Die "Thư mục đích '$Dest' đã tồn tại và không trống. Chọn tên khác hoặc xóa thư mục đó trước."
    }
    Remove-Item $Dest -Force
}

Say "== Tải bản upstream mới nhất từ $UpstreamUrl =="
git clone --quiet $UpstreamUrl $Dest
if ($LASTEXITCODE -ne 0) { Die "Clone thất bại (mạng?). Kiểm tra kết nối rồi chạy lại." }
Set-Location $Dest

$HeadSha = (git rev-parse HEAD).Trim()
Say "Upstream mới nhất: $HeadSha"
if ($HeadSha -ne $BaseSha) {
    Say "LƯU Ý: upstream đã có commit mới hơn base của patch ($BaseSha)."
    Say "Script sẽ thử áp dụng 3 chiều (3-way); nếu vẫn xung đột, xem docs\APPLYING_CHANGES_VI.md."
}

function Reset-Tree {
    git checkout -- . 2>$null | Out-Null
    git clean -fd 2>$null | Out-Null
}

$Applied = ""
git apply --3way $Patch 2>$null
if ($LASTEXITCODE -eq 0) {
    $Applied = "git apply --3way"
} else {
    Reset-Tree
    git apply $Patch 2>$null
    if ($LASTEXITCODE -eq 0) {
        $Applied = "git apply"
    } else {
        Reset-Tree
        if (Get-Command patch -ErrorAction SilentlyContinue) {
            Get-Content -Raw $Patch | patch -p1 --batch 2>$null | Out-Null
            if ($LASTEXITCODE -eq 0) { $Applied = "patch -p1" }
        }
    }
}

if (-not $Applied) {
    Say ""
    Say "CHƯA áp được patch tự động (upstream đã thay đổi ở vùng patch chạm tới)."
    Say "Các file .rej trong thư mục đích đánh dấu đúng chỗ xung đột."
    Say "Cách xử lý tay: mở docs\APPLYING_CHANGES_VI.md, mục 'Khi upstream ra bản mới hơn'."
    exit 1
}
Say "Đã áp patch bằng: $Applied"

# Safe Mode launcher cần CRLF trên Windows.
$CmdFile = Join-Path (Get-Location) "Fantasy_Manager_Safe_Mode.cmd"
if (Test-Path $CmdFile) {
    $raw = [System.IO.File]::ReadAllBytes($CmdFile)
    $text = [System.Text.Encoding]::UTF8.GetString($raw) -replace "`r`n", "`n" -replace "`n", "`r`n"
    [System.IO.File]::WriteAllBytes($CmdFile, [System.Text.Encoding]::UTF8.GetBytes($text))
}

$Changed = (git status --porcelain | Measure-Object -Line).Lines
Say "Số file thay đổi/thêm mới so với upstream gốc: $Changed"

if ($Test) {
    Say "== Chạy test hợp đồng của bản vá =="
    if (Get-Command pytest -ErrorAction SilentlyContinue) {
        pytest -q tests/test_christmas_update_contracts.py
        if ($LASTEXITCODE -ne 0) { Die "Test thất bại — xem output phía trên." }
        Say "Test bản vá: ĐẠT."
    } else {
        Say "Bỏ qua test: chưa cài pytest (pip install pytest)."
    }
}

Say ""
Say "HOÀN TẤT. Bản game đã áp thay đổi nằm ở: $Dest (đường dẫn đầy đủ: $(Get-Location))"
Say "Lưu ý: thư mục game\ trong clone không chứa art (game\images\ bị gitignore ở upstream)."
Say "Muốn chơi ngay: chép thư mục images\ + các file .rpyc từ bản cài sẵn (itch.io) đè vào,"
Say "hoặc chạy bản build chính thức rồi thay các file .rpy/.json theo thư mục này."
