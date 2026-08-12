# Archive-EventLogs.ps1

This PowerShell script archives old Windows event logs and clears them safely on endpoints.
It includes dry-run support, configurable age filtering, rollback manifest creation, logging, and idempotency.

## Usage

Run the script from PowerShell 5.1:

    .\Archive-EventLogs.ps1 [-DryRun] [-DaysOlderThan <int>] [-ArchivePath <path>] [-LogPath <path>]
    .\Archive-EventLogs.ps1 -Rollback [-ManifestPath <path>]

## Parameters

- `-DryRun`
  - Shows the event logs that would be archived and prints the total record count.
  - No changes are made.

- `-DaysOlderThan <int>`
  - Only target event logs with a `LastWriteTime` older than this many days.
  - Default: `3`.

- `-Rollback`
  - Restores event logs from the latest rollback manifest found in the archive folder.
  - If `-ManifestPath` is provided, it restores using that specific manifest file.

- `-ArchivePath <path>`
  - Directory where archived `.evtx` files are stored.
  - Default: `.\EventLogArchives` relative to the script location.

- `-LogPath <path>`
  - Directory where action logs are written.
  - Default: `.\Logs` relative to the script location.

- `-ManifestPath <path>`
  - Optional path to a specific rollback manifest JSON file.
  - Only used with `-Rollback`.

## Behavior

- Identifies event logs older than the configured `DaysOlderThan` cutoff.
- Archives each eligible log to a dated `.evtx` file.
- Skips any log that already has a same-day archive file to preserve idempotency.
- Clears each archived log after successful backup.
- Writes a timestamped log file for every execution.
- Creates a rollback manifest that records archived logs and archive file locations.

## Safety Features

- `DryRun` ensures no changes are made while previewing results.
- `Try/Catch` is used around all critical operations.
- The script logs every action and any errors.
- Rollback restores from the generated manifest if needed.

## Example commands

    .\Archive-EventLogs.ps1 -DryRun
    .\Archive-EventLogs.ps1 -DaysOlderThan 5
    .\Archive-EventLogs.ps1 -ArchivePath C:\Temp\EventArchives -LogPath C:\Temp\EventLogs
    .\Archive-EventLogs.ps1 -Rollback
    .\Archive-EventLogs.ps1 -Rollback -ManifestPath C:\Temp\EventArchives\RollbackManifest_20260812_123456.json
