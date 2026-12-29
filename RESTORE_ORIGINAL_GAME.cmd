@echo off
rem Khoi phuc ban game goc truoc khi ap ban va Christmas (tu backup da luu).
setlocal
cd /d "%~dp0"
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0apply_to_installed_game.ps1" -Restore %*
echo.
pause
