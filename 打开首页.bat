@echo off
chcp 65001 >nul
cd /d "%~dp0"

set HOST=locasellercentral.amazon.co.uk
set PORT=8080

:: Stop old server on this port
for /f "tokens=5" %%a in ('netstat -aon ^| findstr ":%PORT% " ^| findstr LISTENING') do (
  taskkill /F /PID %%a >nul 2>&1
)

findstr /C:"%HOST%" "%SystemRoot%\System32\drivers\etc\hosts" >nul 2>&1
if %errorlevel% neq 0 (
  echo.
  echo [!] hosts not configured - domain will not resolve
  echo     Run "setup-hosts.bat" as Administrator first ^(one time only^)
  echo.
  choice /C YN /M "Configure hosts now"
  if not errorlevel 2 call "%~dp0setup-hosts.bat"
)

echo.
echo Starting demo server...
echo URL: http://%HOST%:%PORT%/home
echo Close this window to stop.
echo.

start "Seller Central Demo" powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0serve.ps1"
timeout /t 2 /nobreak >nul

findstr /C:"%HOST%" "%SystemRoot%\System32\drivers\etc\hosts" >nul 2>&1
if %errorlevel% equ 0 (
  start "" "http://%HOST%:%PORT%/home"
) else (
  start "" "http://localhost:%PORT%/home"
)
