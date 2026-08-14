**Runbook | Version 1.0 | 2026-08-14 | Owner: [you]**
Title: Remove `DocMgr_v4.2` from Floor 6 (change assignment to Uninstall)
Prerequisites:
- Intune Service Administrator access to Microsoft Endpoint Manager admin center.
- Azure AD Group ID for Floor 6 (called `{floor6-group-id}`).
- Ability to run Graph API requests with `DeviceManagementApps.ReadWrite.All` (or use Endpoint admin GUI).
- Confirmed `mobileAppId` for `DocMgr_v4.2` (from Graph or MEM Apps list).
- Incident evidence preserved (logs, package, audit data) before changes.

Runbook steps (numbered)
1) Identify app and assignment
   - Action: In MEM admin center go to Apps → All apps → open `DocMgr_v4.2` → Assignments. Alternatively GET `/deviceAppManagement/mobileApps?$filter=displayName eq 'DocMgr_v4.2'` and GET `/mobileApps/{mobileAppId}/assignments` via Graph.
   - Expected result: You can see the assignment row targeting `{floor6-group-id}` and note its `{assignmentId}`.
   - Verification: Assignment entry shows Target group = Floor 6.
   - Rollback: None (identification only).

2) Change assignment intent to `uninstall` (GUI)
   - Action: Edit the Floor 6 assignment and set Assignment type / Install intent = Uninstall → Review + Save.
   - Expected result: MEM shows assignment intent = Uninstall for Floor 6.
   - Verification: App pane → Device install status shows uninstall intent and queued uninstall operations for devices in group.
   - Rollback: Re-edit assignment and set intent back to Required/Available.

3) Or change assignment intent via Graph (PATCH)
   - Action: PATCH `https://graph.microsoft.com/v1.0/deviceAppManagement/mobileApps/{mobileAppId}/assignments/{assignmentId}`
     Body: `{ "intent": "uninstall" }`
   - Expected result: 200 OK and JSON with updated `intent` = `uninstall`.
   - Verification: Re-GET assignments and confirm `intent` = `uninstall` for `{assignmentId}`.
   - Rollback: PATCH same endpoint with `{ "intent": "required" }` (or previous value).

4) Monitor device application state and device syncs
   - Action: In MEM app pane monitor **Device install status** and in Devices view check targeted Floor 6 machines for uninstall progress. Note: devices apply changes on next Intune sync/ESP cycle.
   - Expected result: Devices report uninstall success or show uninstall in progress.
   - Verification: Device install status rows change to UninstallSucceeded/UninstallFailed; sample devices no longer list `DocMgr_v4.2` in installed apps.
   - Rollback: If uninstall causes unexpected regression, reassign Required (step 2 rollback) and optionally create a new assignment with previous settings.

5) Validate impact and confirm recovery
   - Action: On 3 representative Floor 6 devices (previously symptomatic) run evidence script and performance checks (CPU/Disk, login tests) and confirm AAD sign-ins succeed.
   - Expected result: Reduced CPU/Disk load, successful interactive logins for previously blocked users, and no new Copilot access anomalies attributable to the app.
   - Verification: Compare pre-change evidence capture to post-change capture; confirm metrics improved and sign-in logs no longer show correlated failures.
   - Rollback: If no improvement, re-evaluate (restore assignment as in step 2 rollback) and escalate to troubleshooting (IR/Security if Copilot exposure persists).

Safety notes
- Preserve all logs and package copies before making changes.
- Changing assignment intent to Uninstall does not immediately remove the app; it is applied at device sync/ESP.

---

**L1 Self-Service Article | Version 1.0 | 2026-08-14 | Owner: [you]**
Title: If your PC on Floor 6 is affected by this morning's IT issue

We've paused a recent software rollout to Floor 6 and asked IT to remove the package from your PCs. (Maps to Runbook step 2)
We are preserving logs and working with Security and Data Protection. (Maps to Runbook prerequisites / Safety notes)
If you cannot sign in or your PC is unusually slow, contact IT Ops now for a temporary workstation or immediate help — do not try to reproduce the issue or open files you believe are exposed. (Maps to Runbook step 5 and Safety notes)
We will update you as soon as we have confirmed progress. (Maps to Runbook step 4)

---


**L2 Technical Article | Version 1.0 | 2026-08-14 | Owner: [you]**
Title: Technical run-through — remove `DocMgr_v4.2` from Floor 6 and validate recovery

Version header: v1.0 — follow Runbook steps exactly. (All actions below map to runbook steps 1–5.)

Prereqs: Intune Service Admin, `{floor6-group-id}`, `{mobileAppId}`, preserved evidence.

Exact actions (traceable to runbook steps):
- Step 1: Locate `DocMgr_v4.2` in MEM Apps → note assignment row for Floor 6 and `{assignmentId}` (Runbook step 1).
- Step 2 (GUI): Edit the Floor 6 assignment and change Install intent → **Uninstall**; Review+Save (Runbook step 2). Expected MEM shows `uninstall` intent.
- Step 3 (Graph): Alternatively PATCH `/deviceAppManagement/mobileApps/{mobileAppId}/assignments/{assignmentId}` with `{"intent":"uninstall"}`. Confirm with GET on assignments (Runbook step 3).
- Step 4: Monitor **Device install status** and device syncs — uninstall applies at next device sync/ESP cycle; track UninstallSucceeded/UninstallFailed (Runbook step 4).
- Step 5: Post-uninstall validation on 3 representative devices: run performance snapshot and AAD sign-in tests; verify reduced CPU/Disk and successful sign-ins; compare with pre-change captures (Runbook step 5).

Verification commands and observations (examples tied to steps):
- Re-GET assignments via Graph to confirm `intent` (step 3 verification).
- MEM app pane → Device install status shows uninstall progress and success (step 4 verification).
- On endpoint: confirm absence of `DocMgr_v4.2` in `Add/Remove Programs` or registry uninstall keys and run `Get-Floor6Evidence.ps1 -DryRun` for quick checks (step 5 verification).

Rollback
- If uninstall introduces regressions or no improvement, PATCH assignment back to `required` or re-create prior assignment (step 3 rollback) and escalate to deep troubleshooting (IR/Engineering).

Traceability
- Every L2 action maps to the numbered Runbook steps: identification (1), change intent (2/3), monitor (4), validate (5), rollback options noted under each step.
