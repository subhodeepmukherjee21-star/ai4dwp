# Legal (Floor 6) — Correlation of Nexthink DEX and SCCM Deployment Data

Combined timeline (UTC assumed from logs)
- 09:38:20 — SCCM: Deployment started for Document Manager v2.1 to Legal-Win11 (45 devices)
- 09:44:07 — SCCM: Install completed on 45/45 devices (success)
- 10:00:00 — Nexthink: DEX Score drops from ~90 to 58; app crash rate jumps to 6.2%; Disk I/O reports High
- 11:00:00 — Nexthink: continued degraded DEX Score (55) and crash rate 6.8%; Disk I/O remains High

Timing correlation and latency
- Deployment completion (09:44) precedes the observed crash spike (10:00) by ~16 minutes. This gap is consistent with a post-install initialisation/indexing process kicking off after install or at first application run. Vendor notes indicate initial index build occurs in the hours after installation.

Content correlation (process and symptoms)
- Crash process: `DocManager.exe` accounts for 74% of crashes in the 10:00–11:00 window — directly implicates the newly deployed application as the crash source.
- Disk I/O: Normal before 10:00, High starting 10:00 — matches vendor note that indexing causes high Disk I/O on devices with <8GB RAM.
- Hardware risk vector: 40% of devices have 4GB RAM (below the vendor-identified 8GB threshold). These devices are at higher risk of performance problems and crashes during an index-heavy operation.

Why neither source alone was sufficient
- SCCM alone: Shows successful deployment on all devices (0 failures), so it does not capture post-install runtime issues (initial indexing, resource exhaustion, crashes). SCCM reports install status, not stability.
- Nexthink alone: Shows symptom timing (crash spike, high disk I/O) and implicated binary, but does not include package deployment timing or vendor-known limitations; cannot by itself identify the software change that precipitated the spike.

Correlation conclusion (evidence-backed)
- The most parsimonious correlation: SCCM deployed Document Manager v2.1 at 09:44 to all devices; the application's new auto-save indexing likely launched after install, causing high Disk I/O and a wave of `DocManager.exe` crashes detected from 10:00 onward. Devices with 4GB RAM are disproportionately likely to experience crashes due to the vendor note that under-8GB devices can hit high disk I/O and intermittent crashes during initial index builds.

Immediate data checks to confirm correlation (fast checks)
- Use Nexthink to segment crash rate by hardware (4GB vs 8GB) during 10:00–11:00 to confirm higher crash rate on 4GB devices.
- From SCCM, query the time-windowed process start events (or use endpoint logs) to see when `DocManager.exe` instances began the indexing process on devices.
- Check application logs on sample 4GB devices for vendor indexing errors or memory/disk I/O exceptions.
