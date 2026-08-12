<#
.SYNOPSIS
    Archive and clean up Windows event logs safely on endpoints.
.DESCRIPTION
    This script archives event logs older than a configurable number of days,
    clears them if archived successfully, supports a dry run, and logs every action.
    It also supports rollback from a saved manifest and avoids re-archiving logs
    when today's archive file already exists.
.NOTES
    Designed for PowerShell 5.1 on Windows endpoints.
#>
[CmdletBinding()]
param(
    [switch]
    $DryRun,

    [int]
    $DaysOlderThan = 3,

    [switch]
    $Rollback,

    [string]
    $ArchivePath = "$PSScriptRoot\EventLogArchives",

    [string]
    $LogPath = "$PSScriptRoot\Logs",

    [string]
    $ManifestPath
)

# Create folder structure and runtime variables.
$ErrorActionPreference = 'Stop'
$RunTimestamp = Get-Date -Format 'yyyyMMdd_HHmmss'
$LogFile = Join-Path $LogPath "Archive-EventLogs_$RunTimestamp.log"
$ManifestFile = Join-Path $ArchivePath "RollbackManifest_$RunTimestamp.json"

function Write-Log {
    param(
        [string]$Message,
        [string]$Level = 'INFO'
    )

    $Timestamp = Get-Date -Format 'yyyy-MM-dd HH:mm:ss'
    $Line = "[$Timestamp] [$Level] $Message"

    try {
        Add-Content -Path $LogFile -Value $Line -ErrorAction Stop
    }
    catch {
        Write-Host "Unable to write to log file: $($_.Exception.Message)" -ForegroundColor Yellow
    }

    if ($Level -eq 'ERROR') {
        Write-Host $Line -ForegroundColor Red
    }
    elseif ($Level -eq 'WARN') {
        Write-Host $Line -ForegroundColor Yellow
    }
    else {
        Write-Host $Line
    }
}

function Ensure-Directory {
    param(
        [string]$Path
    )

    if (-not (Test-Path -Path $Path)) {
        try {
            New-Item -Path $Path -ItemType Directory -Force | Out-Null
            Write-Log "Created directory: $Path"
        }
        catch {
            throw "Failed to create directory '$Path': $($_.Exception.Message)"
        }
    }
}

function Get-SafeArchiveFileName {
    param(
        [string]$LogName
    )

    $SafeName = $LogName -replace '[\\/:*?"<>|]', '_' -replace '\s+', '_'
    return "$SafeName_$((Get-Date).ToString('yyyyMMdd')).evtx"
}

function Get-TargetLogs {
    param(
        [datetime]$CutoffDate
    )

    $targetLogs = @()
    $logs = @()

    try {
        $logs = Get-WinEvent -ListLog * -ErrorAction Stop
    }
    catch {
        Write-Log "Primary event log enumeration failed: $($_.Exception.Message)" 'WARN'
        Write-Log 'Falling back to wevtutil and individual log inspection.'

        try {
            $logNames = & wevtutil.exe el 2>&1 | Where-Object { $_ -and $_ -notmatch '^(Error|The system cannot find the file specified|Could not find)'}
            foreach ($logName in $logNames) {
                try {
                    $logs += Get-WinEvent -ListLog $logName -ErrorAction Stop
                }
                catch {
                    Write-Log "Cannot inspect log '$logName': $($_.Exception.Message)" 'WARN'
                }
            }
        }
        catch {
            throw "Unable to list event logs: $($_.Exception.Message)"
        }
    }

    foreach ($log in $logs) {
        try {
            if ($null -eq $log.LastWriteTime) {
                continue
            }

            if ($log.LastWriteTime -lt $CutoffDate -and $log.RecordCount -gt 0) {
                $targetLogs += [PSCustomObject]@{
                    LogName      = $log.LogName
                    RecordCount  = $log.RecordCount
                    LastWrite    = $log.LastWriteTime
                }
            }
        }
        catch {
            Write-Log "Skipping log '$($log.LogName)' due to evaluation error: $($_.Exception.Message)" 'WARN'
        }
    }

    return $targetLogs
}

