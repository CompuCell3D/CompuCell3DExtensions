@echo off
setlocal

set "SCRIPT_DIR=%~dp0"
set "SCRIPT_PATH=%SCRIPT_DIR%build_all_maboss.ps1"

if not exist "%SCRIPT_PATH%" (
    echo ERROR: PowerShell build script not found:
    echo        %SCRIPT_PATH%
    exit /b 1
)

if "%~1"=="" (
    powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%SCRIPT_PATH%"
) else (
    powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%SCRIPT_PATH%" -CondaRoot "%~1"
)

set "EXIT_CODE=%ERRORLEVEL%"
if not "%EXIT_CODE%"=="0" (
    echo MaBoSS build failed with exit code %EXIT_CODE%.
)

exit /b %EXIT_CODE%
