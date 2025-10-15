@echo off
chcp 65001 >nul
setlocal enabledelayedexpansion

title Video Download API Server - Windows Production

echo ==========================================
echo   Video Download API - Windows Server
echo ==========================================
echo [*] Optimized for connection reset issues
echo [*] Auto-restart and error handling
echo [*] Start time: %date% %time%
echo ==========================================
echo.

REM Check Python environment
echo [*] Checking Python environment...
python --version >nul 2>&1
if %errorlevel% neq 0 (
    echo [ERROR] Python not found. Please install Python 3.8+
    echo [INFO] Download: https://www.python.org/downloads/
    pause
    exit /b 1
)

REM Display Python version
for /f "tokens=2" %%i in ('python --version 2^>^&1') do set PYTHON_VERSION=%%i
echo [OK] Python version: %PYTHON_VERSION%

REM Check pip
pip --version >nul 2>&1
if %errorlevel% neq 0 (
    echo [ERROR] pip not found. Please check Python installation
    pause
    exit /b 1
)

REM Check and install dependencies
echo [*] Checking Python dependencies...
python -c "import fastapi, uvicorn, yt_dlp" >nul 2>&1
if %errorlevel% neq 0 (
    echo [WARN] Dependencies missing, installing...
    echo [*] Installing packages, please wait...
    pip install -r requirements.txt -i https://pypi.tuna.tsinghua.edu.cn/simple/
    if %errorlevel% neq 0 (
        echo [WARN] Install failed with mirror, trying default source...
        pip install -r requirements.txt
        if %errorlevel% neq 0 (
            echo [ERROR] Installation failed. Please install manually
            echo [INFO] Run: pip install -r requirements.txt
            pause
            exit /b 1
        )
    )
    echo [OK] Dependencies installed
) else (
    echo [OK] Dependencies check passed
)

REM Check FFmpeg (optional)
ffmpeg -version >nul 2>&1
if %errorlevel% neq 0 (
    echo [WARN] FFmpeg not installed, audio extraction will be limited
    echo [INFO] Download: https://ffmpeg.org/download.html
) else (
    echo [OK] FFmpeg installed
)

REM Check core files
echo [*] Checking core files...
if not exist "start_production.py" (
    echo [ERROR] Missing core file: start_production.py
    pause
    exit /b 1
)

if not exist "api\main.py" (
    echo [ERROR] Missing API file: api\main.py
    pause
    exit /b 1
)

echo [OK] Core files check passed

REM Set optimized environment variables
echo [*] Setting Windows server optimization parameters...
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
echo [*] Server Configuration:
echo   - Listen address: %HOST%:%PORT%
echo   - Auto-restart: Enabled (unlimited)
echo   - Connection timeout: %TIMEOUT_KEEP_ALIVE%s
echo   - Concurrency limit: %LIMIT_CONCURRENCY% connections
echo   - Request limit: %LIMIT_MAX_REQUESTS% per connection
echo.
echo [*] Windows Optimization Features:
echo   - Auto handle connection reset (WinError 10054)
echo   - ProactorEventLoop optimization
echo   - Crash auto-restart mechanism
echo   - Memory leak protection
echo.
echo [*] Access URLs:
echo   - Homepage: http://localhost:%PORT%
echo   - API Docs: http://localhost:%PORT%/docs
echo   - Health Check: http://localhost:%PORT%/api/health
echo.
echo [INFO] Press Ctrl+C to stop service
echo ==========================================
echo.

REM Create log directory
if not exist "logs" mkdir logs

REM Start optimized production server
echo [*] Starting server...
echo [*] Log file: api_server.log
echo [*] Monitor command: python monitor_service.py
echo.

:RESTART_LOOP
python start_production.py
set EXIT_CODE=%errorlevel%

REM Handle service stop
echo.
echo ==========================================
echo Service stopped - %date% %time%
echo ==========================================

REM Check if abnormal exit
if %EXIT_CODE% neq 0 (
    echo.
    echo [WARN] Service exited abnormally. Error code: %EXIT_CODE%
    echo.
    echo [*] Troubleshooting suggestions:
    echo 1. Check if port %PORT% is occupied
    echo 2. Review api_server.log for detailed errors
    echo 3. Verify firewall settings allow port %PORT%
    echo 4. Check system resource usage
    echo.
    echo [*] Common debug commands:
    echo   netstat -an ^| findstr %PORT%  (check port)
    echo   tasklist ^| findstr python     (view Python processes)
    echo   curl http://localhost:%PORT%/api/health  (health check)
    echo.
    
    REM Ask for restart
    set /p RESTART_CHOICE="Restart service? (y/N): "
    if /i "!RESTART_CHOICE!"=="y" (
        echo.
        echo [*] Restarting service...
        echo.
        goto RESTART_LOOP
    )
) else (
    echo [OK] Service exited normally
)

echo.
echo Thank you for using Video Download API Service
pause
