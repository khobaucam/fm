# Ap dung ban va Christmas len BAN GAME DA CAI tren Windows
# (vi du: Fantasy_Manager-0.9.6.2-pc tai tu itch.io).
#
# Cach nhanh nhat: double-click APPLY_CHRISTMAS_FIXES.cmd trong thu muc repo nay.
# Hoac chay tay:
#   powershell -ExecutionPolicy Bypass -File .\apply_to_installed_game.ps1
#   powershell -ExecutionPolicy Bypass -File .\apply_to_installed_game.ps1 -GameDir "C:\Games\Fantasy_Manager-0.9.6.2-pc"
#
# Script se:
#   1. Tim thu muc game da cai (chua FantasyManager.exe)neu ban khong truyen -GameDir.
#   2. Lay cay da ap patch: thu muc fantasy-manager-latest canh script neu co,
#      neu khong thi tu clone upstream moi nhat + ap patches\fantasy-manager-christmas-fixes.patch.
#   3. SAO LUU toan bo file goc se bi ghi de vao <GameDir>\_christmas_fixes_backup\<thoi-gian>\.
#   4. Chep 26 file thuoc game (.rpy + JSON + .cmd) de len ban cai, xoa .rpyc cu
#      tuong ung de Ren'Py bien dich lai, xoa thu muc game\cache.
#
# Hoan nguyen ban goc bat cu luc nao:
#   powershell -ExecutionPolicy Bypass -File .\apply_to_installed_game.ps1 -Restore
# (hoac double-click RESTORE_ORIGINAL_GAME.cmd)
#
# Tien ich tuy chon:
#   -PatchedDir <duong dan>  Chi dinh cay da ap patch co san (bo qua buoc clone).
#   -GameDir <duong dan>     Chi dinh thu muc game da cai.
[CmdletBinding()]
param(
    [string]$GameDir = "",
    [string]$PatchedDir = "",
    [switch]$Restore
)

$ErrorActionPreference = "Stop"

# Cac file thuoc game trong patch (duong dan tuong doi tu PatchedDir).
# Fantasy_Manager_Safe_Mode.cmd nam o goc cay nguon nhung dich o GOC GameDir (canh .exe).
$GameFiles = @(
    "game\data\events\events_character_arcs_sfw.json",
    "game\data\events\events_special.json",
    "game\data\events\recruit\event_recruit_unique_workers.json",
    "game\data\interactions\interactions_training.json",
    "game\data\personal_time_scenes.json",
    "game\data\workers\workers_nsfw_unique.json",
    "game\data\workers\workers_sfw_unique.json",
    "game\scripts\config.rpy",
    "game\scripts\core\gameplay_improvements.rpy",
    "game\scripts\core\gameplay_improvements_ui.rpy",
    "game\scripts\core\options.rpy",
    "game\scripts\core\personal_time.rpy",
    "game\scripts\core\screens.rpy",
    "game\scripts\events\event_visuals.rpy",
    "game\scripts\events\events.rpy",
    "game\scripts\events\events_logic.rpy",
    "game\scripts\events\recruitment_flow.rpy",
    "game\scripts\events\recruitment_functions.rpy",
    "game\scripts\lanista\lanista_complete.rpy",
    "game\scripts\main_flow.rpy",
    "game\scripts\save_snapshot.rpy",
    "game\scripts\script.rpy",
    "game\scripts\tutorial_system.rpy",
    "game\scripts\workers\worker_interactions.rpy",
    "game\scripts\yvara\yvara_complete.rpy"
)
$RootCmdFile = "Fantasy_Manager_Safe_Mode.cmd"
$ScriptRoot = Split-Path -Parent $MyInvocation.MyCommand.Path

function Say($msg) { Write-Host $msg }
function Die($msg) { Write-Host ""; Write-Host "LOI: $msg" -ForegroundColor Red; exit 1 }

