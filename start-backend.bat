@echo off
setlocal

set "ROOT=%~dp0"
set "BACKEND=%ROOT%backend"
set "LOGDIR=%ROOT%presentation_output\run_logs"
set "WATCHER=%ROOT%ensure-emulator-backend-link.ps1"

if not exist "%LOGDIR%" mkdir "%LOGDIR%"

if exist "%WATCHER%" (
  powershell -NoProfile -Command "$current = $PID; if (-not (Get-CimInstance Win32_Process | Where-Object { $_.ProcessId -ne $current -and $_.CommandLine -like '*ensure-emulator-backend-link.ps1*' })) { Start-Process powershell -WindowStyle Hidden -ArgumentList '-NoProfile -ExecutionPolicy Bypass -File ""%WATCHER%""' }"
)

cd /d "%BACKEND%"

if not exist node_modules (
  echo Installing backend dependencies...
  npm install
)

set "BACKEND_PORT=5217"
if exist "%BACKEND%\.env" (
  for /f "tokens=1,* delims==" %%A in ('findstr /b /c:"PORT=" "%BACKEND%\.env"') do set "BACKEND_PORT=%%B"
)

powershell -NoProfile -Command "if (Get-NetTCPConnection -LocalPort %BACKEND_PORT% -State Listen -ErrorAction SilentlyContinue) { exit 0 } exit 1" >nul 2>nul
if not errorlevel 1 (
  echo Backend is already running at http://127.0.0.1:%BACKEND_PORT%
  exit /b 0
)

echo Starting backend at http://127.0.0.1:%BACKEND_PORT%
powershell -NoProfile -Command "Start-Process -FilePath 'node' -ArgumentList 'src/index.js' -WorkingDirectory '%BACKEND%' -WindowStyle Hidden -RedirectStandardOutput '%LOGDIR%\backend.current.log' -RedirectStandardError '%LOGDIR%\backend.current.err.log'"
powershell -NoProfile -Command "Start-Sleep -Seconds 2; $p = Start-Process -FilePath 'curl.exe' -ArgumentList '--max-time','5','--silent','--fail','http://127.0.0.1:%BACKEND_PORT%/api/health' -NoNewWindow -Wait -PassThru; if ($p.ExitCode -eq 0) { Write-Host 'Backend started and health check passed: http://127.0.0.1:%BACKEND_PORT%'; exit 0 } else { Write-Host 'Backend health check failed'; exit 1 }"
