Title: AVD Black Screen / DWM Crashes — POOL-FIN-01 (SHFIN-01-A)
Version: 1.0
Date: 07/08/2026
Author: SubhodeepMukherjee
Reviewed: Self
Status: Draft
Change: Initial version from RCA

# Runbook: AVD Black Screen / DWM Crashes — POOL-FIN-01 (SHFIN-01-A)

Purpose: Step-by-step actions to mitigate and remediate DWM crashes caused by a faulty Intel GPU driver (igdumd64.dll v31.0.101.4146).

**Preconditions**
- Access: Domain account with permissions to modify Group Policy and local administrator on the target session host(s). (FLAG: elevated permissions required)
- Tools: `RDP` client, `PowerShell` (Admin), `pnputil.exe`, `Get-WmiObject` / `Get-PnpDevice` available, `gpupdate.exe`, Event Viewer or `Get-WinEvent`.
- Files: Validated good driver INF placed at `C:\Drivers\Intel\good-driver.inf` (or an accessible network share path). Ensure this file is the tested, approved driver package.
- Communication: Incident channel / ticket number and a test user account for verification credentials.
- Target: Confirm the affected host name(s) (example: `SHFIN-01-A`) and host pool (`POOL-FIN-01`).
- Backup: Ensure you can copy files to `C:\Temp\AVD_Runbook_Backup\` on the target host (you will store the original INF there). (FLAG: elevated permissions required)

**Procedure**
Note: Execute these steps on one host at a time. Each step is a single, concrete action.

1. In the Azure Portal navigate to: `Azure Virtual Desktop` → `Host pools` → select `POOL-FIN-01` → `Session hosts` tab → select `SHFIN-01-A` → click `...` → choose `Drain` (Stop allocating new sessions).  
Expected result: The `Status` for `SHFIN-01-A` shows `Draining` or `Unavailable` within 30 seconds.

2. Start an elevated RDP session: run `mstsc /v:SHFIN-01-A` and sign in with a local Administrator account.  (FLAG: elevated permissions required)  
Expected result: Administrator desktop is available on `SHFIN-01-A`.

3. Create a local backup folder: run in elevated PowerShell: `New-Item -Path C:\Temp\AVD_Runbook_Backup -ItemType Directory -Force`.  
Expected result: `C:\Temp\AVD_Runbook_Backup` exists (`Test-Path` returns True).

4. Export Application Error 1000 events referencing `dwm.exe` or `igdumd64.dll` for the last 60 minutes: run the following elevated PowerShell on the host and save to CSV:
```
$start=(Get-Date).AddMinutes(-60)
$end=Get-Date
Get-WinEvent -FilterHashtable @{LogName='Application';Id=1000;StartTime=$start;EndTime=$end} |
	Where-Object { $_.Message -match 'dwm\.exe|igdumd64\.dll' } |
	Select TimeCreated,ProviderName,Id,Message |
	Export-Csv C:\Temp\AVD_Runbook_Backup\dwm_evidence.csv -NoTypeInformation
```
Expected result: File `C:\Temp\AVD_Runbook_Backup\dwm_evidence.csv` is created and readable. Success check: `(Import-Csv C:\Temp\AVD_Runbook_Backup\dwm_evidence.csv).Count -ge 0`.

5. Capture installed Intel driver records to CSV (elevated PowerShell):
```
Get-WmiObject Win32_PnPSignedDriver | Where-Object {$_.DeviceName -like '*Intel*'} |
	Select DeviceName,DriverVersion,InfName,Manufacturer |
	Export-Csv C:\Temp\AVD_Runbook_Backup\intel_driver_info.csv -NoTypeInformation