function Test-GameDir($dir) {
    if (-not $dir) { return $false }
    $exe1 = Join-Path $dir "FantasyManager.exe"
    $exe2 = Join-Path $dir "Fantasy_Manager.exe"
    $scriptRpy = Join-Path $dir "game\scripts\script.rpy"
    $scriptRpyc = Join-Path $dir "game\scripts\script.rpyc"
    return ((Test-Path $exe1) -or (Test-Path $exe2)) -and ((Test-Path $scriptRpy) -or (Test-Path $scriptRpyc))
}

function Find-GameDir {
    # 1) Thu muc chua chinh script nay (neu .cmd duoc chep vao thu muc game).
    if (Test-GameDir $ScriptRoot) { return $ScriptRoot }
    # 2) Do cac vi tri thuong gap voi do sau 3.
    $roots = @()
    foreach ($known in @("Desktop", "Downloads", "Documents")) {
        $p = Join-Path $env:USERPROFILE $known
        if (Test-Path $p) { $roots += $p }
    }
    foreach ($d in @("C:\Games", "D:\Games", "C:\GOG Games", "D:\GOG Games")) {
        if (Test-Path $d) { $roots += $d }
    }
    $found = @()
    foreach ($r in $roots) {
        Get-ChildItem -Path $r -Filter "FantasyManager.exe" -Recurse -Depth 3 -ErrorAction SilentlyContinue |
            ForEach-Object { $found += $_.DirectoryName }
        Get-ChildItem -Path $r -Filter "Fantasy_Manager.exe" -Recurse -Depth 3 -ErrorAction SilentlyContinue |
            ForEach-Object { $found += $_.DirectoryName }
    }
    $found = $found | Sort-Object -Unique | Where-Object { Test-GameDir $_ }
    if ($found.Count -eq 1) { return $found[0] }
    if ($found.Count -gt 1) {
        Say "Tim thay nhieu thu muc game:"
        $i = 1
        foreach ($f in $found) { Say ("  [{0}] {1}" -f $i, $f); $i++ }
        $choice = Read-Host "Chon so thu muc game (nhan Enter de huy)"
        if ($choice -match '^\d+$' -and [int]$choice -ge 1 -and [int]$choice -le $found.Count) {
            return $found[[int]$choice - 1]
        }
        return ""
    }
    return ""
}

function Resolve-PatchedDir {
    if ($PatchedDir) {
        if (Test-Path (Join-Path $PatchedDir "game\scripts\core\personal_time.rpy")) {
            return (Resolve-Path $PatchedDir).Path
        }
        Die "Thu muc -PatchedDir khong dung (thieu game\scripts\core\personal_time.rpy): $PatchedDir"
    }
    $candidate = Join-Path $ScriptRoot "fantasy-manager-latest"
    if (Test-Path (Join-Path $candidate "game\scripts\core\personal_time.rpy")) {
        Say "Dung cay da ap patch co san: $candidate"
        return $candidate
    }
    # Tu clone upstream moi nhat + ap patch vao %TEMP%.
    if (-not (Get-Command git -ErrorAction SilentlyContinue)) {
        Die "Can git de tai upstream (https://git-scm.com), hoac truyen -PatchedDir tro toi cay da ap patch."
    }
    $patchFile = Join-Path $ScriptRoot "patches\fantasy-manager-christmas-fixes.patch"
    if (-not (Test-Path $patchFile)) {
        Say "Khong thay file patch canh script, dang tai tu GitHub..."
        try {
            $patchFile = Join-Path $env:TEMP "fantasy-manager-christmas-fixes.patch"
            Invoke-WebRequest -Uri "https://raw.githubusercontent.com/khobaucam/fm/arena/095a69ab-fm/patches/fantasy-manager-christmas-fixes.patch" -OutFile $patchFile -UseBasicParsing
        } catch {
            Die "Khong tim thay patches\fantasy-manager-christmas-fixes.patch va tai tu GitHub that bai. Hay tai ca repo khobaucam/fm ve mot thu muc roi chay lai tu do."
        }
    }
    $target = Join-Path $env:TEMP "fm-christmas-patched-latest"
    if (Test-Path $target) { Remove-Item $target -Recurse -Force }
    Say "Dang tai upstream moi nhat va ap ban va (co the mat vai phut)..."
    git clone --quiet "https://github.com/Horologist1/fantasy-manager.git" $target
    if ($LASTEXITCODE -ne 0) { Die "Clone upstream that bai. Kiem tra mang (git + github.com) roi chay lai." }
    Push-Location $target
    git apply --3way $patchFile 2>$null
    if ($LASTEXITCODE -ne 0) {
        git checkout -- . 2>$null | Out-Null
        git apply $patchFile 2>$null
        if ($LASTEXITCODE -ne 0) {
            Pop-Location
            Die "Ap patch len upstream moi nhat bi xung dot. Xem docs\APPLYING_CHANGES_VI.md muc 'Khi upstream ra ban moi hon'."
        }
    }
    Pop-Location
    return $target
}

