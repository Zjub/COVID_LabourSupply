@echo off
setlocal
where python >nul 2>nul
if not errorlevel 1 (
  python "%~dp0serve_dashboard.py" --open
) else (
  py -3 "%~dp0serve_dashboard.py" --open
)
if errorlevel 1 (
  echo.
  echo Could not start the dashboard. If it is already running, open http://127.0.0.1:8616/ in your browser.
  pause
)
