<#
run_dism_sfc.ps1
Runs DISM health checks and SFC, captures logs to the Day3 Logs folder.
Run elevated.
#>
param(
    [string]$OutputDir = "$PSScriptRoot\Logs\DISM_SFC_$(Get-Date -Format 'yyyyMMdd_HHmmss')"
)

New-Item -Path $OutputDir -ItemType Directory -Force | Out-Null

Write-Output "Running DISM /Online /Cleanup-Image /CheckHealth"
DISM /Online /Cleanup-Image /CheckHealth | Tee-Object -FilePath (Join-Path $OutputDir 'DISM_CheckHealth.txt')

Write-Output "Running DISM /Online /Cleanup-Image /ScanHealth"
DISM /Online /Cleanup-Image /ScanHealth | Tee-Object -FilePath (Join-Path $OutputDir 'DISM_ScanHealth.txt')

Write-Output "Running DISM /Online /Cleanup-Image /RestoreHealth"
DISM /Online /Cleanup-Image /RestoreHealth /LimitAccess | Tee-Object -FilePath (Join-Path $OutputDir 'DISM_RestoreHealth.txt')

Write-Output "Running sfc /scannow"
sfc /scannow | Tee-Object -FilePath (Join-Path $OutputDir 'SFC_scannow.txt')

# Copy DISM and CBS logs
$dismLog = 'C:\Windows\Logs\DISM\dism.log'
$cbsLog = 'C:\Windows\Logs\CBS\CBS.log'
try {
    Copy-Item -Path $dismLog -Destination $OutputDir -ErrorAction SilentlyContinue
    Copy-Item -Path $cbsLog -Destination $OutputDir -ErrorAction SilentlyContinue
    Write-Output "Copied DISM and CBS logs to $OutputDir"
} catch {
    Write-Warning "Failed to copy one or more logs: $_"
}

Write-Output "DISM and SFC run complete. Results in: $OutputDir"
