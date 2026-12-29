@echo off
rem Khoi phuc ban game goc (tu backup da luu) tai thu muc dich ben duoi.
rem Dich thang: D:\Games\x\fm\Fantasy_Manager-0.9.6.2-pc - Test
rem Muon doi thu muc dich: sua dong GAMEDIR ben duoi bang Notepad.
setlocal
cd /d "%~dp0"
set "GAMEDIR=D:\Games\x\fm\Fantasy_Manager-0.9.6.2-pc - Test"
if exist "%GAMEDIR%\FantasyManager.exe" (
    echo Khoi phuc ban goc tai: "%GAMEDIR%"
    powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0apply_to_installed_game.ps1" -Restore -GameDir "%GAMEDIR%" %*
) else if exist "%GAMEDIR%\Fantasy_Manager.exe" (
    echo Khoi phuc ban goc tai: "%GAMEDIR%"
    powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0apply_to_installed_game.ps1" -Restore -GameDir "%GAMEDIR%" %*
) else (
    echo Khong thay game tai "%GAMEDIR%" - script se tu do hoac hoi duong dan.
    powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0apply_to_installed_game.ps1" -Restore %*
)
echo.
pause
