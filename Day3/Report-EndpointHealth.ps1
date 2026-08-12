<#
.SYNOPSIS
    Endpoint Health Report for DWP engineers.
.DESCRIPTION
    Collects system uptime, free disk space, reboot pending status,
    top processes by memory and CPU, and recent system log errors.
    This script is read-only and does not modify system state.
#>

# Section 1: System uptime
# This retrieves the operating system boot time and calculates how long the system has been running.
$os = Get-CimInstance -ClassName Win32_OperatingSystem
$uptime = (Get-Date) - $os.LastBootUpTime
Write-Host "System Uptime: $($uptime.Days) days, $($uptime.Hours) hours, $($uptime.Minutes) minutes"

# Section 2: Free disk space
# This lists local fixed disks and reports free space and total capacity in GB.
$logicalDisks = Get-CimInstance -ClassName Win32_LogicalDisk -Filter "DriveType=3"
Write-Host "`nFree Disk Space (local fixed disks):"
$logicalDisks | Select-Object DeviceID, @{Name='FreeSpaceGB';Expression={[math]::Round($_.FreeSpace / 1GB, 2)}}, @{Name='TotalSizeGB';Expression={[math]::Round($_.Size / 1GB, 2)}} | Format-Table -AutoSize

# Section 3: Whether a reboot is pending
# This checks known registry locations that indicate a pending reboot.
# VERIFY: This line reads registry values; confirm read-only access is acceptable in your environment.
$rebootPending = $false
$pendingKeys = @(
    'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Component Based Servicing\RebootPending',
    'HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager',
    'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\WindowsUpdate\Auto Update\RebootRequired'
)

foreach ($key in $pendingKeys) {
    if (Test-Path $key) {
        $rebootPending = $true
        break
    }
}
Write-Host "`nReboot Pending: $rebootPending"

# Section 4: Top 5 processes by memory (Working set)
# This sorts running processes by working set memory and displays the top five.
Write-Host "`nTop 5 Processes by Memory (Working Set):"
Get-Process |
    Sort-Object -Property WS -Descending |
    Select-Object -First 5 `
        Name,
        @{Name='ExecutablePath';Expression={if ($_.MainModule) { $_.MainModule.FileName } elseif ($_.Path) { $_.Path } else { $null } }},
        Id,
        @{Name='WorkingSetMB';Expression={[math]::Round($_.WS / 1MB, 2)}},
        @{Name='CPUSeconds';Expression={[math]::Round($_.CPU, 2)}} |
    Format-Table -AutoSize

# Section 5: Top 5 processes by CPU
# This sorts running processes by total CPU time and displays the top five.
Write-Host "`nTop 5 Processes by CPU (Total CPU Seconds):"
Get-Process |
    Sort-Object -Property CPU -Descending |
    Select-Object -First 5 `
        Name,
        @{Name='ExecutablePath';Expression={if ($_.MainModule) { $_.MainModule.FileName } elseif ($_.Path) { $_.Path } else { $null } }},
        Id,
        @{Name='CPUSeconds';Expression={[math]::Round($_.CPU, 2)}},
        @{Name='WorkingSetMB';Expression={[math]::Round($_.WS / 1MB, 2)}} |
    Format-Table -AutoSize

# Section 6: Last 5 system log errors
# This queries the System event log for the most recent error entries.
# VERIFY: This line reads the Windows Event Log; ensure you have permission to view System events.
Write-Host "`nLast 5 System Log Errors:"
Get-EventLog -LogName System -EntryType Error -Newest 5 | Select-Object TimeGenerated, Source, EventID, Message | Format-Table -AutoSize
