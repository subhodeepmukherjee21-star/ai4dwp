# 30-Minute Incident Triage — First 30 Minutes
Date: 2026-08-14

Purpose: Rapid, prioritized checks and immediate actions for Floor 6 (Legal).

Order of urgency (with severity) — for each: first thing to check and why

1) Copilot Unauthorized Exposure — Blocker
   - First check: Copilot/M365 audit logs for the exact Copilot query, CorrelationID, and the returned resource access events.
   - Why: Any confirmed data exposure has legal/regulatory impact and must be contained and preserved immediately; scope and remediation drive all downstream actions.

2) Authentication / Login Failures — Blocker
   - First check: AAD sign-in logs (08:00–10:00) and Intune device compliance status for reported users.
   - Why: Restoring user access is urgent to resume work, but authorization/data exposure may require legal/IR involvement first, so log-access containment comes first.

3) Endpoint / App Performance — Friction
   - First check: Top CPU/Disk/Network consumers on 3 representative endpoints and recent installer/indexer processes.
   - Why: High resource usage explains slow logins and app slowness; stopping the heavy process can immediately reduce impact and prevent further auth timeouts.

4) Deployment Side-Effects (DocMgr rollout) — Friction
   - First check: Intune Win32 install logs and the post-install script bundled with `DocMgr_v4.2`.
   - Why: A destructive or mis-scoped post-install action can explain shortcuts removal and permission changes; finding the script identifies a clear remediation/rollback path.

5) Missing Desktop Shortcuts — Minor
   - First check: Review the post-install script and user profile changes on a sample device to confirm the removal mechanism.
   - Why: Quick to fix and reduces support load; lower priority because it does not prevent work.


Why Copilot outranks Login failures despite fewer users affected
- Data-exposure incidents carry disproportionate risk: legal/regulatory obligations, client confidentiality breach, and mandatory notification requirements. Even if only one user observed unauthorized content, the potential scope (indexing/connector leak) and downstream obligations make containment and preservation higher priority than restoring individual logins.

Risk confirmation:
- Confirmed: Copilot/Azure data-exposure is the top immediate risk (#1) due to confidentiality/privilege impact and the time-sensitive nature of breach notifications.

Cluster note:
- Issues 1 (Login Failures), 3 (Endpoint/App Performance), 4 (Deployment Side-Effects), and 5 (Missing Shortcuts) are likely linked to the Friday `DocMgr_v4.2` deployment; triage these four as a cluster for root-cause (installer/post-install script, indexing, or permission changes).

Immediate short checklist (actions to start now):
- Export and preserve Copilot/M365 audit logs and correlation IDs.
- Pause the `DocMgr_v4.2` rollout in Intune.
- Pull AAD sign-in logs for affected users and force Intune sync on two representative devices.
- Snapshot top-process metrics on 3 endpoints and stop any active installer/indexer if safe.