# ---------------------------------------------------------------------------
# HOAN NGUYEN
# ---------------------------------------------------------------------------
if ($Restore) {
    if (-not $GameDir) {
        $GameDir = Find-GameDir
        if (-not $GameDir) {
            $GameDir = Read-Host "Nhap duong dan thu muc game da cai (vi du C:\Games\Fantasy_Manager-0.9.6.2-pc)"
        }
    }
    if (-not (Test-GameDir $GameDir)) { Die "Khong nhan ra thu muc game: '$GameDir'" }
    $backupRoot = Join-Path $GameDir "_christmas_fixes_backup"
    if (-not (Test-Path $backupRoot)) { Die "Chua co backup nao trong: $backupRoot" }
    $latest = Get-ChildItem $backupRoot -Directory | Sort-Object Name -Descending | Select-Object -First 1
    if (-not $latest) { Die "Thu muc backup rong: $backupRoot" }
    Say "Khoi phuc tu: $($latest.FullName)"
    $manifest = Join-Path $latest.FullName "manifest.txt"
    $restored = 0; $removed = 0
    foreach ($line in (Get-Content $manifest)) {
        if (-not $line.Trim()) { continue }
        $parts = $line -split '\|'
        $rel = $parts[0].Trim()
        $kind = $parts[1].Trim()
        $dest = Join-Path $GameDir $rel
        if ($kind -eq "NEW") {
            if (Test-Path $dest) { Remove-Item $dest -Force; $removed++ }
        } else {
            $src = Join-Path $latest.FullName $rel
            if (Test-Path $src) {
                New-Item -ItemType Directory -Force -Path (Split-Path -Parent $dest) | Out-Null
                Copy-Item $src $dest -Force
                $restored++
            }
        }
        if ($rel -like "*.rpy") {
            $rpyc = $dest -replace '\.rpy$', '.rpyc'
            if (Test-Path $rpyc) { Remove-Item $rpyc -Force }
        }
    }
    $cache = Join-Path $GameDir "game\cache"
    if (Test-Path $cache) { Remove-Item $cache -Recurse -Force }
    Say ""
    Say "DA HOAN NGUYEN: $restored file goc da tra lai, $removed file moi da xoa."
    Say "Mo lai game de Ren'Py bien dich lai ban goc."
    return
}

# ---------------------------------------------------------------------------
# AP BAN VA
# ---------------------------------------------------------------------------
if (-not $GameDir) {
    $GameDir = Find-GameDir
    if (-not $GameDir) {
        $GameDir = Read-Host "Nhap duong dan thu muc game da cai (vi du C:\Games\Fantasy_Manager-0.9.6.2-pc)"
    }
}
if (-not (Test-GameDir $GameDir)) {
    Die "Khong nhan ra thu muc game: '$GameDir'. Can co FantasyManager.exe va game\scripts\script.rpy|rpyc."
}
$GameDir = (Resolve-Path $GameDir).Path
Say "Thu muc game da cai: $GameDir"

