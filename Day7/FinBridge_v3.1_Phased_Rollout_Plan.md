1. RING STRUCTURE

Ring 1 (Pilot)
- Size & duration: 15 devices for 72 hours (3 days).
- Who: 10 IT-admin devices (diverse hardware + patch levels) + 5 volunteer finance users' devices (representative of finance apps).
- Purpose: packaging smoke test, detection rule validation, silent install behavior, basic functional checks and log collection.
- Intune assignment group type: Azure AD security group (device-based) named `FinBridge_v3.1_Pilot_Devices` with Required assignment.

Ring 2 (Early)
- Size & duration: 2,500 devices for 7 days.
- Who: Finance cohort (500 users) + 2,000 mixed early-adopter devices from operations and service desk teams across regions.
- Purpose: validate behaviour at scale, identify regional or configuration-specific issues, capture support load and telemetry.
- Intune assignment group type: Azure AD security group or dynamic device group named `FinBridge_v3.1_Early` with Required assignment (device scope).

Ring 3 (Broad / Production)
- Size & duration: Remaining devices (~7,485) for full rollout over remaining schedule (week 3); monitor 14 days after completion for latent issues.
- Who: All remaining Win11 devices in scope.
- Purpose: full production deployment.
- Intune assignment group type: Azure AD device group `FinBridge_v3.1_Production` with Required assignment.

Notes:
- Use device-based groups for Required assignments to control per-device enforcement and simplify rollbacks.
- For Available/Optional assignments (if used), use user groups for Company Portal visibility.

2. ADVANCE CRITERIA

Overview: Each ring will have specific, measurable pass/fail thresholds. All metrics must be observable from Intune reporting (App install status, per-device failure codes) plus service desk ticket counts and aggregated crash telemetry (AppInsights/other telemetry) where available.

From Ring 1 -> Ring 2
- Install success rate: >= 95% of targeted devices report "Installed" within 72 hours of deployment start.
- Error rate threshold: <= 5% of targeted devices report any non-successful return code (Intune reported Failure) within 72 hours.
- User-reported issues: <= 2 support tickets from Ring1 devices within 72 hours (absolute count), or <= 5% ticket rate of Ring1 users, whichever is lower.
- Monitoring period: 72 hours from first successful install in Ring1.
- Hold condition (pause rollout without rollback): If app crash telemetry shows >= 1% of installed Ring1 devices crashing at least once within a 24-hour window, pause progression for investigation (example: 2 devices of 15 crash repeatedly -> pause).

From Ring 2 -> Ring 3
- Install success rate: >= 98% of targeted devices report "Installed" within 7 days of deployment start for Ring2.
- Error rate threshold: <= 2% of targeted devices report Failure codes within 7 days.
- User-reported issues: <= 0.5% of Ring2 users open support tickets related to the app during the 7-day monitoring period.
- Monitoring period: 7 days from first successful install in Ring2.
- Hold condition: If any region or subgroup shows a localized install failure rate > 5% over a 24-hour window, isolate and pause expansion for that subgroup (do not block unaffected groups).

Additional evaluation notes:
- All percentages are calculated against the number of targeted devices for that ring (Intune targeted count).
- Monitoring sources: Endpoint Manager -> Apps -> Monitor -> Device install status, aggregated Intune Management Extension logs, App crash telemetry (if instrumented), and service desk ticketing system (tag tickets with deployment name).

3. ROLLBACK TRIGGERS

Trigger A — Install failure rate (automatic halt)
- Condition: Any ring reports >= 20% install failure rate over a rolling 24-hour window.
- Decision maker: Deployment Lead (Engineering) + Change Manager (Ops). If either reports severity=Critical, the rollback proceeds.
- Decision window: 4 hours from threshold detection to decide and start action.
- Intune action to execute rollback:
  1. In Endpoint Manager -> Apps -> All apps -> select `FinBridge Connect v3.1` -> Assignments: remove the "Required" assignment for the affected ring group(s).
  2. Add an "Uninstall" assignment for `FinBridge Connect v3.1` targeting the affected group(s) (Required uninstall).
  3. Add a "Required" assignment of `FinBridge Connect v3.0` to the same affected group(s).
  4. Notify stakeholders and monitor rollback progress via Device install status.

Trigger B — Application crash rate
- Condition: If crash telemetry reports >= 3% of installed devices crashing within any 24-hour window (or >=1% sustained over 72 hours), escalate to rollback consideration. Immediate rollback if >= 5% within 24 hours.
- Decision maker: Deployment Lead + Incident Manager.
- Decision window: 2 hours for immediate high thresholds (>=5%), 8 hours for moderate thresholds (3% over 24h).
- Intune action: same as Trigger A for affected groups.

