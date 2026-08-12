# Requires -Version 5.1
<##
.SYNOPSIS
    Safe temp file cleanup for Windows endpoints.

.DESCRIPTION
    Scans a target folder for files older than a configurable number of days, moves eligible files to a backup folder,
    logs every action, handles locked files safely, and supports rollback.

.PARAMETER DryRun
    Shows the files that would be removed without modifying the filesystem.

.PARAMETER DaysOld
    Only target files older than this many days. Defaults to 0.

.PARAMETER TargetPath
    The folder to scan for cleanup. Defaults to the user's TEMP folder.

.PARAMETER Rollback
    Restores files from the most recent backup session.

.PARAMETER BackupFolder
    Optionally restore from a specific backup session folder.
#>

[CmdletBinding()]
param(
    [switch]$DryRun,
    [int]$DaysOld = 0,
    [string]$TargetPath = "$env:TEMP",
    [switch]$Rollback,
    [string]$BackupFolder
)

function Write-Log {
    param([string]$Message)

    $timestamp = Get-Date -Format 'yyyy-MM-dd HH:mm:ss'
    $entry = "$timestamp`t$Message"
    Write-Host $entry
    Add-Content -Path $LogFile -Value $entry
}

# Determine script directories and log files.
$ScriptDirectory = Split-Path -Parent $MyInvocation.MyCommand.Path
$LogDirectory = Join-Path $ScriptDirectory 'Logs'
if (-not (Test-Path -Path $LogDirectory)) {
    New-Item -Path $LogDirectory -ItemType Directory -Force | Out-Null
}
$LogFile = Join-Path $LogDirectory ("Cleanup-TempFiles_{0:yyyyMMdd_HHmmss}.log" -f (Get-Date))
New-Item -Path $LogFile -ItemType File -Force | Out-Null

# Validate parameter values.
if ($DaysOld -lt 0) {
    Write-Log "ERROR: DaysOld must be 0 or greater."
    throw "DaysOld must be 0 or greater."
}

# Resolve the target path to a normalized full path.
try {
    $ResolvedTarget = (Resolve-Path -Path $TargetPath -ErrorAction Stop).ProviderPath
} catch {
    Write-Log "ERROR: Unable to resolve TargetPath '$TargetPath'. $_"
    throw
}

# Create a common backup root directory.
$BackupRoot = Join-Path $ScriptDirectory 'Backups'
if (-not (Test-Path -Path $BackupRoot)) {
    New-Item -Path $BackupRoot -ItemType Directory -Force | Out-Null
}

function Get-LatestBackup {
    Get-ChildItem -Path $BackupRoot -Directory -ErrorAction SilentlyContinue |
        Sort-Object Name -Descending |
        Select-Object -First 1
}

function Restore-Backup {
    param(
        [string]$RestoreFolder,
        [string]$RestoreTarget
    )

    if (-not (Test-Path -Path $RestoreFolder)) {
        Write-Log "ERROR: Backup folder not found: $RestoreFolder"
        throw "Backup folder not found: $RestoreFolder"
    }

    $restoreCount = 0
    $skipCount = 0
    $errorCount = 0

    Write-Log "Restoring files from backup: $RestoreFolder"
    $backupFiles = Get-ChildItem -Path $RestoreFolder -File -Recurse -ErrorAction Stop

    foreach ($backupFile in $backupFiles) {
        $relativePath = $backupFile.FullName.Substring($RestoreFolder.Length).TrimStart('\')
        $destinationPath = Join-Path $RestoreTarget $relativePath
        $destinationDir = Split-Path -Path $destinationPath -Parent

        try {
            if (-not (Test-Path -Path $destinationDir)) {
                New-Item -Path $destinationDir -ItemType Directory -Force | Out-Null
            }

            if (Test-Path -Path $destinationPath) {
                Write-Log "SKIP: Destination already exists, restore skipped: $destinationPath"
                $skipCount++
                continue
            }

            if ($DryRun) {
                Write-Log "DRY RUN: Would restore $($backupFile.FullName) to $destinationPath"
                $restoreCount++
                continue
            }

            Move-Item -LiteralPath $backupFile.FullName -Destination $destinationPath -ErrorAction Stop
            Write-Log "Restored: $destinationPath"
            $restoreCount++
        } catch {
            Write-Log "ERROR restoring file $($backupFile.FullName): $($_.Exception.Message)"
            $errorCount++
        }
    }

    Write-Log "Restore summary: Restored=$restoreCount, SkippedExisting=$skipCount, Errors=$errorCount"
}

function Perform-Cleanup {
    $thresholdDate = (Get-Date).AddDays(-$DaysOld)
    $sessionBackup = Join-Path $BackupRoot ("Backup_{0:yyyyMMdd_HHmmss}" -f (Get-Date))
    $scanCount = 0
    $matchCount = 0
    $deletedCount = 0
    $lockedCount = 0
    $errorCount = 0

    if (-not $DryRun) {
        New-Item -Path $sessionBackup -ItemType Directory -Force | Out-Null
        Write-Log "Backup session created: $sessionBackup"
    }

    Write-Log "Scanning '$ResolvedTarget' for files older than $DaysOld day(s)."
    $allFiles = Get-ChildItem -Path $ResolvedTarget -File -Recurse -ErrorAction SilentlyContinue
    foreach ($file in $allFiles) {
        $scanCount++

        if ($file.LastWriteTime -ge $thresholdDate) {
            continue
        }

        if ($file.FullName.StartsWith($BackupRoot, [System.StringComparison]::OrdinalIgnoreCase)) {
            continue
        }

        $matchCount++
        $relativePath = $file.FullName.Substring($ResolvedTarget.Length).TrimStart('\')
        $backupPath = Join-Path $sessionBackup $relativePath
        $backupDir = Split-Path -Path $backupPath -Parent

        try {
            if ($DryRun) {
                Write-Log "DRY RUN: Would delete $($file.FullName)"
                continue
            }

            if (-not (Test-Path -Path $backupDir)) {
                New-Item -Path $backupDir -ItemType Directory -Force | Out-Null
            }

            Move-Item -LiteralPath $file.FullName -Destination $backupPath -ErrorAction Stop
            Write-Log "Moved to backup: $($file.FullName) -> $backupPath"
            $deletedCount++
        } catch [System.IO.IOException] {
            Write-Log "LOCKED: Could not move file because it is in use: $($file.FullName)"
            $lockedCount++
        } catch {
            Write-Log "ERROR: Failed to process $($file.FullName): $($_.Exception.Message)"
            $errorCount++
        }
    }

    if (-not $DryRun) {
        Write-Log "Backup details: $sessionBackup"
    }

    Write-Log "Cleanup summary: Scanned=$scanCount, Eligible=$matchCount, Processed=$deletedCount, Locked=$lockedCount, Errors=$errorCount"
    if (-not $DryRun) {
        Write-Log "Use -Rollback -BackupFolder '$sessionBackup' to restore files if needed."
    }
}

# Main execution logic.
if ($Rollback) {
    Write-Log "Rollback mode enabled."

    if ($BackupFolder) {
        $backupToRestore = Resolve-Path -Path $BackupFolder -ErrorAction Stop | Select-Object -ExpandProperty ProviderPath
    } else {
        $latest = Get-LatestBackup
        if (-not $latest) {
            Write-Log "ERROR: No backups found under $BackupRoot."
            throw "No backups found."
        }
        $backupToRestore = $latest.FullName
    }

    Restore-Backup -RestoreFolder $backupToRestore -RestoreTarget $ResolvedTarget
} else {
    Perform-Cleanup
}
