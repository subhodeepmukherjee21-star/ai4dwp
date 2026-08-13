# Detailed RCA: Autopilot Enrolment Failure (0x80180014)

Prepared: 2026-08-13
Analyst: DWP analyst
Related analysis file: [Day6/Autopilot_Enrolment_Failure_Analysis.md](Day6/Autopilot_Enrolment_Failure_Analysis.md)

## Executive summary
The device failed Autopilot enrolment due to an existing legacy MDM enrolment. EnrollmentState reported `Failed` with `ErrorCode: 0x80180014` and `ErrorDescription: The device is already enrolled in MDM.` The device showed `MDMEnrolled: Yes (previous enrolment from 2023-11-04)`. Policy application did not succeed (`ProfilesApplied: 0 of 4`) and the last recorded policy error was `0x80070005 (Access denied)`. Network and licensing were verified as healthy.

Root cause: Stale legacy/manual MDM enrolment (record dated 2023-11-04) prevented Autopilot from creating a new, non-conflicting MDM enrolment.

## Supporting evidence (from diagnostic export)
- EnrollmentState : Failed
- ErrorCode       : 0x80180014
- ErrorDescription: The device is already enrolled in MDM.
- MDMEnrolled     : Yes (previous enrolment from 2023-11-04)
- EnrolmentSource : Legacy manual MDM enrolment
- ProfilesApplied : 0 of 4
- LastError       : 0x80070005 (Access denied)
- AzureADJoined   : Yes
- IntuneP1License : Yes
- AutopilotLicense: Yes
- Network         : All endpoints reachable, no proxy

Additional evidence to collect (recommended):
- Intune device record export (device ID, serial, hardware hash) and deletion audit logs.
- Azure AD device object details and audit trail for deletion/creation.
- Device event logs: DeviceManagement-Enterprise-Diagnostics-Provider Operational channel (timestamps for enrolment attempts and Access denied events).

## Timeline (known facts)
- 2023-11-04: Device has a recorded MDM enrolment (legacy/manual) per export.
- 2026-08-13: Diagnostic export observed indicating Autopilot enrolment failure with `0x80180014` and `ProfilesApplied: 0 of 4` (date of analysis).

Note: No other timestamps were present in the export. Collect Intune/AAD logs to get precise deletion/attempt timestamps.

## 5-Why analysis
1) Why did Autopilot enrolment fail? — Because Autopilot returned error 0x80180014 (`device already enrolled in MDM`).
2) Why was there an 'already enrolled' condition? — Because Intune/Azure AD had an existing enrollment record from a legacy/manual enrolment dated 2023-11-04.
3) Why did the legacy/manual enrollment block Autopilot? — Because MDM enrollment flows detect an existing MDM enrollment for the device identity (serial/hardware hash/AAD device), and Autopilot cannot create a new enrolment over a conflicting existing record.
4) Why was the legacy/manual enrollment still present at deployment time? — Because pre-deployment inventory or cleanup did not detect or remove stale legacy enrollments for this device.
5) Why was pre-deployment cleanup not performed? — Because the deployment process allowed devices with historical manual enrollments into the Autopilot pipeline without an automated preflight check or enforced wipe-and-clean steps.

Root cause statement: Lack of pre-enrolment cleanup and controls allowed devices with stale legacy MDM records to enter Autopilot deployment, causing enrollment conflict and failure.

## Exact remediation performed / recommended (concise)
(Full step-by-step remediation included in [Day6/Autopilot_Enrolment_Failure_Analysis.md](Day6/Autopilot_Enrolment_Failure_Analysis.md)). In summary:
- Admin: Remove stale device record from Endpoint Manager (`Devices > All devices > Delete`) and remove stale Azure AD device object if present.
- Admin: Clean up any duplicate Autopilot entries in `Windows enrollment > Devices`.
- Device: Perform factory reset to OOBE (preferred) or disconnect MDM/Azure AD (`Settings > Accounts > Access work or school` or `dsregcmd /leave`) and reboot.
- Allow Autopilot to re-run during OOBE; confirm successful enrollment and profile application.

Device access flags: Deletions and portal actions are admin-only; device reset/disconnect requires physical or remote device access.

## Verification checklist (post-remediation)
- Intune: New device appears with `MDM Enrolled`, `EnrollmentState: Enrolled`, `ErrorCode` cleared, `ProfilesApplied` shows >0.
- Autopilot: Device shows assigned Autopilot profile under Windows enrollment.
- Event logs: DeviceManagement-Enterprise-Diagnostics-Provider shows successful MDM registration and policy application events.
- No `0x80070005` entries present for profile application.

## Preventive actions (technical + process)
1. Automated preflight using Graph API (technical):
   - Run a preflight check for serial/hardware hash before enrolling a device via Autopilot. If any existing Intune/AAD record exists, flag for review or auto-delete after operator approval.
   - Provide sample Graph query: search `deviceManagement/managedDevices` by `serialNumber` or `hardwareIdentifier` (implementers: script this with admin credentials).

2. Enforce wipe-before-enroll policy (process + technical):
   - Require device factory reset (or corporate provisioning wipe) before shipping/adding to Autopilot. Document this in the deployment runbook.

3. Lock down manual enrolments (governance):
   - Restrict who can perform legacy/manual MDM enrollments; add conditional access or enrollment restrictions to reduce accidental manual enrolls.

4. Maintain pre-enrolment inventory and automated alerts (operational):
   - Record serial/hardware hash at procurement and block duplicates in Autopilot/Intune assignment.

5. Periodic cleanup automation (maintenance):
   - Scheduled script to list devices with stale enrolment status (no check-in > N days) and send alerts for manual review and cleanup.

## Risk and rollback considerations
- Deleting Azure AD device objects and Intune records will remove device history and may interrupt active users if misapplied. Always capture identifiers and screenshots before deletion and confirm the device is not in active use.
- If deletion causes unintended loss, re-enrolment requires device access to recreate object and re-run Autopilot.

## Appendices
A. Diagnostic export (verbatim):
```
EnrollmentState : Failed
ErrorCode       : 0x80180014
ErrorDescription: The device is already enrolled in MDM.
MDMEnrolled     : Yes (previous enrolment from 2023-11-04)
EnrolmentSource : Legacy manual MDM enrolment
ProfilesApplied : 0 of 4
LastError       : 0x80070005 (Access denied)
AzureADJoined   : Yes
IntuneP1License : Yes
AutopilotLicense: Yes
Network         : All endpoints reachable, no proxy
```

B. Suggested next actions for the operator
- Execute admin cleanup in Endpoint Manager and Azure AD per remediation steps.
- Coordinate with device owner/operator to schedule device reset or remote session.
- After remediation, run the Verification checklist and attach Intune device record screenshot and event log extracts to this RCA file.

---
End of document.