function Backup-EventLogFile {
    param(
        [string]$LogName,
        [string]$DestinationFile
    )

    try {
        Backup-EventLog -LogName $LogName -Path $DestinationFile -ErrorAction Stop
        Write-Log "Backed up '$LogName' to '$DestinationFile'"
        return $true
    }
    catch {
        Write-Log "Backup-EventLog failed for '$LogName': $($_.Exception.Message)" 'WARN'
        try {
            & wevtutil.exe epl "$LogName" "$DestinationFile" | Out-Null
            Write-Log "Backed up '$LogName' using wevtutil to '$DestinationFile'"
            return $true
        }
        catch {
            Write-Log "Fallback wevtutil export failed for '$LogName': $($_.Exception.Message)" 'ERROR'
            return $false
        }
    }
}

function Clear-EventLogSafe {
    param(
        [string]$LogName
    )

    try {
        Clear-EventLog -LogName $LogName -ErrorAction Stop
        Write-Log "Cleared event log '$LogName'"
        return $true
    }
    catch {
        Write-Log "Clear-EventLog failed for '$LogName': $($_.Exception.Message)" 'WARN'
        try {
            & wevtutil.exe cl "$LogName" | Out-Null
            Write-Log "Cleared event log '$LogName' using wevtutil"
            return $true
        }
        catch {
            Write-Log "Fallback wevtutil clear failed for '$LogName': $($_.Exception.Message)" 'ERROR'
            return $false
        }
    }
}

function Restore-FromManifest {
    param(
        [string]$ManifestFilePath
    )

    if (-not (Test-Path -Path $ManifestFilePath)) {
        throw "Rollback manifest not found: $ManifestFilePath"
    }

    $manifest = Get-Content -Path $ManifestFilePath -Raw | ConvertFrom-Json
    Write-Log "Starting rollback using manifest '$ManifestFilePath'"

    $restoreCount = 0
    $errorCount = 0

    foreach ($entry in $manifest.LogEntries) {
        $archive = $entry.ArchiveFile
        $logName = $entry.LogName

        if (-not (Test-Path -Path $archive)) {
            Write-Log "Archive file missing for rollback: $archive" 'ERROR'
            $errorCount++
            continue
        }

        try {
            Restore-EventLog -LogName $logName -Path $archive -ErrorAction Stop
            Write-Log "Restored '$logName' from '$archive'"
            $restoreCount++
            continue
        }
        catch {
            Write-Log "Restore-EventLog failed for '$logName': $($_.Exception.Message)" 'WARN'
        }

        try {
            & wevtutil.exe im "$archive" | Out-Null
            Write-Log "Imported events into '$logName' from '$archive' using wevtutil"
            $restoreCount++
        }
        catch {
            Write-Log "Rollback import failed for '$logName': $($_.Exception.Message)" 'ERROR'
            $errorCount++
        }
    }

    Write-Log "Rollback complete. Restores: $restoreCount, Errors: $errorCount"
}

function Write-Summary {
    param(
        [int]$Processed,
        [int]$Archived,
        [int]$Skipped,
        [int]$Records,
        [int]$Errors,
        [bool]$IsDryRun
    )

    Write-Log "Summary: Processed=$Processed, Archived=$Archived, Skipped=$Skipped, RecordsAffected=$Records, Errors=$Errors"
    if ($IsDryRun) {
        Write-Log 'Dry run complete; no changes were made.'
    }
    else {
        Write-Log "Results stored in log file: $LogFile"
    }
}

# Ensure output directories exist before processing.
Ensure-Directory -Path $LogPath
Ensure-Directory -Path $ArchivePath
Write-Log "Script started. DryRun=$DryRun, DaysOlderThan=$DaysOlderThan, Rollback=$Rollback"

