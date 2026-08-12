Engineer note:
Root cause: Win11 upgrade removed the legacy VPN client; Intune did not re-deploy the new client due to a detection-rule gap.
Action taken: Manually removed stale VPN registry entries under HKLM\SOFTWARE\<vendor>; force-triggered Intune sync; new client deployed; split-tunnel config applied.
Verification: Connectivity confirmed to all internal subnets.
Data impact: No data loss.
Preventive action: Correct the detection rule so post-upgrade Intune re-deployment of the new VPN client triggers reliably.
