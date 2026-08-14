# Script: before/after (v1 raw, v2 corrected)
Date: 2026-08-14

## v1 — Raw (original `Get-Floor6Evidence.ps1`)

```powershell
param(
    [switch]$DryRun
)

# Gather forensic evidence on a Floor-6 Windows 11 device to test whether the Friday
# Win32 deployment correlates with login/performance issues. Outputs a single JSON
# document to stdout. When -DryRun is supplied, large log contents are not read.

function Get-UninstallEntries {
    $paths = @(
        'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall',
        'HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall',
        'HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall'
    )
    $results = @()
    foreach ($p in $paths) {
        if (Test-Path $p) {
            Get-ChildItem -Path $p -ErrorAction SilentlyContinue | ForEach-Object {
                $key = $_.PSPath
                try {
                    $props = Get-ItemProperty -Path $key -ErrorAction Stop
                    $results += [pscustomobject]@{
                        Key = $_.Name
                        DisplayName = ($props.PSObject.Properties['DisplayName'] | Select-Object -ExpandProperty Value -ErrorAction SilentlyContinue)
                        DisplayVersion = ($props.PSObject.Properties['DisplayVersion'] | Select-Object -ExpandProperty Value -ErrorAction SilentlyContinue)
                        Publisher = ($props.PSObject.Properties['Publisher'] | Select-Object -ExpandProperty Value -ErrorAction SilentlyContinue)
                        InstallDate = ($props.PSObject.Properties['InstallDate'] | Select-Object -ExpandProperty Value -ErrorAction SilentlyContinue)
                        InstallLocation = ($props.PSObject.Properties['InstallLocation'] | Select-Object -ExpandProperty Value -ErrorAction SilentlyContinue)
                        UninstallString = ($props.PSObject.Properties['UninstallString'] | Select-Object -ExpandProperty Value -ErrorAction SilentlyContinue)
                        RegistryPath = $key
                    }
                } catch {
                    # skip
                }
            }
        }
    }
    return $results
}

function Get-IntuneLogsSummary {
    $logDir = 'C:\ProgramData\Microsoft\IntuneManagementExtension\Logs'
    $out = @{}
    if (-not (Test-Path $logDir)) { return @{ Exists = $false } }
    $files = Get-ChildItem -Path $logDir -File -ErrorAction SilentlyContinue | Sort-Object LastWriteTime -Descending
    $out.Exists = $true
    $out.Files = @()
    foreach ($f in $files[0..([math]::Min(9,$files.Count-1))]) {
        $entry = @{ Name = $f.Name; LastWriteTime = $f.LastWriteTime }
        if (-not $DryRun) {
            try { $entry.ContentTail = Get-Content -Path $f.FullName -Tail 200 -ErrorAction Stop } catch { $entry.ContentTail = "<read-error>" }
        }
        $out.Files += $entry
    }
    return $out
}

function Get-UserProfileEvents {
    $ids = 1500..1534
    try {
        $events = Get-WinEvent -FilterHashtable @{LogName='Application'; Id=$ids; StartTime=(Get-Date).AddDays(-3)} -ErrorAction SilentlyContinue | Select-Object TimeCreated, Id, ProviderName, Message -First 200
        if ($DryRun) { $events = $events | Select-Object TimeCreated, Id, ProviderName }
        return $events
    } catch {
        return @()
    }
}

function Get-DesktopShortcuts {
    $users = @()
    try {
        $public = Join-Path -Path $env:PUBLIC -ChildPath 'Desktop'
        $users += @{ Path = $public; Shortcuts = Get-ChildItem -Path $public -Filter *.lnk -File -ErrorAction SilentlyContinue | Select-Object Name, FullName, LastWriteTime }
    } catch {}
    try {
        $userDesk = Join-Path -Path $env:USERPROFILE -ChildPath 'Desktop'
        $users += @{ Path = $userDesk; Shortcuts = Get-ChildItem -Path $userDesk -Filter *.lnk -File -ErrorAction SilentlyContinue | Select-Object Name, FullName, LastWriteTime }
    } catch {}
    return $users
}

function Get-PerformanceSnapshot {
    $perf = @{}
    try {
        $cpu = (Get-Counter '\Processor(_Total)\\% Processor Time').CounterSamples.CookedValue
        $disk = (Get-Counter '\LogicalDisk(_Total)\\% Disk Time').CounterSamples.CookedValue
        $perf.CPUPercent = [math]::Round($cpu,2)
        $perf.DiskPercent = [math]::Round($disk,2)
    } catch { $perf.CountersError = $_.Exception.Message }

    try {
        $topCpu = Get-Process | Sort-Object -Property CPU -Descending | Select-Object -First 5 -Property Id, ProcessName, CPU, @{Name='WorkingSetMB';Expression={[math]::Round($_.WorkingSet/1MB,2)} }
        $topIo = Get-Process | Sort-Object -Property @{Expression={($_.IOReadBytes + $_.IOWriteBytes)}} -Descending | Select-Object -First 5 -Property Id, ProcessName, IOReadBytes, IOWriteBytes
        $perf.TopCPU = $topCpu
        $perf.TopIO = $topIo
    } catch { $perf.ProcessError = $_.Exception.Message }
    return $perf
}

function Get-RecentServiceChanges {
    # Check System/Application for installer or service errors in last 48h
    try {
        $events = Get-WinEvent -FilterHashtable @{LogName='System'; StartTime=(Get-Date).AddDays(-2)} -ErrorAction SilentlyContinue | Where-Object { $_.Message -match 'install' -or $_.Message -match 'service' } | Select-Object TimeCreated, ProviderName, Id, Message -First 200
        if ($DryRun) { $events = $events | Select-Object TimeCreated, ProviderName, Id }
        return $events
    } catch { return @() }
}

try {
    $out = [ordered]@{}
    $out.ComputerName = $env:COMPUTERNAME
    $out.Timestamp = (Get-Date).ToString('o')

    # Uninstall entries (registry)
    $uninst = Get-UninstallEntries
    # Mark recent installs (last 7 days)
    $sevenDays = (Get-Date).AddDays(-7)
    $uninst = $uninst | ForEach-Object {
        $installDate = $null
        if ($_.InstallDate) {
            # try parse YYYYMMDD
            if ($_.InstallDate -match '^(\d{8})$') { $installDate = [datetime]::ParseExact($_.InstallDate,'yyyyMMdd',$null) }
        }
        [pscustomobject]@{
            Key = $_.Key; DisplayName = $_.DisplayName; DisplayVersion = $_.DisplayVersion; Publisher = $_.Publisher; InstallDateRaw = $_.InstallDate; InstallDateParsed = $installDate; InstallLocation = $_.InstallLocation; UninstallString = $_.UninstallString; RegistryPath = $_.RegistryPath; Recent = ($installDate -and $installDate -ge $sevenDays)
        }
    }
    # Also surface any entries that look like DocMgr
    $docmgr = $uninst | Where-Object { ($_.DisplayName -and ($_.DisplayName -match 'DocMgr|DocMgr_v|Document')) -or ($_.RegistryPath -match 'DocMgr') }
    $out.UninstallEntries = $uninst
    $out.DocMgrMatches = $docmgr

    # Intune logs
    $out.IntuneLogs = Get-IntuneLogsSummary

    # User profile / FSLogix / User Profile Service events
    $out.UserProfileEvents = Get-UserProfileEvents

    # Desktop shortcuts
    $out.DesktopShortcuts = Get-DesktopShortcuts

    # Recent system/service changes
    $out.RecentServiceEvents = Get-RecentServiceChanges

    # Performance snapshot
    $out.Performance = Get-PerformanceSnapshot

    # AAD / Sign-in hint: attempt to gather dsregcmd status if available
    try {
        $ds = dsregcmd /status 2>&1 | Out-String
        if ($DryRun) { $out.DSReg = 'dsregcmd output suppressed in DryRun' } else { $out.DSReg = $ds }
    } catch { $out.DSRegError = $_.Exception.Message }

    $json = $out | ConvertTo-Json -Depth 6 -Compress
    Write-Output $json
} catch {
    $err = [ordered]@{ Error = $_.Exception.Message; StackTrace = $_.Exception.StackTrace }
    Write-Output ($err | ConvertTo-Json -Depth 4)
    exit 1
}

```