```
Expected result: `intel_driver_info.csv` contains at least one Intel driver row; note the `InfName` value (e.g. `oem12.inf`).

6. Inspect `intel_driver_info.csv` and confirm a row shows `DriverVersion` = `31.0.101.4146`.  
Expected result: If present, continue. If not present, stop and escalate to on-call senior engineer.

7. Back up the INF referenced in step 5 (replace `<InfName>` with the value from the CSV):
```
Copy-Item -Path "C:\Windows\INF\<InfName>" -Destination C:\Temp\AVD_Runbook_Backup\ -Force
```
Expected result: `C:\Temp\AVD_Runbook_Backup\<InfName>` exists (`Test-Path` returns True).

8. Disable hardware graphics for RDS sessions via Group Policy: on a domain controller open `Group Policy Management` → find the GPO for session hosts → Computer Configuration → Administrative Templates → Windows Components → Remote Desktop Services → Remote Desktop Session Host → Remote Session Environment → set `Use the hardware default graphics adapter for all Remote Desktop Services sessions` = `Disabled`.  (FLAG: elevated permissions required)  
Expected result: GPO change is saved; record GPO name and version in the incident ticket.

9. Force policy refresh on the host: run `gpupdate /force` in elevated Command Prompt on `SHFIN-01-A`.  
Expected result: `gpupdate` completes and reports success lines for both User and Computer policy.

10. Reboot the host to apply policy and to clear any running DWM state: run `Restart-Computer -Force`.  (FLAG: elevated permissions required)  
Expected result: Host reboots and accepts RDP connections; confirm by reconnecting with `mstsc /v:SHFIN-01-A`.

11. Enumerate driver packages and save the driver store list:
```
pnputil /enum-drivers > C:\Temp\AVD_Runbook_Backup\drivers_list.txt
```
Expected result: `drivers_list.txt` contains entries; find the `Published Name` that matches the `InfName` from step 5 (e.g. `oem12.inf`).

12. Remove the faulty driver package (replace `oemXX.inf` with the INF identified):
```
pnputil /delete-driver oemXX.inf /uninstall /force
```
Expected result: `pnputil` prints `Driver package deleted successfully`. Verify removal by running `pnputil /enum-drivers | findstr /i "oemXX.inf"` which should return no matches.

13. Install the validated driver from the approved location:
```
pnputil /add-driver C:\Drivers\Intel\good-driver.inf /install
```
Expected result: `pnputil` reports `Driver package added` and `Driver package installed successfully` for the Intel device.

14. Reboot the host to complete driver installation: `Restart-Computer -Force`.  
Expected result: Host reboots and RDP connection is successful.

15. Export Application Error 1000 events for the 30-minute post-remediation window and inspect count:
```
$start=(Get-Date).AddMinutes(-30)
$end=Get-Date
Get-WinEvent -FilterHashtable @{LogName='Application';Id=1000;StartTime=$start;EndTime=$end} |
	Where-Object { $_.Message -match 'dwm\.exe|igdumd64\.dll' } |
	Select TimeCreated,ProviderName,Id,Message |
	Export-Csv C:\Temp\AVD_Runbook_Backup\dwm_post_remediate.csv -NoTypeInformation

@(Import-Csv C:\Temp\AVD_Runbook_Backup\dwm_post_remediate.csv).Count
```
Expected result: The printed count is `0`. If greater than `0`, open `dwm_post_remediate.csv` and review timestamps; if errors are after remediation, proceed to rollback.

16. Confirm installed driver version is the validated one (run elevated):
```
Get-WmiObject Win32_PnPSignedDriver | Where-Object {$_.DeviceName -like '*Intel*'} | Select DeviceName,DriverVersion,InfName
```
Expected result: `DriverVersion` shows the validated good version (not `31.0.101.4146`).

17. Perform an interactive test using a test user: have the test user sign into `POOL-FIN-01` and connect to `SHFIN-01-A`. In their session open `File Explorer` and `Calculator`, then remain connected for 5 minutes.
Expected result: Session stays connected for 5 minutes, no black screen, and `C:\Temp\AVD_Runbook_Backup\dwm_post_remediate.csv` contains no new `igdumd64.dll` errors during that period.

18. Return the host to service in Azure Portal: `Azure Virtual Desktop` → `Host pools` → `POOL-FIN-01` → `Session hosts` → select `SHFIN-01-A` → `...` → `Make available` / `Enable`.
Expected result: `Status` shows `Available` and host accepts new sessions.

19. After 24 hours with no new `dwm.exe` Application Error 1000 events for this host, repeat the procedure on the next host in the cohort.

**Verification**
- Application Error events: run the post-remediation check and confirm zero matching entries:
```
@(Get-WinEvent -FilterHashtable @{LogName='Application';Id=1000;StartTime=(Get-Date).AddHours(-1);EndTime=(Get-Date)} |
	Where-Object { $_.Message -match 'igdumd64\.dll' }).Count
