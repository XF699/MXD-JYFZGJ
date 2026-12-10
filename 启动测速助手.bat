\ufeff@echo off
setlocal EnableExtensions EnableDelayedExpansion
chcp 65001 >nul
title Maple EXP Helper - One Click Launcher
cd /d "%~dp0"

echo.
echo ============================================
echo    MapleStory EXP Helper - One Click Start
echo ============================================
echo.

REM Locate the HTML page in the same folder.
set "HTML_FILE="
if exist "%~dp0冒险岛经验助手_105级OCR识别修正版.html" set "HTML_FILE=冒险岛经验助手_105级OCR识别修正版.html"
if not defined HTML_FILE if exist "%~dp0冒险岛经验助手_UI与经验翻译器优化版.html" set "HTML_FILE=冒险岛经验助手_UI与经验翻译器优化版.html"
if not defined HTML_FILE if exist "%~dp0index.html" set "HTML_FILE=index.html"
if not defined HTML_FILE (
    REM If there is no index.html, choose the most recently modified HTML file.
    for /f "delims=" %%F in ('dir /b /a-d /o-d "*.html" 2^>nul') do if not defined HTML_FILE set "HTML_FILE=%%F"
)
if not defined HTML_FILE (
    echo [ERROR] No HTML file was found beside this BAT file.
    echo Put index.html or the helper HTML in the same folder, then retry.
    pause
    exit /b 1
)

REM Check whether port 8000 is already listening.
powershell -NoProfile -ExecutionPolicy Bypass -Command "$c=New-Object Net.Sockets.TcpClient; try{$c.Connect('127.0.0.1',8000); exit 0}catch{exit 1}finally{$c.Dispose()}" >nul 2>&1
if not errorlevel 1 (
    echo [INFO] Port 8000 is already in use. Opening %HTML_FILE%.
    start "" "http://localhost:8000/%HTML_FILE%"
    exit /b 0
)

REM Prefer an existing Python installation.
set "PYTHON_CMD="
where py >nul 2>&1
if not errorlevel 1 (
    py -3 --version >nul 2>&1
    if not errorlevel 1 set "PYTHON_CMD=py -3"
)
if not defined PYTHON_CMD (
    where python >nul 2>&1
    if not errorlevel 1 (
        python --version >nul 2>&1
        if not errorlevel 1 set "PYTHON_CMD=python"
    )
)

REM If Python is missing, install from the official installer stored beside this BAT.
if not defined PYTHON_CMD (
    set "PY_INSTALLER="
    for %%F in ("%~dp0python-*.exe") do if exist "%%~fF" set "PY_INSTALLER=%%~fF"
    if not defined PY_INSTALLER (
        for %%F in ("%~dp0python*.exe") do if exist "%%~fF" set "PY_INSTALLER=%%~fF"
    )

    if defined PY_INSTALLER (
        echo [INFO] Python was not found. Installing from:
        echo        !PY_INSTALLER!
        echo [INFO] This may take a few minutes. Please wait...
        start /wait "" "!PY_INSTALLER!" /quiet InstallAllUsers=0 PrependPath=1 Include_launcher=1 Include_test=0
        REM Installer exit codes can request a restart; verify Python instead of trusting only the code.
        set "PATH=%LocalAppData%\Programs\Python;%LocalAppData%\Programs\Python\Python313;%LocalAppData%\Programs\Python\Python313\Scripts;%LocalAppData%\Microsoft\WindowsApps;%PATH%"
    ) else (
        echo [ERROR] Python is not installed and no Python installer was found.
        echo Put the official python-3.x.x-amd64.exe installer in this folder and run again.
        echo Download: https://www.python.org/downloads/windows/
        start "" "https://www.python.org/downloads/windows/"
        pause
        exit /b 1
    )

    REM Re-check after installation.
    where py >nul 2>&1
    if not errorlevel 1 (
        py -3 --version >nul 2>&1
        if not errorlevel 1 set "PYTHON_CMD=py -3"
    )
    if not defined PYTHON_CMD (
        where python >nul 2>&1
        if not errorlevel 1 (
            python --version >nul 2>&1
            if not errorlevel 1 set "PYTHON_CMD=python"
        )
    )
    if not defined PYTHON_CMD (
        echo [ERROR] The installer finished, but Python could not be detected.
        echo Restart Windows once, then run this BAT file again.
        pause
        exit /b 1
    )
)

echo [OK] Python is ready: %PYTHON_CMD%
echo [INFO] Starting local web server at http://localhost:8000/%HTML_FILE%
echo [INFO] Keep the server window open while using the helper.
echo.

REM Start the server in a separate console window.
start "Maple EXP Helper - Local Server" cmd /k %PYTHON_CMD% -m http.server 8000 --bind 127.0.0.1

REM Wait for the local server to become available.
set /a TRY=0
:WAIT_SERVER
powershell -NoProfile -ExecutionPolicy Bypass -Command "$c=New-Object Net.Sockets.TcpClient; try{$c.Connect('127.0.0.1',8000); exit 0}catch{exit 1}finally{$c.Dispose()}" >nul 2>&1
if not errorlevel 1 goto OPEN_PAGE
set /a TRY+=1
if %TRY% GEQ 20 (
    echo [ERROR] Server did not start on port 8000.
    echo Check whether another program is using this port.
    pause
    exit /b 1
)
timeout /t 1 /nobreak >nul
goto WAIT_SERVER

:OPEN_PAGE
start "" "http://localhost:8000/%HTML_FILE%"
echo [OK] Browser opened. You can start screen capture and EXP measurement.
exit /b 0
