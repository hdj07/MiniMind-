@echo off
chcp 65001 >nul
setlocal
rem Full SFT: 905718 samples, batch 8, about 7.3 hours on RTX 2070 8GB
rem Output: out\full_sft_768.pth (overwritten every 1000 steps)
rem Optional args: run_sft_full.bat -BatchSize 6 -Epochs 1
rem Resume:        run_sft_full.bat -Resume
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0run_sft.ps1" -Data "dataset\sft_t2t_mini.jsonl" %*
set CODE=%ERRORLEVEL%
echo.
if not "%CODE%"=="0" echo Exit code: %CODE%
pause
exit /b %CODE%
