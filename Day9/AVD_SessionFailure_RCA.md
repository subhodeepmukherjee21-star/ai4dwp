# AVD / VDI Session Launch Failure — Root Cause Analysis

Executive summary
- Impact: 22 of 30 users could not launch sessions from FinBridge-VDI-Pool-02 due to the majority of pool machines being unregistered.
- Root cause (final): Delivery Controller dc-vdi-02's Citrix Broker Service was stopped following a Windows Update that required a reboot; the host was not rebooted, blocking machine registration and causing broker timeouts.

Supporting evidence & timeline
- 23:40 (previous day): Citrix Broker Service on dc-vdi-02 last known running.
- 00:15 (same day): Windows Update installed on dc-vdi-02; system marked reboot required (host not rebooted).
- 06:15–06:16: Sample Pool-02 VMs (VDI-P02-014, VDI-P02-017) attempted registration and reported: "Unable to contact Delivery Controller" — dc-vdi-02.finbridge.local:80 connection refused.
- 08:58:03–08:58:34: Session broker logs show timeout waiting for machine registration response (30000ms) and Session launch FAILED: error 1030 'No machines available in the desktop group'.
- Machine catalog: Pool-02 had 25 provisioned — Registered: 3; Unregistered: 22; Pool-01 (served by dc-vdi-01) remained healthy (Registered: 19 of 20).

Top 3 likely causes (ranked)
1) Delivery Controller dc-vdi-02 Broker Service stopped / controller offline (most likely)
  - Why it fits: Service is reported STOPPED; unregistered VMs show connection refused to dc-vdi-02:80; pending reboot after Windows Update aligns with service outage timing.
  - Fastest check: Verify service state and pending reboot on dc-vdi-02 (Services.msc / sc query) and test TCP connect to dc-vdi-02:80 from a sample host.
  - Remediation: Start Broker Service; if it fails or dependencies require a reboot, reboot dc-vdi-02; validate service starts and remains running.

2) Network or firewall blocking to dc-vdi-02 (less likely given service stopped evidence)
  - Why it fits: "connection refused" can indicate port blocked or service not listening; environment changes to firewall rules could cause similar symptoms across many hosts.
  - Fastest check: From an unregistered VM or management host run `Test-NetConnection -ComputerName dc-vdi-02 -Port 80` or `tcping` to confirm whether connection is blocked/filtered/refused.
  - Remediation: Open required ports (HTTP/ICA Broker endpoints) in host firewall / perimeter firewalls / NSGs; restart or reload firewall policies; verify connectivity.

3) Citrix Broker Service crashed or disabled due to update or corrupted service (alternate of #1)
  - Why it fits: service stopped could be caused by a crash on startup or the service set to Manual/Disabled after update.
  - Fastest check: Inspect Event Viewer Application/System logs on dc-vdi-02 for Citrix or service crash entries; check service startup type.
  - Remediation: Set service to Automatic, start the service, investigate attached update KBs, and if necessary roll back problematic update.

Chosen hypothesis (final): dc-vdi-02 Broker Service stopped after Windows Update and host requires reboot; unregistered machines could not reach controller and failed registration, causing broker timeouts and session launch failures.

Exact remediation steps (ordered)
1. Notify stakeholders and schedule immediate short maintenance window (explain user impact).
2. On dc-vdi-02, confirm Windows Update pending reboot and service state:
   - `sc query "Citrix Broker Service"` or check Services.msc
   - Check Windows Update history and `C:/Windows/WinSxS/RebootPending` or registry pending file indicators
3. Attempt to start the Citrix Broker Service:
   - `net start "Citrix Broker Service"` (or `Start-Service -Name "Citrix Broker Service"` in PowerShell)
   - If the service starts and stays running, go to step 6.
4. If the service cannot be started or fails shortly after starting, perform a controlled reboot of dc-vdi-02 to complete Windows Update install:
   - `shutdown /r /t 120 /c "Reboot to complete Windows Update and restore Citrix Broker Service"`
5. After reboot, verify the Broker Service is RUNNING and set to Automatic:
   - `sc query "Citrix Broker Service"` and `Get-Service -Name "Citrix Broker Service" | Select-Object StartType, Status`
6. From a sample Pool-02 VM (or via management plane), test connectivity to dc-vdi-02:80 and confirm registration attempts succeed:
   - `Test-NetConnection -ComputerName dc-vdi-02 -Port 80`
   - Re-run registration or restart VDA/agent on a sample session host: `Restart-Service Citrix*` or the VDA service for the product version in use.
7. Verify machine catalog registration counts recover: Registered should increase (target Registered >= Provisioned for healthy pool, or at least enough machines to serve users).
8. Validate session launches succeed for previously affected users and confirm broker logs show registration responses without timeout.

Verification checks post-remediation
- `sc query "Citrix Broker Service"` on dc-vdi-02 returns RUNNING.
- `Test-NetConnection -ComputerName dc-vdi-02 -Port 80` from sample session host returns TcpTestSucceeded : True.
- Machine catalog for Pool-02 shows Registered count restored (e.g., Registered: 25, Unregistered: 0) — or at minimum, Registered sufficiently high to serve users.
- Session broker logs no longer show "Timeout waiting for machine registration response" and user session launches succeed.

Preventive actions
- Ensure Windows Update and patching runbooks include immediate post-patch validation for Citrix services and automated reboots when required, or schedule updates outside business hours with automatic reboots as part of the deployment step.
- Configure monitoring/alerting on critical Citrix services (Courier/Broker) to alert when stopped and track pending reboot flags on controllers.
- Harden configuration to avoid single-controller impact: ensure multiple Delivery Controllers are load-balanced, and session host registration can failover to alternate controllers where supported.
- Document and automate a restore playbook to restart broker services and validate registrations quickly.

Appendix: Commands and checks
- Service check: `sc query "Citrix Broker Service"`
- Start service: `net start "Citrix Broker Service"` or `Start-Service -Name "Citrix Broker Service"`
- Connectivity test: `Test-NetConnection -ComputerName dc-vdi-02 -Port 80`
- Machine catalog status check: (use your Citrix management CLI/tool or existing monitoring)
