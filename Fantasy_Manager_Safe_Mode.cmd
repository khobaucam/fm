@echo off
rem Fantasy Manager - Safe Mode launcher (Christmas update).
rem Place this file next to FantasyManager.exe and double-click it.
rem It disables sound/video backgrounds for machines that crash on them.
set FM_SAFE_MODE=1
if exist "%~dp0FantasyManager.exe" (
    start "" "%~dp0FantasyManager.exe" %*
) else if exist "%~dp0Fantasy_Manager.exe" (
    start "" "%~dp0Fantasy_Manager.exe" %*
) else (
    echo Fantasy Manager executable not found next to this file.
    echo Keep this .cmd in the same folder as the game .exe, then run it again.
    pause
)
