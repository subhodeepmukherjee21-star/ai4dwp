<#
check_resources.ps1
Checks disk, partition (including recovery), memory, pagefile and top processes.
Run non-elevated for read-only queries; elevation required for some partition details.
#>
param(
    [string]$OutputDir = "$PSScriptRoot\Logs\Resources_$(Get-Date -Format 'yyyyMMdd_HHmmss')"
)

New-Item -Path $OutputDir -ItemType Directory -Force | Out-Null

Write-Output "Collecting volumes and free space"
Get-Volume | Select DriveLetter,FileSystemLabel,Size,SizeRemaining | Sort-Object DriveLetter | Format-Table -AutoSize | Out-File (Join-Path $OutputDir 'volumes.txt')

Write-Output "Collecting partitions (disk/partition details)"
Get-Disk | Format-Table -AutoSize | Out-File (Join-Path $OutputDir 'disks.txt')
Get-Partition | Select DiskNumber,PartitionNumber,Type,Size,Offset | Format-Table -AutoSize | Out-File (Join-Path $OutputDir 'partitions.txt')

Write-Output "Attempting to identify Recovery partitions"
Get-Partition | Where-Object { $_.GptType -match 'Recovery' -or $_.Type -match 'Recovery' } | Select DiskNumber,PartitionNumber,Size | Format-Table -AutoSize | Out-File (Join-Path $OutputDir 'recovery_partitions.txt') -ErrorAction SilentlyContinue

Write-Output "Collecting memory and pagefile info"
Get-ComputerInfo | Select CsTotalPhysicalMemory,OsName,OsVersion | Out-File (Join-Path $OutputDir 'computerinfo.txt')
Get-CimInstance -ClassName Win32_PageFileUsage | Out-File (Join-Path $OutputDir 'pagefile.txt')

Write-Output "Top 15 processes by memory"
Get-Process | Sort-Object -Property WS -Descending | Select -First 15 | Format-Table Id,ProcessName,WS,PM | Out-File (Join-Path $OutputDir 'top_processes.txt')

Write-Output "Resource collection complete. Output: $OutputDir"
