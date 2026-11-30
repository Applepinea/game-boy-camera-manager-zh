@echo off
setlocal
cd /d "%~dp0"
title Game Boy Camera Manager - Local Chinese

where powershell.exe >nul 2>nul
if errorlevel 1 (
    echo [ERROR] Windows PowerShell was not found.
    echo Please use Windows 10 or Windows 11.
    pause
    exit /b 1
)

powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -File "%~dp0server.ps1"
set "RC=%ERRORLEVEL%"
if not "%RC%"=="0" (
    echo.
    echo [ERROR] Local server exited with code %RC%.
)
echo.
echo Press any key to close this window.
pause >nul
exit /b %RC%
