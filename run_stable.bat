@echo off
setlocal enabledelayedexpansion

title 视频下载API服务器 - Windows生产环境

echo ==========================================
echo     视频下载API - Windows服务器启动
echo ==========================================
echo 🔧 解决连接重置问题的优化版本
echo 🚀 自动重启 + 错误处理优化
echo 📅 启动时间: %date% %time%
echo ==========================================
echo.

REM 检查Python环境
echo 🔍 检查Python环境...
python --version >nul 2>&1
if %errorlevel% neq 0 (
    echo ❌ Python未找到，请先安装Python 3.8+
    echo 💡 下载地址: https://www.python.org/downloads/
    pause
    exit /b 1
)

REM 显示Python版本
for /f "tokens=2" %%i in ('python --version 2^>^&1') do set PYTHON_VERSION=%%i
echo ✅ Python版本: %PYTHON_VERSION%

REM 检查pip
pip --version >nul 2>&1
if %errorlevel% neq 0 (
    echo ❌ pip未找到，请检查Python安装
    pause
    exit /b 1
)

REM 检查并安装依赖
echo 🔍 检查Python依赖...
python -c "import fastapi, uvicorn, yt_dlp" >nul 2>&1
if %errorlevel% neq 0 (
    echo ⚠️  依赖缺失，正在自动安装...
    echo 📦 安装依赖包，请稍候...
    pip install -r requirements.txt -i https://pypi.tuna.tsinghua.edu.cn/simple/
    if %errorlevel% neq 0 (
        echo ❌ 依赖安装失败，尝试使用默认源...
        pip install -r requirements.txt
        if %errorlevel% neq 0 (
            echo ❌ 依赖安装失败，请手动安装
            echo 💡 运行命令: pip install -r requirements.txt
            pause
            exit /b 1
        )
    )
    echo ✅ 依赖安装完成
) else (
    echo ✅ 依赖检查通过
)

REM 检查FFmpeg（可选）
ffmpeg -version >nul 2>&1
if %errorlevel% neq 0 (
    echo ⚠️  FFmpeg未安装，音频提取功能将受限
    echo 💡 下载地址: https://ffmpeg.org/download.html
) else (
    echo ✅ FFmpeg已安装
)

REM 检查核心文件
echo 🔍 检查核心文件...
if not exist "start_production.py" (
    echo ❌ 缺少核心启动文件: start_production.py
    pause
    exit /b 1
)

if not exist "api\main.py" (
    echo ❌ 缺少API主文件: api\main.py
    pause
    exit /b 1
)

echo ✅ 核心文件检查通过

REM 设置优化的环境变量
echo 🔧 设置Windows服务器优化参数...
set HOST=0.0.0.0
set PORT=8001
set WORKERS=1
set LOG_LEVEL=info
set MAX_REQUESTS=1000
set MAX_REQUESTS_JITTER=100
set TIMEOUT_KEEP_ALIVE=5
set LIMIT_CONCURRENCY=50
set LIMIT_MAX_REQUESTS=100
set AUTO_RESTART=true
set RESTART_DELAY=3
set MAX_RESTART_ATTEMPTS=999

echo.
echo 📋 服务器配置:
echo   🌐 监听地址: %HOST%:%PORT%
echo   🔄 自动重启: 启用 (无限次)
echo   ⏱️  连接超时: %TIMEOUT_KEEP_ALIVE% 秒
echo   🔒 并发限制: %LIMIT_CONCURRENCY% 个连接
echo   📊 请求限制: %LIMIT_MAX_REQUESTS% 个/连接
echo.
echo 🛡️  Windows优化特性:
echo   ✅ 自动处理连接重置错误 (WinError 10054)
echo   ✅ ProactorEventLoop优化
echo   ✅ 崩溃自动重启机制
echo   ✅ 内存泄漏防护
echo.
echo 🌐 访问地址:
echo   主页: http://localhost:%PORT%
echo   API文档: http://localhost:%PORT%/docs
echo   健康检查: http://localhost:%PORT%/api/health
echo.
echo 💡 提示: 按 Ctrl+C 停止服务
echo ==========================================
echo.

REM 创建日志目录
if not exist "logs" mkdir logs

REM 启动优化的生产服务器
echo 🚀 正在启动服务器...
echo 📝 日志文件: api_server.log
echo 🔍 监控命令: python monitor_service.py
echo.

:RESTART_LOOP
python start_production.py
set EXIT_CODE=%errorlevel%

REM 服务停止后的处理
echo.
echo ==========================================
echo 服务已停止 - %date% %time%
echo ==========================================

REM 检查是否是异常退出
if %EXIT_CODE% neq 0 (
    echo.
    echo ⚠️  服务异常退出，错误代码: %EXIT_CODE%
    echo.
    echo 🔍 故障排除建议:
    echo 1. 检查端口 %PORT% 是否被其他程序占用
    echo 2. 查看 api_server.log 文件获取详细错误信息
    echo 3. 确认防火墙设置允许端口 %PORT%
    echo 4. 检查系统资源使用情况
    echo.
    echo 📋 常用调试命令:
    echo   netstat -an ^| findstr %PORT%  (检查端口占用)
    echo   tasklist ^| findstr python     (查看Python进程)
    echo   curl http://localhost:%PORT%/api/health  (健康检查)
    echo.
    
    REM 询问是否重启
    set /p RESTART_CHOICE="是否重新启动服务? (y/N): "
    if /i "!RESTART_CHOICE!"=="y" (
        echo.
        echo 🔄 正在重新启动服务...
        echo.
        goto RESTART_LOOP
    )
) else (
    echo ✅ 服务正常退出
)

echo.
echo 👋 感谢使用视频下载API服务
pause
