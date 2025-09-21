@echo off
echo ========================================
echo YouTube 修复 - DEV 分支部署脚本
echo ========================================
echo 🌿 当前分支: dev
echo 🔌 服务端口: 8001 (避免与生产服务冲突)
echo ========================================
echo.

echo [1/4] 检查 Python 环境...
python --version
if %errorlevel% neq 0 (
    echo ❌ Python 未找到，请先安装 Python
    pause
    exit /b 1
)

echo [2/4] 检查依赖...
pip show yt-dlp >nul 2>&1
if %errorlevel% neq 0 (
    echo ⚠️  正在安装/更新 yt-dlp...
    pip install --upgrade yt-dlp
)

pip show fastapi >nul 2>&1
if %errorlevel% neq 0 (
    echo ⚠️  正在安装依赖...
    pip install -r requirements.txt
)

echo [3/4] 测试修复后的配置...
python -c "from api.video_processor import VideoProcessor; from api.config import config; vp = VideoProcessor(); print('✅ 配置加载成功')"
if %errorlevel% neq 0 (
    echo ❌ 配置测试失败
    pause
    exit /b 1
)

echo [4/4] 启动服务...
echo.
echo ========================================
echo 🚀 YouTube 修复已应用！
echo ========================================
echo.
echo 修复内容:
echo ✅ 真实浏览器 User-Agent
echo ✅ 完整的 HTTP 请求头
echo ✅ 增强的重试机制
echo ✅ YouTube 平台特殊优化
echo ✅ 代理和 Cookies 支持
echo.
echo 可选的高级配置:
echo - 设置代理: set VIDEO_PROXY_URL=http://proxy:port
echo - 设置 Cookies: set YOUTUBE_COOKIES_PATH=path\to\cookies.txt
echo.
echo 正在启动 DEV API 服务器...
echo 服务器地址: http://localhost:8001
echo 文档地址: http://localhost:8001/docs
echo 健康检查: http://localhost:8001/api/health
echo.

python start.py
