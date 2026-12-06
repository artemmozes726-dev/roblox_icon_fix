@echo off
chcp 65001 >nul
setlocal

set "SCRIPT_PATH=%~dp0Fix-RobloxDns.ps1"
if not exist "%SCRIPT_PATH%" (
    echo [ERROR] Не найден файл Fix-RobloxDns.ps1 рядом с этим .bat файлом.
    pause
    exit /b 1
)

powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%SCRIPT_PATH%" -Revert
endlocal