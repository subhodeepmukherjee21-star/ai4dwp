Version: v1.0
Date: 07/08/2026
Status: Draft

# AVD Black Screen / DWM Crash Diagnosis and Fix

## Background
This incident affects Azure Virtual Desktop (AVD) session hosts in the `POOL-FIN-01` host pool. These hosts run remote Windows desktops for users. When a session host fails, users can lose desktop interaction and see a black screen or disconnection even though their data is still intact.

The system matters because AVD session hosts provide the interactive desktop layer for finance users. If a host becomes unstable, multiple users can be disrupted and productivity is blocked until the host is repaired or removed from service.

## Symptom
Engineer observes:
- In the host Application log, repeated Event ID `1000` from `Application Error` for `dwm.exe`.
- In the host Application log, Event ID `9009` from `Desktop Window Manager`: `The Desktop Window Manager has exited with code (0x40010004).`
- In the host System log, `Microsoft-Windows-TerminalServices-LocalSessionManager` Event ID `40`: session disconnected.
- Users report black screen, immediate disconnect, or inability to reconnect to the desktop.

User report example:
- "My AVD window went black and I was kicked out of the session."
- "I logged back in and then it happened again."

## Root cause
The failure is caused by a faulty Intel GPU driver package on `POOL-FIN-01` hosts.

Evidence:
- `Application` log Event ID `1000` shows `Faulting application: dwm.exe` and `Faulting module: igdumd64.dll` with `Exception code: 0xc0000005`.
- `Application` log Event ID `9009` confirms DWM exit.
- `System` log Event ID `40` confirms session disconnect following the crash.
- `System` log Event ID `21` confirms user logon before the crash.
- `System` log `Microsoft-Windows-Kernel-General` Event ID `1` confirms host boot after overnight update.

Specific technical cause:
- Intel driver `igdumd64.dll` version `31.0.101.4146` is installed on `SHFIN-01-A` and is crashing `dwm.exe` on AVD sessions.

Comparison check:
- Unaffected host `SHFIN-02-A` in `POOL-FIN-02` has Event ID `21` followed by Desktop Window Manager Event ID `9011` and no Application Error Event ID `1000` in the same time window.
- This confirms the issue is specific to the `POOL-FIN-01` image/driver set, not the platform as a whole.

## Detection
Confirm this issue before acting by checking exact logs and fields on the affected host.

1. Confirm the affected host in Azure Portal:
   - `Azure Virtual Desktop` → `Host pools` → `POOL-FIN-01` → `Session hosts`.

2. On `SHFIN-01-A`, open Event Viewer and go to `Windows Logs` → `Application`.

3. In the Application log, find Event ID `1000` from `Application Error`.
   - Field `Faulting application` = `dwm.exe`.
   - Field `Faulting module` = `igdumd64.dll`.
   - Field `Exception code` = `0xc0000005`.

4. In the Application log, find Event ID `9009` from `Desktop Window Manager`.
   - Message must contain `The Desktop Window Manager has exited with code (0x40010004).`

5. Quick PowerShell extraction on the host to confirm both events:
   ```powershell
   $start=(Get-Date).AddMinutes(-60)
   $end=Get-Date
   Get-WinEvent -FilterHashtable @{LogName='Application';Id=@(1000,9009);StartTime=$start;EndTime=$end} |
     Select TimeCreated,Id,ProviderName,Message
   ```
   - Confirm output includes Event ID `1000` for `igdumd64.dll` and Event ID `9009`.

6. Compare with a healthy control host in `POOL-FIN-02`:
   - On `SHFIN-02-A`, check `Windows Logs` → `Application` for Event ID `9011` from `Desktop Window Manager`.
   - Confirm `SHFIN-02-A` has no Application Event ID `1000` for `igdumd64.dll` in the same time window.

7. Optional confirmation in the System log:
   - In Event Viewer, open `Windows Logs` → `System` and confirm Event ID `40` from `Microsoft-Windows-TerminalServices-LocalSessionManager` after the `9009` event.