# Ban cai phai co .rpy de chep de len; neu chi co .rpyc thi can build lai bang Ren'Py SDK.
$usingRpycOnly = -not (Test-Path (Join-Path $GameDir "game\scripts\script.rpy"))
if ($usingRpycOnly) {
    Die "Ban cai chi co file .rpyc ma khong co .rpy (script.rpy khong ton tai). Game nay can duoc build lai tu source bang Ren'Py SDK roi moi ap ban va duoc. Xem docs\APPLYING_CHANGES_VI.md."
}

$PatchedDir = Resolve-PatchedDir
Say "Cay da ap patch: $PatchedDir"

# Kiem tra nguon co du file can chep khong truoc khi dung vao ban cai.
$missing = @()
foreach ($rel in $GameFiles) {
    if (-not (Test-Path (Join-Path $PatchedDir $rel))) { $missing += $rel }
}
if (-not (Test-Path (Join-Path $PatchedDir $RootCmdFile))) { $missing += $RootCmdFile }
if ($missing.Count -gt 0) {
    Die ("Cay nguon thieu file: " + ($missing -join "; "))
}

# 1) Backup cac file goc se bi ghi de (giu nguyen cau truc thu muc tuong doi).
$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$backupDir = Join-Path $GameDir "_christmas_fixes_backup\$stamp"
New-Item -ItemType Directory -Force -Path $backupDir | Out-Null
$manifestLines = @()
$allFiles = $GameFiles + @($RootCmdFile)
foreach ($rel in $allFiles) {
    $dest = Join-Path $GameDir $rel
    if (Test-Path $dest) {
        $bdest = Join-Path $backupDir $rel
        New-Item -ItemType Directory -Force -Path (Split-Path -Parent $bdest) | Out-Null
        Copy-Item $dest $bdest -Force
        $manifestLines += "$rel|SAVED"
    } else {
        $manifestLines += "$rel|NEW"
    }
}
$manifestLines | Set-Content (Join-Path $backupDir "manifest.txt") -Encoding UTF8
Say "Da sao luu ban goc vao: $backupDir"

# 2) Chep de cac file thuoc game; xoa .rpyc cu tuong ung.
$copied = 0
foreach ($rel in $allFiles) {
    $src = Join-Path $PatchedDir $rel
    $dest = Join-Path $GameDir $rel
    New-Item -ItemType Directory -Force -Path (Split-Path -Parent $dest) | Out-Null
    Copy-Item $src $dest -Force
    $copied++
    if ($rel -like "*.rpy") {
        $rpyc = $dest -replace '\.rpy$', '.rpyc'
        if (Test-Path $rpyc) { Remove-Item $rpyc -Force }
    }
}

# 3) Xoa cache bien dich de Ren'Py dung lai tu .rpy moi.
$cache = Join-Path $GameDir "game\cache"
if (Test-Path $cache) {
    Remove-Item $cache -Recurse -Force
    Say "Da xoa thu muc cache cu (game se tu bien dich lai o lan chay dau)."
}

# 4) Chuan hoa CRLF cho file .cmd (can cho Windows).
$cmdDest = Join-Path $GameDir $RootCmdFile
if (Test-Path $cmdDest) {
    $text = [System.IO.File]::ReadAllText($cmdDest) -replace "`r`n", "`n" -replace "`n", "`r`n"
    [System.IO.File]::WriteAllText($cmdDest, $text)
}

Say ""
Say "HOAN TAT: da ap ban va len ban cai ($copied file)."
Say "Backup ban goc o: $backupDir"
Say ""
Say "Kiem tra nhanh sau khi mo game:"
Say "  1. ESC o man hinh chon phuong an tuyen dung -> thoat em, khong crash."
Say "  2. Mo muc tuyen dung, hover job card -> thay dong 'Estimated Success'."
Say "  3. Mo Adjust Comfort -> nut - (trai) / + (phai) to ro."
Say "  4. Sau khi het ngay va xem Daily Report -> co them man Personal Time sau vai ngay."
Say "  5. Man hinh Load co nut 'Daily Autosave' (trang 7)."
Say ""
Say "Hoan nguyen ban goc bat cu luc nao: double-click RESTORE_ORIGINAL_GAME.cmd"
Say "hoac chay lai script nay voi -Restore."
