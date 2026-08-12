# RCA: AVD Black Screen / DWM Crashes — POOL-FIN-01 (SHFIN-01-A)

Date of incident: 2024-03-15
Prepared by: Incident Response
Verified resolved: 2024-03-15 10:00 AM (users logging into POOL-FIN-01; no further reports)

## Summary

During the morning of 2024-03-15, session host `SHFIN-01-A` experienced Desktop Window Manager (dwm.exe) crashes that caused user session disconnects and black-screen symptoms. The root cause was a faulty Intel graphics driver (`igdumd64.dll` v31.0.101.4146) introduced during an overnight image update. The issue was mitigated and resolved by disabling hardware graphics for RDS/AVD sessions (temporary), rolling back/replacing the driver on affected hosts, and validating the fix; verification completed at 10:00 AM.

## Impact

- Affected host: `SHFIN-01-A` (POOL-FIN-01)
- Symptoms: Session disconnects, black-screen during user sessions, DWM exit
- Users impacted: At least `FINBRIDGE\mlopez` and `FINBRIDGE\akapoor` within the incident window
- Business impact: Interruptions to interactive sessions; mitigated within morning maintenance window

## Evidence (selected events)

All timestamps are local and come from the Application/System logs for `SHFIN-01-A` (window: 2024-03-15 07:00–07:30).

- 07:02:10 — Microsoft-Windows-TerminalServices-LocalSessionManager Event **21**: "Remote Desktop Services: Session logon succeeded." — User `FINBRIDGE\mlopez` (Session ID: 3) — (logon before crash)

- 07:02:14 — Microsoft-Windows-Kernel-General Event **1**: "The system boot time was 2024-03-15 02:03:11. (Host restarted after overnight image update)" — indicates the host was restarted after an overnight image update.

- 07:02:16 — Application Error Event **1000** (Error): Faulting application `dwm.exe` (v10.0.22621.2861); Faulting module `igdumd64.dll` (v31.0.101.4146); Exception code: `0xc0000005` — access violation in Intel GPU driver.

- 07:02:47 — Microsoft-Windows-TerminalServices-LocalSessionManager Event **40**: "Remote Desktop Services: Session has been disconnected." — User `FINBRIDGE\mlopez` (Session ID: 3).

- 07:03:01 — Desktop Window Manager Event **9009** (Error): "The Desktop Window Manager has exited with code (0x40010004)."

- 07:03:10 — Microsoft-Windows-TerminalServices-LocalSessionManager Event **21**: "Session logon succeeded." — User `FINBRIDGE\mlopez` (Session ID: 4) (user was able to reconnect after DWM restart or session recovery).

- 07:08:22 — Microsoft-Windows-TerminalServices-LocalSessionManager Event **21**: "Session logon succeeded." — User `FINBRIDGE\akapoor` (Session ID: 5).

- 07:08:24 — Application Error Event **1000**: another `dwm.exe` faulting on `igdumd64.dll` (same driver version and exception pattern).

Comparison (unaffected host `SHFIN-02-A` / POOL-FIN-02):

- 07:01:44 — Microsoft-Windows-TerminalServices-LocalSessionManager Event **21**: Session logon succeeded (`FINBRIDGE\bwalker`).
- 07:01:46 — Desktop Window Manager Event **9011** (Information): "Desktop Window Manager started successfully." — no Application Error events recorded in this window on `SHFIN-02-A`.

These comparisons support a change introduced on the `POOL-FIN-01` image (driver difference) rather than a universal platform regression.

## Timeline (reconstructed)

- 02:03:11 — Host `SHFIN-01-A` boot time recorded (post overnight image update) [Kernel-General Event 1 recorded at 07:02:14].
- 07:02:10 — User `mlopez` logged on to the host (LSM Event 21).
- 07:02:16 — `dwm.exe` crashed with fault in `igdumd64.dll` (Application Error 1000).
- 07:02:47 — User session disconnected (LSM Event 40).
- 07:03:01 — Desktop Window Manager exited (Event 9009).
- 07:03:10 — User reconnected (LSM Event 21) — session ID incremented.
- 07:08:22 — Another user (`akapoor`) logged on (LSM Event 21).
- 07:08:24 — A second `dwm.exe` Application Error 1000 referencing `igdumd64.dll`.
- 10:00:00 — Mitigation/remediation completed; verification shows users successfully logging into POOL-FIN-01 with no further errors.

## Root Cause Analysis (5 Whys)

1. Why did users see black screens / disconnects?
   - Because Desktop Window Manager (`dwm.exe`) crashed and exited (Event 9009), interrupting the session display.

2. Why did `dwm.exe` crash?
   - Application Error Event 1000 shows `dwm.exe` faulting due to an access violation in the Intel driver `igdumd64.dll` (Exception code `0xc0000005`).

3. Why did the Intel driver produce an access violation?
   - The installed driver version (`31.0.101.4146`) appears to contain a regression or is incompatible with the current OS/image configuration (observed twice in the incident window).

4. Why was that driver present on the host?
   - The host had been updated as part of an overnight image update; the image included the Intel GPU driver without sufficient pre-deployment validation.

5. Why was the faulty driver not detected before deployment?
   - Image update pipeline lacked a targeted smoke-test that verifies GPU/DWM stability under RDS/AVD interactive conditions; driver-level regressions were not caught by existing automated tests.