8. Quick driver version check with PowerShell:
   ```powershell
   Get-WmiObject Win32_PnPSignedDriver | Where-Object {$_.DeviceName -like '*Intel*'} |
     Select DeviceName,DriverVersion,InfName,Manufacturer
   ```
   - Confirm `DriverVersion` is `31.0.101.4146` on the affected host.

## Resolution
Perform this fix on one host at a time.

1. In Azure Portal navigate to:
   - `Azure Virtual Desktop` → `Host pools` → select `POOL-FIN-01` → `Session hosts`.
   - Select `SHFIN-01-A` → click `...` → `Drain`.
   Expected: `Status` changes to `Draining` or `Unavailable`.

   Azure CLI alternative:
   ```bash
   az desktopvirtualization session-host update \
     --resource-group <RG> \
     --host-pool-name POOL-FIN-01 \
     --name SHFIN-01-A \
     --status Draining
   ```

2. Connect by RDP with Administrator credentials to `SHFIN-01-A`.
   Expected: Elevated desktop access.

3. Create backup folder in elevated PowerShell:
   ```powershell
   New-Item -Path C:\Temp\AVD_Runbook_Backup -ItemType Directory -Force
   ```
   Expected: `C:\Temp\AVD_Runbook_Backup` exists.

4. Export current Application Error evidence:
   ```powershell
   $start=(Get-Date).AddMinutes(-60)
   $end=Get-Date
   Get-WinEvent -FilterHashtable @{LogName='Application';Id=1000;StartTime=$start;EndTime=$end} |
     Where-Object { $_.Message -match 'dwm\.exe|igdumd64\.dll' } |
     Select TimeCreated,ProviderName,Id,Message |
     Export-Csv C:\Temp\AVD_Runbook_Backup\dwm_evidence.csv -NoTypeInformation
   ```
   Expected: `dwm_evidence.csv` is created.

5. Record installed Intel driver info:
   ```powershell
   Get-WmiObject Win32_PnPSignedDriver | Where-Object {$_.DeviceName -like '*Intel*'} |
     Select DeviceName,DriverVersion,InfName,Manufacturer |
     Export-Csv C:\Temp\AVD_Runbook_Backup\intel_driver_info.csv -NoTypeInformation
   ```
   Expected: `intel_driver_info.csv` contains `InfName`, `DriverVersion`, and `DeviceName`.

6. Confirm the driver version is `31.0.101.4146` in the CSV.
   Expected: If present, proceed; if absent, escalate.

7. Back up the current INF file:
   ```powershell
   Copy-Item -Path "C:\Windows\INF\<InfName>" -Destination C:\Temp\AVD_Runbook_Backup\ -Force
   ```
   Expected: INF file is saved in the backup folder.

8. In Group Policy Management on a domain controller:
   - Open `Group Policy Management` → locate the GPO for AVD session hosts.
   - Navigate to `Computer Configuration` → `Administrative Templates` → `Windows Components` → `Remote Desktop Services` → `Remote Desktop Session Host` → `Remote Session Environment`.
   - Set `Use the hardware default graphics adapter for all Remote Desktop Services sessions` = `Disabled`.
   Expected: GPO setting saved.

9. Refresh policy on `SHFIN-01-A`:
   ```powershell
   gpupdate /force
   ```
   Expected: Policy update completes successfully.

10. Reboot the host:
    ```powershell
    Restart-Computer -Force
    ```
    Expected: Host reboots and accepts RDP.

11. Enumerate driver store packages:
    ```powershell
    pnputil /enum-drivers > C:\Temp\AVD_Runbook_Backup\drivers_list.txt
    ```
    Expected: `drivers_list.txt` contains the Intel `oemXX.inf` entry.

12. Remove the faulty driver package:
    ```powershell
    pnputil /delete-driver oemXX.inf /uninstall /force
    ```
    Expected: `Driver package deleted successfully` and `pnputil /enum-drivers | findstr /i "oemXX.inf"` returns no match.

13. Install the approved driver:
    ```powershell
    pnputil /add-driver C:\Drivers\Intel\good-driver.inf /install
    ```
    Expected: `Driver package added` and `Driver package installed successfully`.

