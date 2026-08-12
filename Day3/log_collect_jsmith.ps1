<#
log_collect_jsmith.ps1
Collects Security events related to a username from local workstation and optional domain controllers.
Usage examples:
  # Collect last 24 hours for user jsmith locally
  .\log_collect_jsmith.ps1 -Username jsmith

  # Collect specific window and include DCs
  .\log_collect_jsmith.ps1 -Username jsmith -StartTime (Get-Date).AddHours(-6) -EndTime (Get-Date) -DCs dc1,dc2 -ExportFullLog

Notes:
- Run elevated for best results (remote/evtx export/AD queries).
- Remote queries to DCs require appropriate privileges and firewall access.
- If ActiveDirectory module is available, the script will try to collect user AD details.
#>
param(
    [Parameter(Mandatory=$true)][string]$Username,
    [datetime]$StartTime = (Get-Date).AddDays(-1),
    [datetime]$EndTime = (Get-Date),
    [string[]]$DCs = @(),
    [string]$OutputDir = "$PWD\Logs\$Username_$(Get-Date -Format 'yyyyMMdd_HHmmss')",
    [switch]$ExportFullLog
)

New-Item -Path $OutputDir -ItemType Directory -Force | Out-Null
$eventIds = @(4625,4740,4722,4723,4724,4624)

function Get-UserEvents {
    param(
        [string]$ComputerName
    )
    Write-Output "Collecting events from $ComputerName"
    try {
        $filter = @{LogName='Security'; Id=$eventIds; StartTime=$StartTime; EndTime=$EndTime}
        if ($ComputerName) {
            $events = Get-WinEvent -FilterHashtable $filter -ComputerName $ComputerName -ErrorAction Stop
        } else {
            $events = Get-WinEvent -FilterHashtable $filter -ErrorAction Stop
        }
    } catch {
        Write-Warning "Failed to query Security log on $ComputerName: $_"
        return @()
    }

    # Filter events where username appears in properties or message
    $matches = $events | Where-Object {
        $props = ($_.Properties | ForEach-Object { $_.Value }) -join ' '
        ($props -and ($props -imatch "\b$Username\b")) -or ($_.Message -and ($_.Message -imatch "\b$Username\b"))
    }
    return $matches
}

# Collect from local machine
$localName = $env:COMPUTERNAME
$localEvents = Get-UserEvents -ComputerName $null
$localCsv = Join-Path $OutputDir "${localName}_events.csv"
$localXml = Join-Path $OutputDir "${localName}_events.clixml"
$localEvents | Select TimeCreated,Id,LevelDisplayName,MachineName,@{Name='Message';Expression={$_.Message}} | Export-Csv -Path $localCsv -NoTypeInformation -Encoding UTF8
$localEvents | Export-Clixml -Path $localXml
Write-Output "Saved local filtered events to: $localCsv and $localXml"

# Optionally export full Security log (evtx) - requires elevation
if ($ExportFullLog) {
    $evtxPath = Join-Path $OutputDir "${localName}_Security.evtx"
    try {
        wevtutil epl Security "$evtxPath"
        Write-Output "Exported full Security log to $evtxPath"
    } catch {
        Write-Warning "Failed to export full Security log: $_"
    }
}

# Collect from domain controllers if provided
if ($DCs -and $DCs.Length -gt 0) {
    foreach ($dc in $DCs) {
        $dcEvents = Get-UserEvents -ComputerName $dc
        $dcCsv = Join-Path $OutputDir "${dc}_events.csv"
        $dcXml = Join-Path $OutputDir "${dc}_events.clixml"
        $dcEvents | Select TimeCreated,Id,LevelDisplayName,MachineName,@{Name='Message';Expression={$_.Message}} | Export-Csv -Path $dcCsv -NoTypeInformation -Encoding UTF8
        $dcEvents | Export-Clixml -Path $dcXml
        Write-Output "Saved $dc filtered events to: $dcCsv and $dcXml"
        if ($ExportFullLog) {
            $evtxPath = Join-Path $OutputDir "${dc}_Security.evtx"
            try {
                wevtutil /r:$dc epl Security "$evtxPath"
                Write-Output "Exported full Security log from $dc to $evtxPath"
            } catch {
                Write-Warning "Failed to export full Security log from $dc: $_"
            }
        }
    }
}

# Try to collect AD user details if ActiveDirectory module present
if (Get-Module -ListAvailable -Name ActiveDirectory) {
    try {
        Import-Module ActiveDirectory -ErrorAction Stop
        $adUser = Get-ADUser -Identity $Username -Properties * -ErrorAction Stop
        $adPath = Join-Path $OutputDir "ADUser_$Username.json"
        $adUser | Select * | ConvertTo-Json -Depth 4 | Out-File -FilePath $adPath -Encoding UTF8
        Write-Output "Saved AD user details to $adPath"
    } catch {
        Write-Warning "ActiveDirectory module present but failed to query AD: $_"
    }
} else {
    Write-Output "ActiveDirectory module not available; skipping AD user detail collection."
}

# Collect basic local info
$sysInfoPath = Join-Path $OutputDir "system_info.txt"
@(
    "ComputerName: $localName",
    "CollectedForUser: $Username",
    "StartTime: $StartTime",
    "EndTime: $EndTime",
    "CollectedOn: $(Get-Date)"
) | Out-File -FilePath $sysInfoPath -Encoding UTF8

Write-Output "Collection complete. Results in: $OutputDir"
Write-Output "Zip archive: creating..."
$zipPath = Join-Path $OutputDir "${Username}_logs_$(Get-Date -Format 'yyyyMMdd_HHmmss').zip"
try {
    Add-Type -AssemblyName System.IO.Compression.FileSystem
    [System.IO.Compression.ZipFile]::CreateFromDirectory($OutputDir, $zipPath)
    Write-Output "Created archive: $zipPath"
} catch {
    Write-Warning "Failed to create zip archive: $_"
}

# End script