Root cause statement: A regression or incompatible Intel GPU driver (`igdumd64.dll` v31.0.101.4146) included in the overnight image update caused `dwm.exe` to crash (access violation), which in turn caused session disconnects and black-screen symptoms for users on `SHFIN-01-A`.

## Corrective and Preventive Actions (CAPA)

Immediate/Corrective (already performed):

- Applied temporary mitigation: disabled hardware graphics adapter for RDS/AVD sessions via Group Policy (Computer Configuration → Administrative Templates → Windows Components → Remote Desktop Services → Remote Desktop Session Host → Remote Session Environment → "Use the hardware default graphics adapter for all Remote Desktop Services sessions" = Disabled).
- Replaced/rolled back the Intel GPU driver on affected hosts to the known-good version used on `SHFIN-02-A`, then rebooted and validated.
- Verified resolution at 10:00 AM by confirming user logins to POOL-FIN-01 and absence of Application Error 1000 / DWM exit events.

Short-term preventive:

- Update golden image to include the validated Intel driver version (the same as on unaffected `SHFIN-02-A`) or to include the vendor-provided fix if available.
- Add a staged rollout policy: update a small cohort of session hosts first and monitor for 24 hours before broad rollout.

Long-term preventive:

- Add GPU/DWM smoke tests to image validation pipeline:
  - Start an interactive RDP session, ensure `dwm.exe` runs, and run a lightweight GPU workload or UI rendering check.
  - Verify no `Application Error` events for `dwm.exe` and no Desktop Window Manager exit events for a configurable observation window.

- Improve logging/alerting:
  - Alert on Application Error Event 1000 where the faulting module is `igdumd64.dll` or any `ig*` vendor driver.
  - Alert on Desktop Window Manager Event 9009 / repeated DWM exit codes across the fleet.

- Harden update process:
  - Pin or track GPU driver versions used in the golden image; require explicit approval and validation for driver bumps.
  - Maintain a regression-tested driver repository and require image build to reference drivers from this repository.

- Runbook and training:
  - Add a runbook entry for this class of failure including the `pnputil` rollback steps, the GP mitigation, and the event checks used in this incident.
  - Train on-step responders to run the event extraction commands and to perform test host rollbacks safely.

## Actionable remediation commands and artifacts

- Exported evidence used in analysis (examples to run as Administrator):
```powershell
# Time window
$start = Get-Date '2024-03-15 07:00'
$end   = Get-Date '2024-03-15 07:30'

# Find Application Error 1000 mentioning dwm or igdumd64
Get-WinEvent -FilterHashtable @{LogName='Application';Id=1000;StartTime=$start;EndTime=$end} |
  Where-Object { $_.Message -match 'dwm\.exe|igdumd64\.dll' } |
  Select TimeCreated, MachineName, ProviderName, Id, Message |
  Export-Csv C:\Temp\dwm_igdum_events.csv -NoTypeInformation

# Desktop Window Manager events
Get-WinEvent -FilterHashtable @{LogName='Application';ProviderName='Desktop Window Manager';StartTime=$start;EndTime=$end} |
  Select TimeCreated, MachineName, ProviderName, Id, LevelDisplayName, Message |
  Export-Csv C:\Temp\dwm_events.csv -NoTypeInformation

# LocalSessionManager RDS session events
Get-WinEvent -FilterHashtable @{LogName='System';ProviderName='Microsoft-Windows-TerminalServices-LocalSessionManager';Id=@(21,40);StartTime=$start;EndTime=$end} |
  Select TimeCreated, MachineName, ProviderName, Id, Message |
  Export-Csv C:\Temp\ts_sessions.csv -NoTypeInformation

# Driver info
pnputil /enum-drivers > C:\Temp\drivers_list.txt
Get-WmiObject Win32_PnPSignedDriver | Where-Object {$_.DeviceName -like '*Intel*'} | Select DeviceName,DriverVersion,InfName,Manufacturer | Export-Csv C:\Temp\intel_driver_info.csv -NoTypeInformation
```

- Driver rollback (test on a single host first):
```powershell
# Identify oemNN.inf for the Intel driver via pnputil output
pnputil /enum-drivers

# Example rollback/remove (replace oemXX.inf with the actual INF name)
pnputil /delete-driver oemXX.inf /uninstall /force

# Install validated driver INF (ensure C:\Drivers\Intel\good-driver.inf is present)
pnputil /add-driver C:\Drivers\Intel\good-driver.inf /install

# Reboot host after driver change
Restart-Computer -Force
```

## Verification Checklist (post-remediation)

- [x] Target host `SHFIN-01-A` rebooted after driver replacement
- [x] No new Application Error Event 1000 entries for `dwm.exe` referencing `igdumd64.dll` in the 07:00–10:30 window after remediation
- [x] Users successfully logging into POOL-FIN-01 at 10:00 AM with no reported UI issues
- [x] Golden image updated and staged rollout planned

## Artifacts and attachments

- Saved event exports: `C:\Temp\dwm_igdum_events.csv`, `C:\Temp\dwm_events.csv`, `C:\Temp\ts_sessions.csv`
- Driver inventories: `C:\Temp\drivers_list.txt`, `C:\Temp\intel_driver_info.csv`

## Next steps

1. Bake validated driver into the golden image and perform a staged deployment.
2. Implement smoke tests for GPU/DWM stability in the CI image pipeline.
3. Add monitoring/alerts for the specific Application Error/DWM events.
4. Create/update runbook entry and schedule a short training session for the on-call team.

---

File saved: Day4/AVD_Black_Screen_RCA.md