14. Reboot the host after install:
    ```powershell
    Restart-Computer -Force
    ```
    Expected: Host reboots normally.

15. Re-check output events for 30 minutes after remediation:
    ```powershell
    $start=(Get-Date).AddMinutes(-30)
    $end=Get-Date
    Get-WinEvent -FilterHashtable @{LogName='Application';Id=1000;StartTime=$start;EndTime=$end} |
      Where-Object { $_.Message -match 'dwm\.exe|igdumd64\.dll' } |
      Select TimeCreated,ProviderName,Id,Message |
      Export-Csv C:\Temp\AVD_Runbook_Backup\dwm_post_remediate.csv -NoTypeInformation
    @(Import-Csv C:\Temp\AVD_Runbook_Backup\dwm_post_remediate.csv).Count
    ```
    Expected: printed count is `0`.

16. Confirm installed Intel driver version:
    ```powershell
    Get-WmiObject Win32_PnPSignedDriver | Where-Object {$_.DeviceName -like '*Intel*'} | Select DeviceName,DriverVersion,InfName
    ```
    Expected: DriverVersion is the approved version, not `31.0.101.4146`.

17. Perform a test user logon to `POOL-FIN-01` and validate a 5-minute connected session with `File Explorer` and `Calculator`.
    Expected: No black screen or disconnect during the test.

18. Put the host back into service in Azure Portal:
    - `Azure Virtual Desktop` → `Host pools` → `POOL-FIN-01` → `Session hosts` → select `SHFIN-01-A` → click `...` → `Make available` / `Enable`.
    Expected: `Status` shows `Available`.

    Azure CLI alternative:
    ```bash
    az desktopvirtualization session-host update \
      --resource-group <RG> \
      --host-pool-name POOL-FIN-01 \
      --name SHFIN-01-A \
      --status Available
    ```

## Verification
- In Azure Portal, open `Azure Virtual Desktop` → `Host pools` → `POOL-FIN-01` → `Session hosts` → select `SHFIN-01-A` → `Overview`.
  - Confirm `Status` is `Available`.
  - Confirm `Image` or session host details match the expected AVD configuration.
- Azure CLI check:
  ```bash
  az desktopvirtualization session-host show \
    --resource-group <RG> \
    --host-pool-name POOL-FIN-01 \
    --name SHFIN-01-A
  ```
  Confirm the returned `status` field is `Available`.
- Confirm `Application` log Event ID `1000` contains no entries for `igdumd64.dll` in the last 60 minutes.
- Confirm `Application` log Event ID `9009` is absent for the last 60 minutes.
- Confirm `System` log Event ID `40` is not repeated after remediation.
- Confirm `System` log Event ID `21` appears for successful test logon without a following Event ID `40` or Event ID `9009`.
- Confirm the test user session remains connected for 5 minutes.

## Rollback
If the host becomes worse after the fix:

1. Open elevated PowerShell on `SHFIN-01-A`.
2. Force Safe Mode boot:
   ```powershell
   bcdedit /set {current} safeboot minimal
   Restart-Computer -Force
   ```
   Expected: Host boots into Safe Mode.

3. Log in as local Administrator.
4. Restore the original driver INF from the backup:
   ```powershell
   pnputil /add-driver C:\Temp\AVD_Runbook_Backup\<InfName> /install
   ```
   Expected: `Driver package added` and `installed successfully`.

5. Return to normal boot:
   ```powershell
   bcdedit /deletevalue {current} safeboot
   Restart-Computer -Force
   ```
   Expected: Host reboots normally and accepts RDP.

6. If the host still fails, remove it from service in Azure Portal:
   - `Azure Virtual Desktop` → `Host pools` → `POOL-FIN-01` → `Session hosts` → select `SHFIN-01-A` → click `...` → `Drain`.
   Expected: `Status` displays `Draining`.

   Azure CLI alternative:
   ```bash
   az desktopvirtualization session-host update \
     --resource-group <RG> \
     --host-pool-name POOL-FIN-01 \
     --name SHFIN-01-A \
     --status Draining
   ```

7. If Group Policy was changed, revert the setting and run:
   ```powershell
   gpupdate /force
   ```
   Expected: Policy update completes successfully.

