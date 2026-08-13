# Startup Performance: Ranked Likely Causes (Finance-Win11)

1) Cause: New startup script introduced by the security baseline
   - Why it fits the evidence: The performance drop begins exactly on 2026-08-04 after the baseline was deployed (2026-08-04 02:00) and only affects the Finance-Win11 group; the unaffected IT-Win11 group had no config change and remained stable. The startup median jumped from ~17.5s to ~41.3s the same day, implicating added startup work.
   - Fastest check: On one affected device, inspect and temporarily disable the new startup script (or run it manually) and reboot to measure whether median startup time returns to baseline.

2) Cause: Additional Defender scan policy triggering full/boot-time scans
   - Why it fits the evidence: The baseline added Defender policies; a scheduled or on-start scan would run at boot and match the sudden, sustained increase in startup time seen only in the targeted group and immediately after deployment.
   - Fastest check: On an affected device, pause or temporarily disable Defender real-time/scan scheduling and reboot (or check Windows Security/Antivirus event logs) to see if startup time drops back toward pre-change values.

3) Cause: New security baseline applied extra compliance logging or Group Policy processing delaying user desktop availability
   - Why it fits the evidence: The change note mentions compliance logging; heavy logging, additional GP processing or network calls during boot can add ~20–30s and would not appear in the untouched comparison group.
   - Fastest check: Run `gpresult /h` and review startup log entries or collect a boot-activity trace (Event Viewer—Applications and Services Logs/Microsoft/Windows/GroupPolicy or boot-performance diagnostics) on an affected device and compare to an IT-Win11 sample.

Saved: Day7/startup_performance_analysis.md
