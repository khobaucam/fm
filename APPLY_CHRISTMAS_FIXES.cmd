@echo off
rem Ap ban va Christmas len ban game Fantasy Manager da cai (Windows).
rem Dich thang: D:\Games\x\fm\Fantasy_Manager-0.9.6.2-pc - Test
rem Neu thu muc tren khong ton tai, script se tu do hoac hoi lai duong dan.
rem Muon doi thu muc dich: sua dong GAMEDIR ben duoi bang Notepad.
setlocal
cd /d "%~dp0"
set "GAMEDIR=D:\Games\x\fm\Fantasy_Manager-0.9.6.2-pc - Test"
if exist "%GAMEDIR%\FantasyManager.exe" (
    echo Ap ban va truc tiep vao: "%GAMEDIR%"
    powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0apply_to_installed_game.ps1" -GameDir "%GAMEDIR%" %*
) else if exist "%GAMEDIR%\Fantasy_Manager.exe" (
    echo Ap ban va truc tiep vao: "%GAMEDIR%"
    powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0apply_to_installed_game.ps1" -GameDir "%GAMEDIR%" %*
) else (
    echo Khong thay game tai "%GAMEDIR%" - script se tu do hoac hoi duong dan.
    powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0apply_to_installed_game.ps1" %*
)
echo.
pause
