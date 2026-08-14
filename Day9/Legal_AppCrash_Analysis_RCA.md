# Legal (Floor 6) — Analysis and Root Cause Analysis (RCA)

Incident summary
- Impact: Wave of application crashes across Legal-Win11 (45 devices) starting ~10:00; app crash rate rose from 0.2% to >6% and DEX Score fell from ~90 to mid-50s.
- Primary symptom: `DocManager.exe` accounted for 74% of crashes in the 10:00–11:00 window; Disk I/O measured High during the same interval.
- Triggering event: SCCM deployment of Document Manager v2.1 completed at 09:44 on all devices. Vendor notes show v2.1 introduces auto-save indexing and warns of issues on devices with <8GB RAM.

Top probable causes (ranked)
1) Resource exhaustion on low-RAM devices caused by Document Manager v2.1 initial indexing (Most likely)
  - Fits evidence: Crash spike timing follows deployment (~16 minute lag), Disk I/O high, crashes concentrated on `DocManager.exe`, vendor note explicitly calls out high Disk I/O and intermittent crashes on devices under 8GB RAM. 40% of fleet is 4GB.
  - Fastest check: Use Nexthink to compare crash rates for 4GB vs 8GB devices (10:00–11:00). Check sample 4GB device for `fmon`, event logs, and the app's indexer logs.
  - Remediation: Mitigate by disabling auto-indexing on 4GB devices, throttling the indexing process, or rolling back to v2.0 on vulnerable devices. Deploy vendor patch if available.

2) Defective v2.1 code path (bug) causing crashes independent of RAM but exposed during initial index (Possible)
  - Fits evidence: Crashes are concentrated in the newly-deployed binary; could be a regression causing unhandled exceptions in indexing logic across devices.
  - Fastest check: Collect application crash dumps (WinDbg or ProcDump) from affected hosts and inspect stack traces for common exception or module faults pointing to a code bug.
  - Remediation: If a coding defect is confirmed, revert to v2.0 or apply vendor hotfix; collect dumps and provide to vendor for patch.

3) Disk subsystem or driver issues exposed by heavy indexing (Less likely but possible)
  - Fits evidence: High Disk I/O observed; if disk driver or storage controller has problems, sustained I/O could trigger application failures.
  - Fastest check: On affected devices, inspect `diskperf`, SMART status, and system logs for disk errors; correlate if crashes occur on devices using a particular storage driver or model.
  - Remediation: Replace faulty drives, update storage drivers/firmware, or throttle indexing.

Chosen hypothesis (final): Document Manager v2.1's auto-save indexing triggered high Disk I/O and resource pressure on devices with 4GB RAM, causing `DocManager.exe` to crash during initial index builds. This is consistent with vendor-known limitation, timing, process identity of crashes, and fleet RAM distribution.

Exact remediation steps (ordered)
1. Immediate mitigation (fastest, low-risk): Create SCCM/Jamf policy to disable Document Manager auto-indexing/auto-save feature or set an index throttle on all 4GB devices. If application supports a config flag or registry key to disable indexing, push it.
2. If no config flag exists, roll back the application to v2.0 on 4GB devices via SCCM (create collection `Legal-4GB` and target rollback).
3. For the remaining devices (8GB), monitor telemetry for continued crashes; consider throttling indexing or scheduling initial index to off-hours.
4. Collect application crash dumps from multiple affected 4GB and 8GB devices and upload to vendor with evidence (stack traces, event logs, Nexthink samples) to request vendor patch.
5. After vendor patch or confirmed safe configuration, re-deploy v2.1 with staged rollout: pilot → 25% → 100%; monitor Nexthink DEX and crash rate closely after each stage.

Verification checks after remediation
- Nexthink: Crash rate for `DocManager.exe` returns to baseline (<0.5%) within 2 hours post-mitigation; DEX Score recovers toward pre-incident levels.
- SCCM/App logs: No new crash events for `DocManager.exe` in targeted devices; successful policy application recorded for disable/rollback.
- Sample device checks: Disk I/O returns to Normal; application launching and index operations proceed without crashes.

Preventive actions
- Add pre-deployment gating for packages with known resource-sensitive features: detect devices with <8GB RAM and exclude them from full rollout until validated.
- Enforce phased deployments by default (pilot → small cohort → larger waves) for all application updates with behavioral changes (indexing, background processing). Do not deploy to 100% in a single wave for apps with potential resource impact.
- Integrate vendor-known limitations into SCCM deployment criteria and packaging notes; include automated targeting rules to prevent deployment to under-specified hardware.
- Enhance monitoring: create Nexthink dashboards to correlate new deployments with spikes in app crashes and disk I/O to detect similar regressions within minutes.

5-Why analysis
1. Why did users experience crashes? — Because `DocManager.exe` crashed frequently during 10:00–11:00.
2. Why did `DocManager.exe` crash? — Because the process experienced resource pressure / exceptions while building the initial auto-save index (high Disk I/O and likely memory pressure).
3. Why did indexing cause resource pressure? — Because the new auto-save indexing is I/O and memory intensive and runs immediately after install by default.
4. Why did it run on all devices and cause failures on some? — SCCM deployment targeted all devices at once; 40% of devices have only 4GB RAM which the vendor notes as vulnerable.
5. Why was there no preventive control? — Deployment was full-fleet with no targeting rule or phased rollout for a change with known resource impact; vendor limitation not enforced in deployment gating.

Timeline (condensed evidence)
- 09:38 — SCCM deploy started (v2.1)
- 09:44 — SCCM deploy completed (45/45)
- 10:00 — Crash spike observed (DEX data) and Disk I/O high; DocManager.exe responsible for 74% of crashes
- 11:00 — Elevated crash rate continues; DEX still degraded

Appendix: Quick commands and queries
- Nexthink: query crash rate by hardware profile for Legal-Win11 between 10:00–11:00 (segment by RAM=4GB vs 8GB)
- SCCM: create collection `Legal-4GB` (query devices where RAM=4GB) and target rollback/mitigation policy
- Windows (sample device):
  - Check app crash events: `Get-EventLog -LogName Application -Source Application Error | where { $_.TimeGenerated -ge (Get-Date).AddHours(-2) -and $_.Message -like '*DocManager*' }`
  - Collect dump: use ProcDump to capture crash: `procdump -e -ma DocManager.exe C:\dumps\DocManager_$(hostname).dmp`

Conclusions
- Evidence strongly indicates the v2.1 auto-save indexing behavior caused resource pressure on 4GB devices, producing a wave of DocManager crashes. Immediate mitigation (disable indexing or rollback on low-RAM devices) plus vendor engagement and improved deployment gating will remediate and prevent recurrence.
