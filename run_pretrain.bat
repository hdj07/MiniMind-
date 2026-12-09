@echo off
chcp 65001 >nul
setlocal
rem Double-click to train with defaults (epochs=1, batch_size=32).
rem With args:  run_pretrain.bat -Epochs 2 -BatchSize 24
rem Resume:     run_pretrain.bat -Resume
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0run_pretrain.ps1" %*
set CODE=%ERRORLEVEL%
echo.
if not "%CODE%"=="0" echo Exit code: %CODE%
pause
exit /b %CODE%
