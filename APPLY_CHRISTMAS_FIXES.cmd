@echo off
rem Ap ban va Christmas len BAN COPY dung de thu:
rem D:\Games\x\fm\Fantasy_Manager-0.9.6.2-pc - Test
rem Folder goc (khong co hau to " - Test") duoc giu nguyen, khong dung toi.
rem Muon lam lai tu dau: xoa thu muc Test, chep lai tu folder goc, chay lai file nay.
rem Muon doi thu muc dich: sua dong GAMEDIR ben duoi bang Notepad.
setlocal
cd /d "%~dp0"
set "GAMEDIR=D:\Games\x\fm\Fantasy_Manager-0.9.6.2-pc - Test"
echo Ap ban va truc tiep vao: "%GAMEDIR%"
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0apply_to_installed_game.ps1" -GameDir "%GAMEDIR%" %*
echo.
echo Log qua trinh ap ban va: "%~dp0apply_log.txt"
pause