## Preventive
- Image smoke-test gate — Image owner (automated, pre-deployment): CI boots a candidate AVD VM, performs an interactive RDP login, and observes for 30 minutes. Pass: Application Event ID 1000 (Faulting module contains `igdumd64.dll`) count = 0 AND Application Event ID 9009 count = 0. Fail: CI marks build Failed, notify Release Engineer, block promotion. [REQUIRES: CI runner + test harness]

- Staged rollout gate — Release engineer (automated-assisted, during deployment): deploy new image to a 3-host cohort, monitor for 24 hours. Pass: each host reports Event ID 1000 (`igdumd64.dll`)=0 and Event ID 9009=0 for 24h. Fail: any host reports count >=1 → stop rollout, trigger rollback job and notify Change Manager. [REQUIRES: deployment automation]

- Real-time alerts — DWP engineer (automated, during+after deployment): Azure Monitor / SIEM rule that fires when Application Event ID 1000 with `Faulting module` contains `igdumd64.dll` OR Application Event ID 9009 occurs; threshold = 1 event within 5 minutes → page on-call. Pass: alerts trigger on matching events. Fail: no alert → service desk lead to escalate monitoring health. [REQUIRES: Azure Monitor / SIEM]

- Driver pin & manifest check — Image owner (automated, pre-deployment): build validates golden image references a pinned Intel driver version and checksum matches manifest. Pass: manifest match. Fail: block build and create ticket for Release Engineer.

- Approved driver repository — Image owner (automated, pre-deployment): image builds must install drivers only from the versioned driver repository. Pass: INF source = approved repo and checksum matches. Fail: block build and alert repo owner. [REQUIRES: artifact repository]

- Automated rollback trigger — DWP engineer (automated, during deployment): if any cohort host reports Event ID 1000 (`igdumd64.dll`) >=1 OR Event ID 9009 >=1 within 24h, run rollback job to redeploy previous image to the cohort and set affected hosts to Drain. Pass: rollback completes and event counts stop increasing. Fail: rollback fails → Change Manager opens incident. [REQUIRES: deployment automation]

- Post-deployment validation job — Release engineer (automated, after deployment): run a 60-minute validation job that confirms: Application Event ID 1000 (`igdumd64.dll`) = 0, Application Event ID 9009 = 0, and System Event ID 21 appears without a subsequent System Event ID 40. Pass: all checks OK → close change. Fail: trigger rollback and open incident.

- Monthly driver compliance audit — Release engineer (automated/manual, periodic): monthly report across all pools listing `DeviceName` + `DriverVersion` for Intel drivers. Pass: 100% hosts show approved versions. Fail: hosts with unapproved versions scheduled for remediation within SLA.

- Runbook & KB update control — DWP engineer (manual, after incident): within 24 hours of incident close, update the runbook and L2/L3 KB with event export snippets and CLI commands, then mark as peer-reviewed. Pass: updated docs committed and reviewed. Fail: escalate to service desk lead.

- Knowledge-to-change feedback — Change Manager (manual, before next image release): require sign-off checklist in the change record confirming smoke-test pass, monitoring rules present, and rollback automation tested. Pass: checklist completed → approve change. Fail: change not approved.

Gap coverage added:
- Pre-deployment test gate: implemented as "Image smoke-test gate" (pre-deployment).
- In-flight monitoring: implemented as "Real-time alerts" (during deployment).
- Post-deployment validation: implemented as "Post-deployment validation job" (after deployment).
- Rollback trigger: implemented as "Automated rollback trigger" (during deployment).
- Knowledge update: implemented as "Runbook & KB update control" (after incident).

[REQUIRES flags noted inline for controls that depend on CI, artifact repo, deployment automation, or monitoring stack.]

## Related
- Related incident: `AVD Black Screen / DWM Crashes — POOL-FIN-01`.
- Related KB: AVD session host driver rollback procedure.
- Related check: compare `POOL-FIN-01` host `SHFIN-01-A` against healthy `POOL-FIN-02` host `SHFIN-02-A` using Event IDs `21`, `9011`, and absence of `1000`.