if ($Rollback) {
    try {
        if (-not $ManifestPath) {
            $manifestFiles = Get-ChildItem -Path $ArchivePath -Filter 'RollbackManifest_*.json' | Sort-Object LastWriteTime -Descending
            if ($manifestFiles.Count -eq 0) {
                throw "No rollback manifest found in '$ArchivePath'"
            }
            $ManifestPath = $manifestFiles[0].FullName
            Write-Log "Using latest manifest for rollback: $ManifestPath"
        }

        Restore-FromManifest -ManifestFilePath $ManifestPath
        Write-Log 'Rollback operation finished.'
        return
    }
    catch {
        Write-Log "Rollback failed: $($_.Exception.Message)" 'ERROR'
        return
    }
}

if ($DaysOlderThan -lt 1) {
    Write-Log 'DaysOlderThan must be 1 or higher. Defaulting to 3 days.' 'WARN'
    $DaysOlderThan = 3
}

$cutoffDate = (Get-Date).AddDays(-$DaysOlderThan)
Write-Log "Targeting logs with last write time older than $cutoffDate"

$targets = Get-TargetLogs -CutoffDate $cutoffDate
$totalLogs = $targets.Count
$totalRecords = ($targets | Measure-Object -Property RecordCount -Sum).Sum

if ($totalLogs -eq 0) {
    Write-Log 'No event logs qualify for archival at this time.'
    Write-Summary -Processed 0 -Archived 0 -Skipped 0 -Records 0 -Errors 0 -IsDryRun $DryRun
    return
}

Write-Log "Found $totalLogs eligible event logs, total records $totalRecords"

if ($DryRun) {
    foreach ($entry in $targets) {
        Write-Log "Dry run: would archive '$($entry.LogName)' with $($entry.RecordCount) records, last write $($entry.LastWrite)"
    }
    Write-Summary -Processed $totalLogs -Archived 0 -Skipped 0 -Records $totalRecords -Errors 0 -IsDryRun $true
    return
}

$processed = 0
$archived = 0
$skipped = 0
$errors = 0
$manifestEntries = @()

foreach ($entry in $targets) {
    $processed++
    $archiveName = Get-SafeArchiveFileName -LogName $entry.LogName
    $archiveFile = Join-Path $ArchivePath $archiveName

    if (Test-Path -Path $archiveFile) {
        Write-Log "Skipping '$($entry.LogName)' because today's archive file already exists: $archiveFile" 'WARN'
        $skipped++
        continue
    }

    try {
        $backupSuccess = Backup-EventLogFile -LogName $entry.LogName -DestinationFile $archiveFile
        if (-not $backupSuccess) {
            $errors++
            continue
        }

        $clearSuccess = Clear-EventLogSafe -LogName $entry.LogName
        if (-not $clearSuccess) {
            $errors++
            continue
        }

        $archived++
        $manifestEntries += [PSCustomObject]@{
            LogName     = $entry.LogName
            ArchiveFile = $archiveFile
            RecordCount = $entry.RecordCount
            LastWrite   = $entry.LastWrite
        }
    }
    catch {
        Write-Log "Failed processing '$($entry.LogName)': $($_.Exception.Message)" 'ERROR'
        $errors++
    }
}

if ($manifestEntries.Count -gt 0) {
    try {
        $manifest = [PSCustomObject]@{
            RunDate      = Get-Date
            DaysOlderThan = $DaysOlderThan
            TargetCount  = $totalLogs
            ArchivedLogs = $archived
            LogEntries   = $manifestEntries
        }
        $manifest | ConvertTo-Json -Depth 5 | Set-Content -Path $ManifestFile -Encoding UTF8
        Write-Log "Created rollback manifest: $ManifestFile"
    }
    catch {
        Write-Log "Unable to write rollback manifest: $($_.Exception.Message)" 'ERROR'
        $errors++
    }
}

Write-Summary -Processed $processed -Archived $archived -Skipped $skipped -Records $totalRecords -Errors $errors -IsDryRun $false
