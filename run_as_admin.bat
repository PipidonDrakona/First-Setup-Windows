@echo off
setlocal EnableDelayedExpansion

:: Проверка прав администратора, запрос повышения при необходимости
net session >nul 2>&1
if %errorlevel% neq 0 (
    echo [INFO] Requesting administrator rights...
    powershell -Command "Start-Process '%~f0' -Verb RunAs"
    exit /b
)

echo ============================================
echo First Setup Windows - Launcher
echo ============================================
echo.

:: Пути
set "scriptPath=%~dp0First_Setup_Windows.ps1"

:: Проверка существования скрипта
if not exist "%scriptPath%" (
    echo [ERROR] Script not found: %scriptPath%
    echo [ERROR] Check the file name and location.
    pause
    exit /b 1
)

:: Путь к Windows Terminal
set "wtPath=%LOCALAPPDATA%\Microsoft\WindowsApps\wt.exe"

:: ПРОВЕРКА: Ищем wt.exe через команду where
set "hasWT=0"
where wt >nul 2>&1
if !errorlevel! equ 0 (
    set "hasWT=1"
    echo [OK] Windows Terminal found via 'where wt'
)

:: Если where не нашёл, проверяем путь напрямую
if "!hasWT!"=="0" if exist "%wtPath%" (
    set "hasWT=1"
    echo [OK] Windows Terminal found at WindowsApps path
)

echo.
echo [INFO] Launching First_Setup_Windows.ps1...
echo.

:: Запуск скрипта
if "!hasWT!"=="1" (
    echo [LAUNCH] Opening in Windows Terminal...
    wt PowerShell.exe -NoProfile -ExecutionPolicy Bypass -File "%scriptPath%"
    REM wt запускает процесс в новом окне, код возврата не возвращается синхронно
) else (
    echo [WARN] Windows Terminal not available, using default PowerShell...
    powershell -NoProfile -ExecutionPolicy Bypass -File "%scriptPath%"
    if errorlevel 1 (
        echo.
        echo [ERROR] Script exited with an error. See the message above.
        pause
    )
)