@echo off
chcp 65001 >nul
setlocal
rem Resume full SFT from checkpoints\full_sft_768_resume.pth
rem Stop the running window with Ctrl+C, then double-click this file to continue.
rem Keep batch_size / data / epochs unchanged between sessions.
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0run_sft.ps1" -Data "dataset\sft_t2t_mini.jsonl" -Resume %*
set CODE=%ERRORLEVEL%
echo.
if not "%CODE%"=="0" echo Exit code: %CODE%
pause
exit /b %CODE%