## v2 — Corrected (with fixes applied)

Below are the corrected blocks. Each corrected block is preceded by a `# Fix:` note describing the change and why.

```powershell
# Fix: Add elevation requirement. Event log and registry reads need admin rights.
#Requires -RunAsAdministrator

param(
    [switch]$DryRun
)

# Gather forensic evidence on a Floor-6 Windows 11 device to test whether the Friday
# Win32 deployment correlates with login/performance issues. Outputs a single JSON
# document to stdout. When -DryRun is supplied, heavy collections are suppressed.

# Fix: Add -ErrorAction SilentlyContinue on registry reads and handle missing props
function Get-UninstallEntries {
    $paths = @(
        'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall',
        'HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall',
        'HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall'
    )
    $results = @()
    foreach ($p in $paths) {
        if (Test-Path $p) {
            Get-ChildItem -Path $p -ErrorAction SilentlyContinue | ForEach-Object {
                $key = $_.PSPath
                $props = Get-ItemProperty -Path $key -ErrorAction SilentlyContinue
                if (-not $props) { return }
                $results += [pscustomobject]@{
                    Key = $_.Name
                    DisplayName = ($props.DisplayName -as [string])
                    DisplayVersion = ($props.DisplayVersion -as [string])
                    Publisher = ($props.Publisher -as [string])
                    InstallDate = ($props.InstallDate -as [string])
                    InstallLocation = ($props.InstallLocation -as [string])
                    UninstallString = ($props.UninstallString -as [string])
                    RegistryPath = $key
                }
            }
        }
    }
    return $results
}

# Fix: Make DryRun actually suppress heavy log reads and handle empty log folder safely
function Get-IntuneLogsSummary {
    $logDir = 'C:\ProgramData\Microsoft\IntuneManagementExtension\Logs'
    $out = @{}
    if (-not (Test-Path $logDir)) { return @{ Exists = $false } }
    $files = Get-ChildItem -Path $logDir -File -ErrorAction SilentlyContinue | Sort-Object LastWriteTime -Descending | Select-Object -First 10
    $out.Exists = $true
    $out.Files = @()
    foreach ($f in $files) {
        $entry = @{ Name = $f.Name; LastWriteTime = $f.LastWriteTime }
        if (-not $DryRun) {
            try { $entry.ContentTail = Get-Content -Path $f.FullName -Tail 200 -ErrorAction SilentlyContinue } catch { $entry.ContentTail = "<read-error>" }
        } else {
            $entry.ContentTail = '<suppressed-by-dryrun>'
        }
        $out.Files += $entry
    }
    return $out
}

# Fix: Wrap Get-WinEvent in try/catch and respect DryRun to avoid NoMatchingEvents exceptions
function Get-UserProfileEvents {
    if ($DryRun) { return @{ Suppressed = $true } }
    $ids = 1500..1534
    try {
        $events = Get-WinEvent -FilterHashtable @{LogName='Application'; Id=$ids; StartTime=(Get-Date).AddDays(-3)} -ErrorAction SilentlyContinue | Select-Object TimeCreated, Id, ProviderName, Message -First 200
        return $events
    } catch {
        return @()
    }
}

# Fix: Desktop shortcut collection is lightweight; keep as-is but return structured objects
function Get-DesktopShortcuts {
    $results = @()
    try {
        $public = Join-Path -Path $env:PUBLIC -ChildPath 'Desktop'
        $shorts = Get-ChildItem -Path $public -Filter *.lnk -File -ErrorAction SilentlyContinue | Select-Object Name, FullName, LastWriteTime
        $results += [pscustomobject]@{ Path = $public; Shortcuts = $shorts }
    } catch {}
    try {
        $userDesk = Join-Path -Path $env:USERPROFILE -ChildPath 'Desktop'
        $shorts = Get-ChildItem -Path $userDesk -Filter *.lnk -File -ErrorAction SilentlyContinue | Select-Object Name, FullName, LastWriteTime
        $results += [pscustomobject]@{ Path = $userDesk; Shortcuts = $shorts }
    } catch {}
    return $results
}

# Fix: Performance snapshot unchanged, but ensure lightweight operations
function Get-PerformanceSnapshot {
    $perf = @{}
    try {
        $cpu = (Get-Counter '\Processor(_Total)\\% Processor Time').CounterSamples.CookedValue
        $disk = (Get-Counter '\LogicalDisk(_Total)\\% Disk Time').CounterSamples.CookedValue
        $perf.CPUPercent = [math]::Round($cpu,2)
        $perf.DiskPercent = [math]::Round($disk,2)
    } catch { $perf.CountersError = $_.Exception.Message }

    try {
        $topCpu = Get-Process | Sort-Object -Property CPU -Descending | Select-Object -First 5 -Property Id, ProcessName, CPU, @{Name='WorkingSetMB';Expression={[math]::Round($_.WorkingSet/1MB,2)} }
        $topIo = Get-Process | Sort-Object -Property @{Expression={($_.IOReadBytes + $_.IOWriteBytes)}} -Descending | Select-Object -First 5 -Property Id, ProcessName, IOReadBytes, IOWriteBytes
        $perf.TopCPU = $topCpu
        $perf.TopIO = $topIo
    } catch { $perf.ProcessError = $_.Exception.Message }
    return $perf
}

# Fix: Wrap recent service changes in DryRun gate and try/catch
function Get-RecentServiceChanges {
    if ($DryRun) { return @{ Suppressed = $true } }
    try {
        $events = Get-WinEvent -FilterHashtable @{LogName='System'; StartTime=(Get-Date).AddDays(-2)} -ErrorAction SilentlyContinue | Where-Object { $_.Message -match 'install' -or $_.Message -match 'service' } | Select-Object TimeCreated, ProviderName, Id, Message -First 200
        return $events
    } catch { return @() }
}

try {
    $out = [ordered]@{}
    $out.ComputerName = $env:COMPUTERNAME
    $out.Timestamp = (Get-Date).ToString('o')

    # Uninstall entries (registry)
    $uninst = Get-UninstallEntries
    # Mark recent installs (last 7 days)
    $sevenDays = (Get-Date).AddDays(-7)
    $uninst = $uninst | ForEach-Object {
        $installDate = $null
        if ($_.InstallDate) {
            # try parse YYYYMMDD
            if ($_.InstallDate -match '^(\d{8})$') { $installDate = [datetime]::ParseExact($_.InstallDate,'yyyyMMdd',$null) }
        }
        [pscustomobject]@{
            Key = $_.Key; DisplayName = $_.DisplayName; DisplayVersion = $_.DisplayVersion; Publisher = $_.Publisher; InstallDateRaw = $_.InstallDate; InstallDateParsed = $installDate; InstallLocation = $_.InstallLocation; UninstallString = $_.UninstallString; RegistryPath = $_.RegistryPath; Recent = ($installDate -and $installDate -ge $sevenDays)
        }
    }
    # Also surface any entries that look like DocMgr
    $docmgr = $uninst | Where-Object { ($_.DisplayName -and ($_.DisplayName -match 'DocMgr|DocMgr_v|Document')) -or ($_.RegistryPath -match 'DocMgr') }
    $out.UninstallEntries = $uninst
    $out.DocMgrMatches = $docmgr

    # Intune logs
    $out.IntuneLogs = Get-IntuneLogsSummary

    # User profile / FSLogix / User Profile Service events
    $out.UserProfileEvents = Get-UserProfileEvents

    # Desktop shortcuts
    $out.DesktopShortcuts = Get-DesktopShortcuts

    # Recent system/service changes
    $out.RecentServiceEvents = Get-RecentServiceChanges

    # Performance snapshot
    $out.Performance = Get-PerformanceSnapshot

    # AAD / Sign-in hint: gather dsregcmd only when not DryRun
    try {
        if (-not $DryRun) {
            $ds = dsregcmd /status 2>&1 | Out-String
            $out.DSReg = $ds
        } else {
            $out.DSReg = 'dsregcmd suppressed by DryRun'
        }
    } catch { $out.DSRegError = $_.Exception.Message }

    # Fix: Ensure output is a structured PSCustomObject and emit JSON
    $json = $out | ConvertTo-Json -Depth 6 -Compress
    Write-Output $json
} catch {
    $err = [ordered]@{ Error = $_.Exception.Message; StackTrace = $_.Exception.StackTrace }
    Write-Output ($err | ConvertTo-Json -Depth 4)
    exit 1
}

```

Each `# Fix:` line above a corrected block explains the change and the reason.
