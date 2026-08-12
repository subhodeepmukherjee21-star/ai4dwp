## Audience 1: Non-technical executive

Your access and data are safe. An overnight image update on one desktop pool introduced a faulty Intel graphics driver, causing black screens and disconnects for some users on that pool only. We disabled hardware graphics for remote sessions, rolled back the driver on affected hosts, and confirmed the fix by 10:00 AM with no further logins failing. No action is needed from you.

## Audience 2: Affected end-user team

An overnight update on one desktop pool caused a graphics driver problem, so some people saw a black screen and were disconnected for a short time. We fixed it by turning off hardware graphics for remote sessions, updating the affected hosts, and checking that users could log in normally by 10:00 AM. If you see the same issue, sign out and sign back in once; if it continues, contact the Service Desk and tell them the time and your desktop pool. Please contact the Service Desk for help.

## Audience 3: Engineer-to-engineer internal note

Subject: POOL-FIN-01 / SHFIN-01-A black screen / DWM crash — RCA and remediation

Summary:
On 2024-03-15, users on POOL-FIN-01 / SHFIN-01-A experienced black-screen symptoms and session disconnects beginning around 07:00 after the overnight image update at 02:00. POOL-FIN-02 / SHFIN-02-A was not updated and remained unaffected.

Root cause:
A faulty Intel graphics driver, igdumd64.dll v31.0.101.4146, included in the updated image caused dwm.exe to crash with an access violation. This resulted in Desktop Window Manager exit and session disconnects. Evidence includes Application Error Event 1000 faulting dwm.exe and igdumd64.dll, LocalSessionManager Event 40 disconnects, and Desktop Window Manager Event 9009 exit. The unaffected host SHFIN-02-A showed Desktop Window Manager started successfully and no matching Application Error events in the same window.

Exact action taken:
- Disabled hardware graphics for RDS/AVD sessions via Group Policy:
  - Computer Configuration > Administrative Templates > Windows Components > Remote Desktop Services > Remote Desktop Session Host > Remote Session Environment
  - “Use the hardware default graphics adapter for all Remote Desktop Services sessions” = Disabled
- Replaced or rolled back the Intel GPU driver on affected hosts to the known-good version used on SHFIN-02-A
- Rebooted the affected host and validated the service after remediation

Configuration detail:
- Impacted host: SHFIN-01-A in POOL-FIN-01
- Unaffected reference host: SHFIN-02-A in POOL-FIN-02
- Users affected in the incident window included FINBRIDGE\mlopez and FINBRIDGE\akapoor
- The host restarted after the overnight image update at 02:03:11 local time

Verification step:
At 10:00 AM on 2024-03-15, verification confirmed that users were successfully logging into POOL-FIN-01 with no further Application Error 1000 or DWM exit events. The issue was considered resolved at that time.

Preventive action needed:
- Update the golden image to include the validated Intel driver version or the vendor-provided fix
- Run staged rollout on a small cohort first and monitor for 24 hours before broad deployment
- Add GPU/DWM smoke tests to the image validation pipeline:
  - interactive RDP session
  - ensure dwm.exe is running
  - run a light UI/GPU rendering check
  - verify no Application Error events for dwm.exe and no DWM exit events during the observation window
- Add alerting for Application Error Event 1000 with faulting module igdumd64.dll or other ig* vendor drivers
- Add alerting for Desktop Window Manager Event 9009 and repeated DWM exit codes
- Pin or track GPU driver versions in the golden image and require explicit approval for driver bumps
- Maintain a regression-tested driver repository and require image builds to use approved driver sources
- Add a runbook entry for this failure class and train on-call responders on event checks and safe rollback steps
