<#
    Purpose: Show a quick summary of local computer health.
    Author: PowerShell Developer
    How to run:
        1. Open PowerShell.
        2. Navigate to the folder containing this script.
        3. Run: .\inherited.ps1
    Notes:
        - This script reads system information and displays it.
        - It does not change system settings or configuration.
#>

# Purpose: Collect the computer name and total physical memory.
$computerSystem = Get-CimInstance Win32_ComputerSystem

# Purpose: Determine how much free space exists on the C: drive.
$freeDiskSpaceBytes = Get-PSDrive C | Select-Object -ExpandProperty Free

# Purpose: Get the top five processes by memory usage.
$topProcessesByMemory = Get-Process | Sort-Object WS -Descending | Select-Object -First 5

# Purpose: Retrieve the most recent system events and keep only warnings/errors.
$systemWarningsOrErrors = Get-WinEvent -LogName System -MaxEvents 10 | Where-Object {$_.Level -eq 2}

# Purpose: Retrieve user profiles that have not been used for 90 days or more.
$staleUserProfiles = Get-CimInstance Win32_UserProfile | Where-Object {
    # Purpose: Exclude special system profiles and keep only profiles older than 90 days.
    -not $_.Special -and $_.LastUseTime -lt (Get-Date).AddDays(-90)}

# Purpose: Display the computer name and total physical memory.
Write-Host $computerSystem.Name $computerSystem.TotalPhysicalMemory

# Purpose: Display the free disk space in gigabytes.
Write-Host ([math]::Round($freeDiskSpaceBytes/1GB,2)) 'GB free'

# Purpose: Loop through each process and print its name and memory usage.
$topProcessesByMemory | ForEach-Object {
    # Purpose: Show the process name and working set size.
    Write-Host $_.Name $_.WS
}

# Purpose: Loop through each system warning/error and print its time and message.
$systemWarningsOrErrors | ForEach-Object {
    # Purpose: Display the timestamp and message for the event.
    Write-Host $_.TimeCreated $_.Message
}

# Purpose: Check whether stale profiles were found.
if ($staleUserProfiles.Count -gt 0) {
    # Purpose: Display the count of stale profiles when at least one exists.
    Write-Host 'Stale profiles:' $staleUserProfiles.Count
}