Symptom: Users on POOL-FIN-01 / SHFIN-01-A see a black screen during or after login and are disconnected from their session. The Desktop Window Manager crashes and the session display is interrupted.

Cause: The verified root cause was a faulty Intel graphics driver, igdumd64.dll v31.0.101.4146, included in the overnight image update on SHFIN-01-A. Application Error Event 1000 shows dwm.exe faulting due to an access violation in that driver.

Scope: The issue affected SHFIN-01-A in POOL-FIN-01 and was observed on users including FINBRIDGE\mlopez and FINBRIDGE\akapoor. POOL-FIN-02 / SHFIN-02-A was not updated and remained unaffected.

Workaround: Disable hardware graphics for RDS/AVD sessions via Group Policy, then replace or roll back the Intel GPU driver on the affected host and reboot it. This restored service and users were successfully logging in again by 10:00 AM.

Permanent fix: Update the golden image to include the validated Intel driver version or the vendor-provided fix and stage the rollout with monitoring before broader deployment. The image and driver version used on the unaffected host were the reference for remediation.

How to spot it: Look for Application Error Event 1000 where dwm.exe is the faulting application and igdumd64.dll is the faulting module, alongside Desktop Window Manager Event 9009 and Microsoft-Windows-TerminalServices-LocalSessionManager Event 40. The same pattern appeared in the 07:00–07:30 window on SHFIN-01-A and was not present on SHFIN-02-A.
