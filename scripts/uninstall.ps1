$ErrorActionPreference = "Stop"

$startupVbs = Join-Path ([Environment]::GetFolderPath("Startup")) "KimiWebBridge.vbs"
$runKey = "HKCU:\Software\Microsoft\Windows\CurrentVersion\Run"

Remove-ItemProperty -Path $runKey -Name "KimiWebBridge" -ErrorAction SilentlyContinue
Remove-Item -LiteralPath $startupVbs -Force -ErrorAction SilentlyContinue

Write-Output "Removed Kimi WebBridge autostart entries. The Kimi WebBridge installation itself was not removed."
