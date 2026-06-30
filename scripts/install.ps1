$ErrorActionPreference = "Stop"

$repoRoot = Split-Path -Parent $PSScriptRoot
$targetRoot = Join-Path $env:USERPROFILE ".kimi-webbridge"
$startupDir = [Environment]::GetFolderPath("Startup")
$runKey = "HKCU:\Software\Microsoft\Windows\CurrentVersion\Run"

$targetAutostart = Join-Path $targetRoot "autostart.ps1"
$targetBatch = Join-Path $targetRoot "start-kimi.bat"
$targetVbs = Join-Path $startupDir "KimiWebBridge.vbs"

if (-not (Test-Path -LiteralPath (Join-Path $targetRoot "bin\kimi-webbridge.exe"))) {
    throw "Kimi WebBridge is not installed at $targetRoot. Install Kimi WebBridge first, then run this installer."
}

Copy-Item -LiteralPath (Join-Path $repoRoot "scripts\autostart.ps1") -Destination $targetAutostart -Force
Copy-Item -LiteralPath (Join-Path $repoRoot "scripts\start-kimi.bat") -Destination $targetBatch -Force
Copy-Item -LiteralPath (Join-Path $repoRoot "scripts\KimiWebBridge.vbs") -Destination $targetVbs -Force

$runValue = "powershell.exe -NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File `"$targetAutostart`""
New-Item -Path $runKey -Force | Out-Null
New-ItemProperty -Path $runKey -Name "KimiWebBridge" -Value $runValue -PropertyType String -Force | Out-Null

& $targetAutostart
