@echo off
setlocal EnableDelayedExpansion

set "ROOT=%~dp0"
set "STATE_DIR=%ROOT%.local"
set "PID_FILE=%STATE_DIR%\server.pid"
set "PORT=8765"

if exist "%PID_FILE%" (
  set /p PID=<"%PID_FILE%"
  if not "!PID!"=="" (
    powershell -NoProfile -Command "if (Get-Process -Id !PID! -ErrorAction SilentlyContinue) { exit 0 } else { exit 1 }"
    if not errorlevel 1 (
      echo [RUNNING] http://127.0.0.1:%PORT% ^(PID !PID!^)
      exit /b 0
    )
  )
  echo [WARN] Stale PID file found. Run stop.cmd once.
  exit /b 1
)

powershell -NoProfile -Command "$inUse = Get-NetTCPConnection -LocalPort %PORT% -State Listen -ErrorAction SilentlyContinue; if ($inUse) { exit 10 } else { exit 0 }"
if "%errorlevel%"=="10" (
  echo [WARN] Port %PORT% is occupied by another process.
  exit /b 1
)

echo [STOPPED] Server is not running.
exit /b 0
