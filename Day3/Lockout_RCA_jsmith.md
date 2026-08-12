Lockout Incident RCA — user: jsmith
Date window: 08:02:14–08:23:44

Summary
- User `jsmith` experienced an account lockout starting at 08:06:01 and was re-enabled at 08:22:10 by `FINBRIDGE\\helpdesk-admin`. Successful interactive logon occurred at 08:23:44.

Event explanations
- Event 4625 (Audit Failure): Failed logon attempt. The record includes the account name tried, failure reason, source machine, and the logon type. Logon type 2 indicates an interactive (local console) logon. "Unknown username or bad password" means credentials supplied were rejected by the authentication subsystem.
- Event 4740 (Audit Failure): Account locked out. Records that the account was locked by the domain controller due to lockout policy triggered by repeated failed attempts. The source includes calling machine (DESKTOP-FB001).
- Event 4625 (Audit Failure) with Failure reason "Account locked out": A subsequent logon attempt, this time rejected because the account is in locked state. Logon type 7 indicates an Unlock attempt (workstation unlock).
- Event 4722 (Audit Success): Account enabled. Indicates the account was unlocked/re-enabled by an administrator (`FINBRIDGE\\helpdesk-admin`).
- Event 4624 (Audit Success): Successful logon. Logon type 2 indicates an interactive console logon completed successfully for `jsmith`.

Reconstructed sequence (plain English)
1. 08:02:14 — `jsmith` attempted to log on interactively at the local machine `DESKTOP-FB001` but supplied invalid credentials (4625: "Unknown username or bad password").
2. 08:04:22 — A second interactive failed logon for `jsmith` on the same machine (4625).
3. 08:06:01 — The account `jsmith` reached the lockout threshold and AD recorded an account lockout event (4740). The lock was attributed to attempts originating from `DESKTOP-FB001`.
4. 08:07:45 — An unlock attempt occurred (logon type 7) but was rejected because the account was locked (4625: "Account locked out").
5. 08:22:10 — A helpdesk administrator (`FINBRIDGE\\helpdesk-admin`) re-enabled the account (4722).
6. 08:23:44 — `jsmith` successfully logged on interactively at `DESKTOP-FB001` (4624).

Most likely cause and evidence
- Most likely cause: `jsmith` entered an incorrect password multiple times at the local console of `DESKTOP-FB001`, triggering the domain account lockout policy. Evidence:
  - Two explicit 4625 failures with "Unknown username or bad password" from `DESKTOP-FB001` at 08:02:14 and 08:04:22.
  - Account lockout recorded at 08:06:01 (4740) specifying `DESKTOP-FB001` as the caller.
  - A later 4625 showing "Account locked out" for an Unlock attempt (logon type 7), consistent with a locked account state.
  - Admin unlocked the account (4722) then the user successfully logged on (4624).
- Uncertainties to verify (do not assume):
  - Exact account lockout threshold and window configured in AD (could be 2, 3, or more attempts). Verify via Group Policy: `Computer Configuration\\Windows Settings\\Security Settings\\Account Policies\\Account Lockout Policy`.
  - Whether there was a prior password change or cached/credentialed service using old credentials — no password-change events (e.g., 4723/4724) are present in the supplied window; verify full AD logs if needed.

RCA — 5 Whys
Problem statement: User `jsmith` was locked out of their account on `DESKTOP-FB001` and required admin unlock.

Why 1: Why was `jsmith` locked out?
- Because multiple failed logon attempts occurred and triggered the domain lockout policy (Event 4740 at 08:06:01).

Why 2: Why did those failed logon attempts happen?
- Because authentication attempts from `DESKTOP-FB001` returned "Unknown username or bad password" (4625 at 08:02 and 08:04), indicating incorrect credentials were supplied.

Why 3: Why were incorrect credentials supplied from `DESKTOP-FB001`?
- Likely reasons: user typed the wrong password at the console, or an automated process/service on the workstation tried cached/old credentials. Evidence points to interactive attempts (logon type 2), which supports manual typing, but unlock attempt (logon type 7) also shows later user activity.

Why 4: Why might the user type the wrong password or a process use old credentials?
- Possible causes: user recently changed their password elsewhere and tried the old one at this workstation; user confusion/mistyping; or credential manager or a scheduled task/service retained old password.

Why 5: Why would credentials still be old/cached or user type old password?
- Because password sync or user communication may be lacking, and local cached credential stores (Credential Manager, saved RDP credentials, mapped drives) may not have been updated. Also could be the user was unaware their password had changed.

Root cause (most plausible): Manual incorrect password entry at the console (or a workstation process presenting outdated credentials) caused multiple failed attempts, triggering Active Directory account lockout policy. The events' logon type values and the caller machine recorded in the lockout event point to `DESKTOP-FB001` as the origin.

Remediation and recommended actions
1. Immediate
- Confirm the user can log in now (evidence: 4624 at 08:23:44). If not, reset/unlock account and require user to authenticate.
- Ask the user whether they recently changed their password or used another device to change it.

2. Investigative
- Check domain Account Lockout Policy to confirm threshold and reset time: Group Policy path `Account Lockout Policy`.
- Search for additional authentication failures from `DESKTOP-FB001` or other hosts for `jsmith` within a broader time range to find patterns (e.g., scheduled tasks, services, mapped drives, mobile device ActiveSync).
- Look for password change events (4723/4724/ or analogous) for `jsmith` around the incident window.
- Inspect `DESKTOP-FB001` for saved credentials (Credential Manager), scheduled tasks, services, or mapped network drives using the user's credentials.

3. Preventive
- If user reports they changed password and didn't update local saved credentials, educate on updating saved credentials and consider resetting/storing credentials via centralized credential management.
- If automated source identified (service/task), update stored credentials or change service account to a managed service account.
- Consider reviewing account lockout thresholds to ensure they balance security and usability; avoid too-low thresholds that lead to frequent helpdesk unlocks.

Next steps / evidence to collect for escalation
- Full security event logs from domain controller(s) that processed authentication for `jsmith` during a 24-hour window around the incident. Look for 4625, 4740, 4722, 4723, 4724 and 4624 events and their Source Network Address/ Caller Computer fields.
- Output of `net user jsmith /domain` and Group Policy for the OU to confirm lockout policy settings.
- Confirmation from `jsmith` about password changes or use of multiple devices.
- Inventory of saved credentials on `DESKTOP-FB001` (Credential Manager screenshots or output) and any scheduled tasks/services using user credentials.

Document storage
- File saved to: [Day3/Lockout_RCA_jsmith.md](Day3/Lockout_RCA_jsmith.md)

If you want I can:
- (A) generate a log collection script (PowerShell) to gather relevant events from domain controllers and the workstation, or
- (B) prepare exact commands to query AD for account lockout policy and recent password-change events, or
- (C) open a draft email/incident report for escalation including attached logs.

Prepared by: DWP analyst
Timestamp: 2026-08-12
