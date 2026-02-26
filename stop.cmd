@echo off
setlocal

set "ROOT=%~dp0"
set "STATE_DIR=%ROOT%.local"
set "PID_FILE=%STATE_DIR%\server.pid"

if not exist "%PID_FILE%" (
  echo [OK] Server is not running ^(no PID file^).
  exit /b 0
)

set /p PID=<"%PID_FILE%"
if "%PID%"=="" (
  del "%PID_FILE%" >nul 2>&1
  echo [OK] Cleared empty PID file.
  exit /b 0
)

powershell -NoProfile -Command "if (Get-Process -Id %PID% -ErrorAction SilentlyContinue) { Stop-Process -Id %PID% -Force; exit 0 } else { exit 1 }"
if errorlevel 1 (
  echo [WARN] PID %PID% not found. Removed stale PID file.
) else (
  echo [OK] Stopped server process PID %PID%.
)

del "%PID_FILE%" >nul 2>&1
exit /b 0