```
Expected result: returns `0`.

- Desktop Window Manager stability: confirm no DWM exit Event 9009 in the Application log for the last 60 minutes:
```
@(Get-WinEvent -FilterHashtable @{LogName='Application';Id=9009;StartTime=(Get-Date).AddMinutes(-60);EndTime=(Get-Date)}).Count
```
Expected result: returns `0`.

- Functional test: test user remains connected for 5 minutes while opening `File Explorer` and `Calculator`.
Expected result: No session disconnects or black-screen reported; if a disconnect occurs, check `C:\Temp\AVD_Runbook_Backup\dwm_post_remediate.csv` for errors during the test window.

- Driver verification: confirm installed driver is the approved version:
```
(Get-WmiObject Win32_PnPSignedDriver | Where-Object {$_.DeviceName -like '*Intel*'} | Select -ExpandProperty DriverVersion) -contains '<good-driver-version>'
```
Expected result: returns `True` (replace `<good-driver-version>` with the approved version string used by your team).

**Rollback (immediately actionable)**
If the host becomes worse after remediation, use this exact recovery path.

R1. Open an elevated PowerShell session on `SHFIN-01-A`.

R2. Force the host to boot into Safe Mode and restart immediately:
```
bcdedit /set {current} safeboot minimal
Restart-Computer -Force
```
Expected result: Host reboots into Safe Mode within 2 minutes.

R3. Log into Safe Mode as local Administrator.

R4. Restore the original driver from the saved INF file:
```
pnputil /add-driver C:\Temp\AVD_Runbook_Backup\<InfName> /install
```
Replace `<InfName>` with the exact file name from `C:\Temp\AVD_Runbook_Backup`.  
Expected result: `pnputil` returns `Driver package added` and `Driver package installed successfully`.

R5. Return the host to normal boot and restart:
```
bcdedit /deletevalue {current} safeboot
Restart-Computer -Force
```
Expected result: Host reboots normally and allows RDP login within 2 minutes.

R6. If the host remains unavailable, place it out of service in Azure Portal:
`Azure Virtual Desktop` → `Host pools` → `POOL-FIN-01` → `Session hosts` → select `SHFIN-01-A` → `...` → `Drain`.
Expected result: `Status` displays `Draining` or `Unavailable`.

R7. If you changed the GPO in Step 8, revert that single setting in Group Policy, then force a host update:
```
gpupdate /force
```
Expected result: `gpupdate` completes successfully.

**Notes / Edge cases / Warnings**
- Always run this runbook on a single host first; do not do a broad rollout.  
- Driver INF filename must be obtained from `intel_driver_info.csv` and `drivers_list.txt` before deletion; do not guess `oemXX.inf` names.  
- If the validated driver INF is not available locally, copy it to `C:\Drivers\Intel\good-driver.inf` before Step 14.  
- Removing a driver may cause devices to temporarily use Microsoft Basic Display Adapter — verify remote display is still usable before proceeding.  
- Changing domain Group Policy requires domain-level privileges; if you cannot change GPOs, apply the local policy on a single host only and escalate for fleet mitigation.  
- For hosts that fail to boot after driver changes, use cloud-hosted serial/console access or platform snapshot restore rather than repeatedly trying driver changes.

---

File created from RCA: Day4/AVD_Black_Screen_RCA.md
