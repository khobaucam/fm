@echo off
rem Mo song song 3 file log de theo doi loi:
rem   1) apply_log.txt  - log cua qua trinh ap ban va (thu muc repo nay)
rem   2) log.txt        - log mac dinh cua game (thu muc Test)
rem   3) traceback.txt  - chi tiet loi crash cua game neu co (thu muc Test)
rem   4) fm_crash.log   - crash diagnostics cua fork (faulthandler/excepthook, thu muc Test)
setlocal
set "GAMEDIR=D:\Games\x\fm\Fantasy_Manager-0.9.6.2-pc - Test"
if exist "%~dp0apply_log.txt" (
    start notepad "%~dp0apply_log.txt"
) else (
    echo Chua co apply_log.txt (hay chay APPLY_CHRISTMAS_FIXES.cmd truoc).
)
if exist "%GAMEDIR%\log.txt" (
    start notepad "%GAMEDIR%\log.txt"
) else (
    echo Chua co log.txt cua game trong "%GAMEDIR%" (game chua chay lan nao ke tu khi ap ban va?).
)
if exist "%GAMEDIR%\traceback.txt" (
    start notepad "%GAMEDIR%\traceback.txt"
)
if exist "%GAMEDIR%\fm_crash.log" (
    start notepad "%GAMEDIR%\fm_crash.log"
)
echo.
echo Goi y: Ren'Py con luu ban sao log o %APPDATA%\RenPy\ (file log.txt trong thu muc con ten Fantasy Manager).
pause
