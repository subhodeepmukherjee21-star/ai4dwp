Subject: Escalation — Account lockout for user jsmith (DESKTOP-FB001) — 2026-08-12

To: sec-ops@finbridge.local; helpdesk@finbridge.local
CC: Team-Lead, IT-Manager

Priority: High — User locked out, requires confirmation of root cause and any automated credential sources.

Summary
- On 2026-08-12 between 08:02 and 08:23, user `jsmith` experienced an account lockout originating from `DESKTOP-FB001`. The account was unlocked by `FINBRIDGE\\helpdesk-admin` at 08:22 and the user successfully logged on at 08:23.

Key events (from workstation/event logs)
- 08:02:14 — 4625: Failed interactive logon (Unknown username or bad password) from DESKTOP-FB001.
- 08:04:22 — 4625: Second failed interactive logon from DESKTOP-FB001.
- 08:06:01 — 4740: Account locked out; caller: DESKTOP-FB001.
- 08:07:45 — 4625: Unlock attempt rejected (Account locked out) — logon type 7.
- 08:22:10 — 4722: Account enabled/unlocked by FINBRIDGE\\helpdesk-admin.
- 08:23:44 — 4624: Successful interactive logon by jsmith.

Attachments / files (in repository)
- RCA with 5 Whys: [Day3/Lockout_RCA_jsmith.md](Day3/Lockout_RCA_jsmith.md)
- Raw event snippets (please request if you need full logs). Recommended: collect full DC security logs for 24 hours around incident.

Requested actions for Sec-Ops / Helpdesk
1. Collect and attach: full security event logs from domain controllers that processed authentication for `jsmith` (24-hour window). Include events: 4625, 4740, 4722, 4723, 4724, 4624.
2. Confirm account lockout policy for the OU: threshold, lockout duration, and reset counter window (Group Policy `Account Lockout Policy`).
3. Inspect `DESKTOP-FB001` for saved credentials / services using `jsmith` credentials (Credential Manager, scheduled tasks, mapped drives, service accounts). Provide findings.
4. Check for recent password-change events for `jsmith` (4723/4724) to rule out password desync.
5. If an automated source (service/task) is found, update credentials or convert the process to a managed service account and rotate credentials.

Suggested immediate mitigations
- If multiple users report similar behavior from the same image, consider temporarily exempting helpdesk unlocks until a root cause is found and apply targeted communications to users who recently changed passwords.

Point of contact
- Incident owner: [Your Name], DWP analyst — reply to this thread or call x1234 for urgent follow-up.

Notes
- The preliminary RCA indicates manual incorrect password entry or cached/old credentials on `DESKTOP-FB001` as the most likely cause; see attached RCA for full reasoning.
- Please confirm when logs are collected and if you require me to run a log-collection script on `DESKTOP-FB001` and the relevant DC(s).

Prepared: DWP analyst
Timestamp: 2026-08-12
