@echo off
chcp 65001 >nul
setlocal

set "SCRIPT_PATH=%~dp0Fix-RobloxDns.ps1"
if not exist "%SCRIPT_PATH%" (
    echo [ERROR] Fix-RobloxDns.ps1 not found next to this batch file.
    pause
    exit /b 1
)

powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%SCRIPT_PATH%"
endlocal