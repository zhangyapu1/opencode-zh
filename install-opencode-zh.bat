@echo off
setlocal enabledelayedexpansion

echo ========================================
echo   OpenCode 中文版安装脚本
echo ========================================
echo.

REM 检查 bun 是否安装
where bun >nul 2>&1
if %errorlevel% neq 0 (
    echo [错误] 未找到 bun，请先安装 bun：
    echo   powershell -Command "irm bun.sh/install.ps1 | iex"
    pause
    exit /b 1
)

REM 设置路径
set INSTALL_DIR=%USERPROFILE%\opencode-zh
set PATCH_FILE=%~dp0opencode-zh.patch

REM 检查补丁文件是否存在
if not exist "%PATCH_FILE%" (
    echo [错误] 未找到补丁文件: %PATCH_FILE%
    pause
    exit /b 1
)

echo [1/4] 克隆 opencode 仓库...
if exist "%INSTALL_DIR%" (
    echo      仓库已存在，跳过克隆
) else (
    git clone --depth 1 --branch dev https://github.com/anomalyco/opencode.git "%INSTALL_DIR%"
    if %errorlevel% neq 0 (
        echo [错误] 克隆仓库失败
        pause
        exit /b 1
    )
)

echo [2/4] 应用中文补丁...
cd /d "%INSTALL_DIR%"
git apply "%PATCH_FILE%"
if %errorlevel% neq 0 (
    echo [警告] 补丁可能已应用过，尝试继续...
)

echo [3/4] 安装依赖...
bun install
if %errorlevel% neq 0 (
    echo [警告] 部分依赖安装失败（可能缺少 C++ 编译器），继续尝试...
)

echo [4/4] 创建启动脚本...
(
    echo @echo off
    echo set PATH=%%USERPROFILE%%\.bun\bin;%%PATH%%
    echo cd /d "%INSTALL_DIR%"
    echo bun run --cwd packages/opencode --conditions=browser src/index.ts %%*
) > "%USERPROFILE%\Desktop\opencode-cn.bat"

echo.
echo ========================================
echo   安装完成！
echo ========================================
echo.
echo 使用方式：
echo   1. 双击桌面的 opencode-cn.bat
echo   2. 或者运行: %USERPROFILE%\Desktop\opencode-cn.bat
echo.
echo 项目目录: %INSTALL_DIR%
echo.
pause
