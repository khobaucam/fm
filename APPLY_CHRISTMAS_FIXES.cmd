@echo off
rem Ap ban va Christmas len ban game Fantasy Manager da cai (Windows).
rem Chay file nay tu thu muc repo khobaucam/fm. Script se tu do thu muc game.
setlocal
cd /d "%~dp0"
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0apply_to_installed_game.ps1" %*
echo.
pause
