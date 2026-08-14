# Ranked Differential — Login & Performance (first 30 minutes)
Date: 2026-08-14

Context: `DocMgr_v4.2` Win32 app deployed to Floor 6 Friday PM; widespread slow logins and ~12 login failures reported Monday morning.

Important framing: deployment-linked causes are prioritized here, but correlation is not proof. Confirm or refute the deployment hypothesis by matching error timelines to the app-install timestamps and by verifying unaffected floors show no matching errors.

Ranked causes (fastest check, evidence that confirms deployment is root, evidence that rules it out)

1) Intune Win32 app / policy conflict (deployment-linked, high likelihood)
   - Fastest check: review Intune Win32 install logs and the device's Intune Management Extension logs (`C:\ProgramData\Microsoft\IntuneManagementExtension\Logs`) for Friday install timestamps and post-install actions.
   - Confirms deployment: matching install timestamps across affected devices, post-install script executed (e.g., indexing, permission changes, scheduled task creation), and correlation between install time and onset of high CPU/Disk IO; unaffected floors show no such install or impact.
   - Rules out: installer absent on affected devices, no post-install actions recorded, or identical errors appearing on unaffected floors without the install.

2) Post-install script / GPO or app removing shortcuts and modifying profile state (deployment-linked, moderate→high)
   - Fastest check: inspect the Win32 package contents for any post-install PowerShell or batch scripts and search them for `Remove-Item`, profile/desktop folder edits, ACL changes, or scheduled task creation.
   - Confirms deployment: script explicitly removes shortcuts or edits profile folders; file-system timestamps and Event logs match script execution timing on affected devices; unaffected floors show no such actions.
   - Rules out: installer script lacks such actions and no matching file-system or event changes at rollout time.

3) FSLogix / roaming profile corruption (possible secondary effect)
   - Fastest check: check Application/System Event logs for FSLogix/VHD mounting errors and verify presence/status of user profile VHD(x) files on an affected device.
   - Confirms deployment link: profile mount failures start after deployment timestamps or installer touched profile locations; affected users with roaming profiles fail while local-profile users do not.
   - Rules out: no FSLogix errors, VHD mounts succeed, and creating a local test profile produces the same slowness.

4) Conditional Access / token or device-compliance issues (could be triggered by deployment)
   - Fastest check: AAD sign-in logs for rejection reasons (e.g., "Device not compliant", Conditional Access policy applied) and run `dsregcmd /status` on a representative device.
   - Confirms deployment: devices marked non-compliant after receiving new Intune policy from the DocMgr rollout, or tokens failing immediately after installer actions that changed registry/agent state; unaffected floors not showing non-compliance.
   - Rules out: AAD logs show successful token issuance and no Conditional Access blocks for affected accounts.

5) Licensing/token service or transient network issues (lower likelihood)
   - Fastest check: check network health (latency, packet loss) from sample devices and Office/M365 licensing token retrieval errors in application logs.
   - Confirms deployment: network or token failures coincide with install activity (e.g., installer triggered mass reauth, causing throttling), or license errors begin only after deployment and only on deployed floor.
   - Rules out: network/latency normal and license service responding successfully for affected users, or identical network issues observed on unaffected floors.

Notes and triage implications
- Cluster: causes 1, 2, 3, and 4 are triaged together as deployment-linked possibilities; treat the deployment hypothesis as a testable theory rather than a confirmed root cause.
- Confirmation approach: (a) match install timestamps to error/ticket timestamps, (b) compare affected vs unaffected floors for presence/absence of the install and matching errors, (c) reproduce on a test device by installing the package in a controlled way if safe and authorized.
- Order of checks (first 10–20 minutes): Intune Win32 logs → package contents/post-install script → AAD sign-ins (`08:00–10:30`) → Intune Management Extension logs on a representative device → Event Viewer for FSLogix and installer timestamps → top-process CPU/Disk consumers.
- Preservation: capture installer package, post-install scripts, device logs, and all relevant timestamps before attempting rollback or uninstall.
