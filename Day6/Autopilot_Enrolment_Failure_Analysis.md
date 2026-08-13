# Autopilot Enrolment Failure — Root Cause Analysis and Remediation

Summary
- Root cause: Existing legacy MDM enrolment (manual enrolment dated 2023-11-04) produced error 0x80180014 (device already enrolled), preventing Autopilot completion. Profiles failed to apply (0 of 4) with LastError 0x80070005 (Access denied).

**Scope facts used**
- Enrollment: Failed — Error 0x80180014
- Azure AD joined: Yes
- Existing MDM enrolment: Yes (2023-11-04, Legacy manual MDM enrolment)
- ProfilesApplied: 0 of 4; LastError: 0x80070005
- Licensing: Intune P1: Yes; Autopilot license: Yes
- Network: Healthy

**1) Exact remediation steps (Intune admin center + device-side)

Preliminary: Collect identifiers (Admin-only)
- In the Intune admin center (Microsoft Endpoint Manager): note device identifiers — Device name, Serial number, Hardware Hash (if present), Azure AD device object ID, and Intune Device ID.

Intune admin center steps (Admin-only)
1. Sign in to Microsoft Endpoint Manager admin center: https://endpoint.microsoft.com
2. Devices > All devices: search by serial number or device name. Open the device record.
3. Confirm: Enrollment type, last check-in, and MDM authority details. Capture screenshots for audit.
4. If present in Intune as an enrolled device: choose **Delete** (top command bar) to remove the MDM device record. (Do not use ‘Retire’ if the device is offline or you intend to remove the stale record permanently.)
   - Wait for deletion to complete (device record should disappear from the list).
5. Azure AD device cleanup: open Azure AD portal > Devices > search by device name or device ID. If an Azure AD device object exists for the stale enrolment and is not needed, **Delete** the device object.
6. Autopilot devices: Endpoint manager > Devices > Windows > Windows enrollment > Devices (Autopilot) — search for corresponding Autopilot record (by serial/hardware hash). If a stale Autopilot record exists that conflicts, remove it or correct assignment. If device should be a managed Autopilot device, ensure a single correct entry exists.

Device-side actions (Requires device access — physical or remote admin session)
A. Preferred (cleanest): Factory reset to OOBE (out-of-box experience) so Autopilot can re-run:
   - Windows Settings > Recovery > Reset this PC > Remove everything and reinstall Windows (or use provisioning team tool to trigger system reset). After reset, proceed through OOBE for Autopilot.
B. Alternative (if factory reset not possible): Remove the local MDM enrolment and Azure AD join manually:
   - Sign in as local admin or account with required permissions.
   - Settings > Accounts > Access work or school > select account > Disconnect. If option not available or blocked, run as admin: `dsregcmd /leave` then remove workplace account. Reboot.
   - Then confirm that the device no longer appears as MDM-enrolled in Settings > Accounts > Access work or school.

Re-enrolment
1. After admin-side deletions and device reset/disconnect, during OOBE the device should pick up Autopilot profile assigned to its hardware hash. Complete Autopilot flow and sign in with the assigned user.
2. Confirm device appears in Intune > Devices as a newly enrolled device and Autopilot profile assignment is visible.

**2) Correct order of operations (precise)**
1. Collect and record device identifiers (Admin-only).
2. In Endpoint Manager, remove the stale MDM device record (Delete) (Admin-only).
3. In Azure AD, remove duplicate/stale device objects if present (Admin-only).
4. In Windows Autopilot devices list, remove or correct any duplicate/stale Autopilot entries (Admin-only).
5. On the device (Requires device access): perform a factory reset to OOBE or disconnect MDM/Azure AD and then reboot.
6. During OOBE, allow Autopilot to run and complete enrolment.
7. Verify successful enrollment and profile application in Intune and device event logs.

Notes on ordering: admin deletions must be completed BEFORE or at the same time as device factory reset so the device can create a fresh, non-conflicting enrolment record when it contacts Intune during OOBE.

**3) Verification checks (post-remediation)
- In Intune admin center: Device appears in `Devices > All devices` with Enrollment status `MDM Enrolled` and no error codes. `ProfilesApplied` should be >0 (expected 4).
- Error fields: `EnrollmentState` should be `Enrolled` and `ErrorCode` cleared.
- Device details: Last check-in and policy status show success; no `0x80070005` LastError.
- Autopilot: Device shows as enrolled with intended Autopilot profile assigned under `Windows enrollment > Devices`.
- On-device verification (requires device access): Review Event Viewer -> Applications and Services Logs -> Microsoft -> Windows -> DeviceManagement-Enterprise-Diagnostics-Provider -> Operational for successful MDM registration and profile application entries.
- Final acceptance: Confirm user can sign-in and expected configuration/profiles (policies, certificates, apps) are present.

**4) Preventive action (stop recurrence for other devices)
- Preflight check during intake/shipping: maintain a pre-enrolment inventory. Before Autopilot deployment, query Intune/Graph by serial/hardware hash to ensure no existing MDM enrolment exists.
- Automate a preflight script (Graph API): given a list of serials/hashes, report any existing Intune device records and optionally auto-delete stale records after operator review.
- Update deployment runbook: require device factory reset (or full wipe) before shipping for Autopilot, and require admin to delete stale Intune/AAD records if found.
- Training & policy: disable legacy manual MDM enrolment where possible and restrict who can perform manual enrollments. Use Conditional Access / enrollment restrictions to force Autopilot-based provisioning routes.

**Audit trail & rollback**
- Keep screenshots and Intune/AAD deletion logs tied to the device identifiers. If deletion was incorrect, AAD device deletion can be reversed only by re-creating the device object (not trivial) — thus confirm before deleting.

**Device access flags**
- Admin-only steps (no device access required): All Intune/Azure AD/Autopilot portal actions (identify, Delete records, cleanup duplicates).
- Device-side actions (require device access): Factory reset/OOBE, Disconnect from access work or school, run `dsregcmd /leave`, and local checks of enrollment status and event logs.

---

Prepared by: DWP analyst
Source export used: EnrollmentState: Failed; ErrorCode: 0x80180014; MDMEnrolled: Yes (2023-11-04); EnrolmentSource: Legacy manual MDM enrolment; ProfilesApplied: 0 of 4; LastError: 0x80070005; AzureADJoined: Yes; Licenses: IntuneP1/Autopilot: Yes; Network: healthy.
