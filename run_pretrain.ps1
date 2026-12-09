param(
    [int]$Epochs = 1,
    [int]$BatchSize = 32,
    [switch]$Resume
)

$ErrorActionPreference = 'Stop'
$Root       = Split-Path -Parent $MyInvocation.MyCommand.Path
$Py         = Join-Path $Root '.venv\Scripts\python.exe'
$Data       = Join-Path $Root 'dataset\pretrain_t2t_mini.jsonl'
$TrainerDir = Join-Path $Root 'trainer'
$LogDir     = Join-Path $Root 'logs'

if (-not (Test-Path $Py))   { Write-Host "[ERROR] venv not found: $Py" -ForegroundColor Red; exit 1 }
if (-not (Test-Path $Data)) { Write-Host "[ERROR] dataset not found: $Data" -ForegroundColor Red; exit 1 }

New-Item -ItemType Directory -Force -Path $LogDir | Out-Null
$Log = Join-Path $LogDir ("pretrain_{0}.log" -f (Get-Date -Format 'yyyyMMdd_HHmmss'))

$used = 0
try { $used = [int](& nvidia-smi --query-gpu=memory.used --format=csv,noheader,nounits) } catch { }
if ($used -gt 1200) {
    Write-Host "[WARN] GPU already holds $used MiB. Pretraining needs ~7000 MiB on an 8 GB card." -ForegroundColor Yellow
    Write-Host "       Close ComfyUI or other GPU apps first, then rerun." -ForegroundColor Yellow
    $ans = Read-Host "Continue anyway? (y/N)"
    if ($ans -ne 'y') { exit 1 }
}

$pyArgs = @('-u', 'train_pretrain.py', '--epochs', $Epochs, '--batch_size', $BatchSize, '--log_interval', '50')
if ($Resume) { $pyArgs += @('--from_resume', '1') }

$env:PYTHONIOENCODING = 'utf-8'
$env:PYTHONUNBUFFERED   = '1'
try { [Console]::OutputEncoding = [System.Text.Encoding]::UTF8 } catch { }

Write-Host ""
Write-Host "Work dir : $TrainerDir"
Write-Host "Log file : $Log"
Write-Host "Params   : epochs=$Epochs batch_size=$BatchSize resume=$([int]$Resume.IsPresent)"
Write-Host "Model    : out\pretrain_768.pth  (saved every 1000 steps)"
Write-Host ""

$start = Get-Date
Push-Location $TrainerDir
try {
    & $Py @pyArgs 2>&1 | Tee-Object -FilePath $Log
    $code = $LASTEXITCODE
} finally {
    Pop-Location
}

$mins = [math]::Round(((Get-Date) - $start).TotalMinutes, 1)
Write-Host ""
if ($code -eq 0) {
    Write-Host "[DONE] finished in $mins min" -ForegroundColor Green
    Write-Host "       weights -> $(Join-Path $Root 'out\pretrain_768.pth')"
    Write-Host "       test    -> .\.venv\Scripts\python.exe eval_llm.py --weight pretrain"
} else {
    Write-Host "[FAILED] exit code $code after $mins min. See log: $Log" -ForegroundColor Red
}
exit $code
