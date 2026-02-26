@echo off
setlocal EnableDelayedExpansion

set "ROOT=%~dp0"
set "STATE_DIR=%ROOT%.local"
set "PID_FILE=%STATE_DIR%\server.pid"
set "LOG_FILE=%STATE_DIR%\server.log"
set "ERR_FILE=%STATE_DIR%\server.err.log"
set "PORT=8765"

set "SITE_DIR="
for /d %%D in ("%ROOT%*") do (
  if /I not "%%~nxD"==".git" if /I not "%%~nxD"==".local" (
    if exist "%%~fD\index.html" set "SITE_DIR=%%~fD"
  )
)

if "%SITE_DIR%"=="" (
  echo [ERROR] Could not find site folder. Ensure a subfolder has index.html.
  exit /b 1
)

if not exist "%SITE_DIR%\index.html" (
  echo [ERROR] Missing "%SITE_DIR%\index.html".
  exit /b 1
)

if not exist "%STATE_DIR%" mkdir "%STATE_DIR%"

if exist "%PID_FILE%" (
  set /p PID=<"%PID_FILE%"
  if not "!PID!"=="" (
    powershell -NoProfile -Command "if (Get-Process -Id !PID! -ErrorAction SilentlyContinue) { exit 0 } else { exit 1 }"
    if not errorlevel 1 (
      echo [OK] Server already running at http://127.0.0.1:%PORT% ^(PID !PID!^)
      exit /b 0
    )
  )
  del "%PID_FILE%" >nul 2>&1
)

powershell -NoProfile -Command "$inUse = Get-NetTCPConnection -LocalPort %PORT% -State Listen -ErrorAction SilentlyContinue; if ($inUse) { exit 10 } else { exit 0 }"
if "%errorlevel%"=="10" (
  echo [ERROR] Port %PORT% is already in use.
  echo Stop old process first, then run start.cmd again.
  exit /b 1
)

powershell -NoProfile -Command "$p = Start-Process -FilePath python -ArgumentList '-m','http.server','%PORT%' -WorkingDirectory '%SITE_DIR%' -RedirectStandardOutput '%LOG_FILE%' -RedirectStandardError '%ERR_FILE%' -PassThru; Set-Content -Path '%PID_FILE%' -Value $p.Id -Encoding ascii"

if not exist "%PID_FILE%" (
  echo [ERROR] Failed to start server. Check Python installation.
  exit /b 1
)

set /p NEW_PID=<"%PID_FILE%"
if "%NEW_PID%"=="" (
  echo [ERROR] Failed to capture server PID.
  exit /b 1
)

echo [OK] Server started at http://127.0.0.1:%PORT% ^(PID %NEW_PID%^)
echo [OK] Log file: %LOG_FILE%
echo [OK] Error log: %ERR_FILE%

exit /b 0
