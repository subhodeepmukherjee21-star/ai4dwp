<#
manual_update_install.ps1
Helper to install a standalone MSU update via wusa.exe and collect logs.
Usage: .\manual_update_install.ps1 -MsuPath C:\path\to\update.msu -OutputDir .\Logs
Run elevated.
#>
param(
    [Parameter(Mandatory=$true)][string]$MsuPath,
    [string]$OutputDir = "$PSScriptRoot\Logs\ManualUpdate_$(Get-Date -Format 'yyyyMMdd_HHmmss')"
)

if (-not (Test-Path $MsuPath)) { Write-Error "MSU path not found: $MsuPath"; exit 1 }
New-Item -Path $OutputDir -ItemType Directory -Force | Out-Null

Write-Output "Installing MSU: $MsuPath"
Start-Process -FilePath 'wusa.exe' -ArgumentList "`"$MsuPath`" /quiet /norestart" -Wait -NoNewWindow

Write-Output "Collecting Windows Update log"
try {
    $wuLog = Join-Path $OutputDir 'WindowsUpdate.log'
    Get-WindowsUpdateLog -LogPath $wuLog
    Write-Output "Saved WindowsUpdate.log to $wuLog"
} catch {
    Write-Warning "Get-WindowsUpdateLog failed: $_"
}

# Collect CBS/DISM logs
Copy-Item -Path 'C:\Windows\Logs\CBS\CBS.log' -Destination $OutputDir -ErrorAction SilentlyContinue
Copy-Item -Path 'C:\Windows\Logs\DISM\dism.log' -Destination $OutputDir -ErrorAction SilentlyContinue

Write-Output "Manual install attempt complete. Inspect logs in $OutputDir"
