<#
clear_update_cache.ps1
Stops update services, renames SoftwareDistribution and catroot2 to force Windows Update to recreate them, then restarts services.
Run elevated.
#>
param(
    [switch]$RestartAfter = $false
)

Write-Output "Stopping Windows Update services"
net stop wuauserv
net stop cryptSvc
net stop bits
net stop trustedinstaller

$sd = 'C:\Windows\SoftwareDistribution'
$cat = 'C:\Windows\System32\catroot2'
try {
    if (Test-Path $sd) { Rename-Item -Path $sd -NewName "SoftwareDistribution.old.$((Get-Date).ToString('yyyyMMddHHmmss'))" -ErrorAction Stop }
    if (Test-Path $cat) { Rename-Item -Path $cat -NewName "catroot2.old.$((Get-Date).ToString('yyyyMMddHHmmss'))" -ErrorAction Stop }
    Write-Output "Renamed SoftwareDistribution and catroot2 (if present)"
} catch {
    Write-Warning "Failed to rename folders: $_"
}

Write-Output "Starting services"
net start bits
net start cryptSvc
net start wuauserv
net start trustedinstaller

if ($RestartAfter) {
    Write-Output "Restarting the computer as requested"
    Restart-Computer -Force
}

Write-Output "Update cache clear complete. Note: if an update was mid-install, a reboot may be required to fully reset state."
