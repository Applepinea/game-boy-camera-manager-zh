@echo off
chcp 65001 >nul 2>nul
setlocal
cd /d "%~dp0"
title Game Boy Camera Manager - Local Server

where powershell.exe >nul 2>nul
if errorlevel 1 goto :no_powershell

if not exist "%~dp0index.html" goto :no_index
if not exist "%~dp0server.ps1" goto :no_server

echo Starting local server / 正在启动本地服务器...
powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -File "%~dp0server.ps1"
set "RC=%ERRORLEVEL%"
if not "%RC%"=="0" (
    echo.
    echo [ERROR] Local server exited with code %RC%.
    echo [错误] 本地服务器已退出，退出码 %RC%。
)
echo.
echo Press any key to close / 按任意键关闭此窗口。
pause >nul
exit /b %RC%

:no_powershell
echo [ERROR] Windows PowerShell was not found. / 未找到 Windows PowerShell。
echo Please use Windows 10 or Windows 11. / 请使用 Windows 10 或 Windows 11。
pause
exit /b 1

:no_index
echo [ERROR] index.html not found in this folder:
echo         当前目录中没有 index.html：
echo         %~dp0
echo Please extract the whole ZIP before running start.bat.
echo 请先完整解压压缩包后再运行 start.bat。
pause
exit /b 1

:no_server
echo [ERROR] server.ps1 not found in this folder:
echo         当前目录中没有 server.ps1：
echo         %~dp0
echo Please extract the whole ZIP before running start.bat.
echo 请先完整解压压缩包后再运行 start.bat。
pause
exit /b 1
