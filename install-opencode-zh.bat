@echo off
setlocal enabledelayedexpansion

echo ========================================
echo   OpenCode Chinese Version Installer
echo ========================================
echo.

where bun >nul 2>&1
if %errorlevel% neq 0 (
    echo [ERROR] bun not found. Please install bun first:
    echo   powershell -Command "irm bun.sh/install.ps1 | iex"
    pause
    exit /b 1
)

set INSTALL_DIR=%USERPROFILE%\opencode-zh
set PATCH_FILE=%~dp0opencode-zh.patch

if not exist "%PATCH_FILE%" (
    echo [ERROR] Patch file not found: %PATCH_FILE%
    pause
    exit /b 1
)

echo [1/4] Cloning opencode repo...
if exist "%INSTALL_DIR%" (
    echo      Repo exists, skipping clone
) else (
    git clone --depth 1 --branch dev https://github.com/anomalyco/opencode.git "%INSTALL_DIR%"
    if %errorlevel% neq 0 (
        echo [ERROR] Failed to clone repo
        pause
        exit /b 1
    )
)

echo [2/4] Applying Chinese patch...
cd /d "%INSTALL_DIR%"
git apply "%PATCH_FILE%"
if %errorlevel% neq 0 (
    echo [WARNING] Patch may already be applied, continuing...
)

echo [3/4] Installing dependencies...
bun install
if %errorlevel% neq 0 (
    echo [WARNING] Some dependencies failed, continuing...
)

echo [4/4] Creating launcher...
(
    echo @echo off
    echo set PATH=%%USERPROFILE%%\.bun\bin;%%PATH%%
    echo cd /d "%INSTALL_DIR%"
    echo bun run --cwd packages/opencode --conditions=browser src/index.ts %%*
) > "%USERPROFILE%\Desktop\opencode-cn.bat"

echo.
echo ========================================
echo   Installation Complete!
echo ========================================
echo.
echo Usage:
echo   1. Double click opencode-cn.bat on Desktop
echo   2. Or run: %USERPROFILE%\Desktop\opencode-cn.bat
echo.
echo Project dir: %INSTALL_DIR%
echo.
pause
