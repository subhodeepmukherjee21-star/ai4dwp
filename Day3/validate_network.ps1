<#
validate_network.ps1
Performs basic network checks for Windows Update connectivity and WinHTTP proxy settings.
Run elevated for full diagnostics.
#>
param(
    [string]$OutputDir = "$PSScriptRoot\Logs\Network_$(Get-Date -Format 'yyyyMMdd_HHmmss')",
    [string[]]$Endpoints = @('update.microsoft.com','www.microsoft.com','download.windowsupdate.com','download.microsoft.com','ntservicepack.microsoft.com')
)

New-Item -Path $OutputDir -ItemType Directory -Force | Out-Null

Write-Output "Checking WinHTTP proxy"
netsh winhttp show proxy | Out-File (Join-Path $OutputDir 'winhttp_proxy.txt')

Write-Output "Checking services: BITS, wuauserv, cryptSvc"
Get-Service bits,wuauserv,cryptSvc | Select Name,Status,StartType | Format-Table -AutoSize | Out-File (Join-Path $OutputDir 'services.txt')

foreach ($e in $Endpoints) {
    Write-Output "Testing connectivity to $e"
    try {
        $t = Test-NetConnection -ComputerName $e -Port 443 -InformationLevel Quiet
        $out = "Endpoint: $e - TCP 443 reachable: $t"
        $out | Out-File -FilePath (Join-Path $OutputDir 'endpoints.txt') -Append
    } catch {
        "Endpoint test failed for $e: $_" | Out-File -FilePath (Join-Path $OutputDir 'endpoints.txt') -Append
    }
}

# Optional: short HTTP GET to a Microsoft URL to check TLS/HTTP(S) passthrough
try {
    $resp = Invoke-WebRequest -Uri 'https://www.microsoft.com' -UseBasicParsing -TimeoutSec 15
    "HTTP GET to www.microsoft.com returned status $($resp.StatusCode)" | Out-File (Join-Path $OutputDir 'http_check.txt')
} catch {
    "HTTP GET failed: $_" | Out-File (Join-Path $OutputDir 'http_check.txt')
}

Write-Output "Network validation complete. Output: $OutputDir"
