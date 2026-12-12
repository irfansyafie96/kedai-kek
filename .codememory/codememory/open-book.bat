@echo off
cd /d "%~dp0\.viewer"

:: 1. Detect Real Python (bypass Microsoft Store 0KB dummy alias)
set "PY_CMD="

:: Check 'py' launcher
py -c "import sys" >nul 2>&1
if %errorlevel% equ 0 set "PY_CMD=py"

:: Check 'python' (verify it can actually execute code, not the WindowsApps dummy)
if "%PY_CMD%"=="" (
    python -c "import sys" >nul 2>&1
    if %errorlevel% equ 0 set "PY_CMD=python"
)

:: Auto-detect common Python installation paths if PATH is missing
if "%PY_CMD%"=="" (
    for /d %%D in ("%LOCALAPPDATA%\Python\pythoncore*") do (
        if exist "%%D\python.exe" set "PY_CMD=%%D\python.exe"
    )
)
if "%PY_CMD%"=="" (
    for /d %%D in ("%LOCALAPPDATA%\Programs\Python\Python*") do (
        if exist "%%D\python.exe" set "PY_CMD=%%D\python.exe"
    )
)
if "%PY_CMD%"=="" (
    for /d %%D in ("C:\Python*") do (
        if exist "%%D\python.exe" set "PY_CMD=%%D\python.exe"
    )
)

if "%PY_CMD%"=="" (
    echo.
    echo ======================================================================
    echo [CodeMemory Error] Real Python was not found in your PATH.
    echo Windows is executing the dummy Microsoft Store shortcut.
    echo.
    echo HOW TO FIX:
    echo 1. Open Windows Settings -^> Apps -^> Advanced app settings -^> App execution aliases
    echo    Turn OFF "App Installer (python.exe)" and "App Installer (python3.exe)"
    echo 2. Re-open terminal or reinstall Python with "[x] Add python.exe to PATH"
    echo ======================================================================
    echo.
    pause
    exit /b 1
)

:: 2. Check if mkdocs is installed, auto-install via "%PY_CMD% -m pip"
"%PY_CMD%" -m mkdocs --version >nul 2>&1
if %errorlevel% neq 0 (
    echo.
    echo [CodeMemory] 'mkdocs-material' is not installed.
    echo [CodeMemory] Installing documentation dependencies automatically via "%PY_CMD%" -m pip...
    echo.
    set "PYYAML_FORCE_LIBYAML=0"
    "%PY_CMD%" -m pip uninstall -y pyyaml-pure >nul 2>&1
    "%PY_CMD%" -m pip install mkdocs-material
)

:: 3. Sync notes (also writes port.txt + dev_addr from codememory.config.json) and launch viewer
"%PY_CMD%" sync.py
if %errorlevel% neq 0 (
    echo.
    echo [CodeMemory Error] Sync script failed.
    pause
    exit /b 1
)

set "PORT=8000"
if exist port.txt set /p PORT=<port.txt
start http://localhost:%PORT%
"%PY_CMD%" -m mkdocs serve
if %errorlevel% neq 0 (
    echo.
    echo ======================================================================
    echo [CodeMemory] Viewer encountered an error and stopped.
    echo ======================================================================
    echo.
    pause
)