Trigger C — Business-critical failure
- Condition: Any verified data corruption, financial transaction failure, or loss of service that impacts core Finance workflows (example: FinBridge failing to submit or reconcile transactions) reported by Finance and validated by tech triage.
- Action: Immediate rollback to v3.0 without waiting for percentages.
- Decision maker: Incident Manager + Head of IT + Finance stakeholder (delegated approver).
- Decision window: Immediate (within 1 hour) — execute Intune rollback actions from Trigger A and notify Finance.

Trigger D — 4GB RAM device failures (at-risk hardware group)
- Condition: Within the subset of devices identified as 4GB RAM (Azure AD group `FinBridge_4GB_Devices`), if failure rate >= 10% within a 48-hour window, isolate that subgroup from current rollout and pause further assignments to them.
- Decision maker: Deployment Lead + Hardware SME.
- Decision window: 2 hours to isolate and apply exclusion.
- Intune action:
  1. Edit `FinBridge_v3.1_*` assignment(s) to remove the `FinBridge_4GB_Devices` group from Required scope.
  2. Create an `FinBridge_v3.1_4GB_Quarantine` group and target that group with "Uninstall" for v3.1 and, if needed, a Required assignment back to v3.0.

Rollback communication & validation
- After initiating rollback actions, maintain a 24-hour status cadence: hourly for first 4 hours, then every 4 hours until rollback reaches >= 95% completion on affected devices.
- Validation: Confirm target devices report detection for v3.0 (registry Version = 3.0) and that v3.1 detection no longer matches.

4. FINANCE DEADLINE RESOLUTION

Option A — Compress Pilot (not recommended)
- Minimum safe pilot duration: 48 hours (reduced from 72) with increased monitoring.
- How it meets deadline: compress Ring1 to 48 hours, then promote to Ring2 and include Finance 500 in Ring2 so Finance receives v3.1 by end of week 1.
- Risk introduced: shorter observation window increases chance of missing race conditions, rare crashes, or slow-start failures; higher rollback risk in week1.
- Compensating control: require finance-targeted installs to be device-exempted for non-essential background tasks, add 24/7 on-call for first 72 hours post-install, and require realtime crash telemetry alarms to paging.

Option B — Create Ring 0 (recommended)
- Structure: Ring 0 = Finance priority group (500 users) with its own preconditions. This group is treated as a separate, high-priority ring deployed in parallel with Ring1 pilot.
- Ring 0 size & duration: 500 finance endpoints; monitor 72 hours after install start for Ring0 (same day-zero go/no-go checkpoints at +6h, +24h, +72h).
- Assignment: Azure AD user or device security group `FinBridge_v3.1_Finance` with Required assignment.
- Advance conditions (Ring0 specific):
  - Immediate smoke check: 95% of a 50-device finance sub-sample must be Installed and functionally verified within 24 hours.
  - Full Ring0: 95% Installed across all 500 within 72 hours, Failure rate <= 5%.
- Rollback plan for Ring0: same rollback triggers apply; Business-critical failures (e.g., finance transaction failures) cause immediate rollback for Ring0.
- Compensating controls: pre-deployment communication to Finance, dedicated support line for 72 hours, pre-authorised rollback window and scripts, and a small canary of 50 finance devices tested during IT pilot window.

Recommendation (ONE clear answer):
- Choose Option B — treat Finance as Ring 0 (priority ring deployed in parallel with the IT Pilot). Justification: it meets the business deadline while preserving the integrity of the pilot/testing process. Running a dedicated, instrumented Ring0 with strict short-window smoke checks, dedicated support, and a pre-authorised rollback plan minimizes risk to the broader fleet while delivering the Finance requirement by end of week 1.

Execution summary (actionable checklist)
1. Create Azure AD groups: `FinBridge_v3.1_Pilot_Devices`, `FinBridge_v3.1_Finance`, `FinBridge_v3.1_Early`, `FinBridge_v3.1_Production`, `FinBridge_4GB_Devices`, `FinBridge_v3.1_4GB_Quarantine`.
2. Assign `FinBridge Connect v3.1` Required to `FinBridge_v3.1_Pilot_Devices` (72h).
3. In parallel, assign `FinBridge Connect v3.1` Required to `FinBridge_v3.1_Finance` (Ring0) with the 50-device canary subset and 6/24/72h checkpoints.
4. Monitor Intune device install status and crash telemetry; apply advance criteria to promote rings.
5. If rollback triggers fire, follow the Intune action steps under Rollback Triggers to remove v3.1 and reapply v3.0.

Appendix: Intune rollback quick steps (admin playbook)
1. Endpoint Manager -> Apps -> All apps -> select `FinBridge Connect v3.1`.
2. Assignments -> Edit -> remove affected group(s) from Required.
3. Assignments -> Add group -> select affected group(s) -> Action: Uninstall -> Save.
4. Endpoint Manager -> Apps -> All apps -> select `FinBridge Connect v3.0` -> Assignments -> Add group(s) -> Action: Required -> Save.
5. Monitor Endpoint Manager -> Apps -> Monitor -> Device install status for both apps and confirm rollback progress.

Document created by: DWP deployment engineer
Date: 2026-08-13
