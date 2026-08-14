Control: Pilot / Canary Ring (2–3 device pilot before broad rollout)
Date: 2026-08-14

What it is (one-line): Install and validate every new desktop application on 2–3 pilot machines from the target floor, run a scripted permission and performance audit, and pre-stage an uninstall action before wider rollout.

Exactly what it would have caught here
- Post-install destructive scripts: a real install on pilot machines would reveal any script that removes desktop shortcuts or edits user profile paths by showing file-system changes and matching timestamps.
- Heavy indexing or CPU/disk spikes: live performance sampling on pilots (before and after install) would show a sudden increase in processor or disk activity caused by installers or indexers that correlates with slow logins.
- Permission or connector overshare: a controlled assistant/search test and ACL audit on pilots would surface whether the package or connector exposes documents beyond intended users.
- Profile or roaming failures: pilot logins would expose profile-mount or roaming-profile errors immediately (Event log IDs and mount failures).
- Rollback readiness: exercising uninstall on pilots proves the uninstall path works and is ready to apply to the full ring if needed.

Minimal policy to implement
1) Pilot rule: require a 2–3 device pilot from the target group before any deployment to the remaining machines.
2) Pilot validation: run scripted checks on pilots — file-system diffs, short performance sampling, ACL checks, and a controlled search/assistant query — and require security sign-off.
3) Pre-stage rollback: create and test an uninstall action for the pilot group so rollback can be applied immediately.

Owner & enforcement: Desktop Applications team runs the pilot process; Security signs off on pilot results before broader assignment.
