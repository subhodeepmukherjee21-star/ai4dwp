# Legal (Floor 6) — App Crash Incident: Scope Facts

Source: Nexthink DEX export (Legal-Win11 device group — 45 devices)
- Device group: Legal-Win11 (45 devices)
- 2024-03-25 08:00 — DEX Score: 91 | App crash rate: 0.1% | Disk I/O: Normal
- 2024-03-25 09:00 — DEX Score: 90 | App crash rate: 0.2% | Disk I/O: Normal
- 2024-03-25 10:00 — DEX Score: 58 | App crash rate: 6.2% | Disk I/O: High
- 2024-03-25 11:00 — DEX Score: 55 | App crash rate: 6.8% | Disk I/O: High
- Top crashing process (10:00–11:00): `DocManager.exe` — 74% of all crashes in this window

Source: SCCM deployment log (Legal-Win11 collection)
- [09:38:20] Deployment started: "Legal Document Manager v2.1" to collection Legal-Win11 (45 devices)
- [09:44:07] Install completed: 45 of 45 devices
- [09:44:07] Install result: Success, 0 failures
- Package details:
  - Previous version deployed: Document Manager v2.0 (stable, deployed 6 weeks ago)
  - New version: Document Manager v2.1
  - Vendor notes (v2.1): includes new auto-save feature. Known limitation: on devices with under 8GB RAM, the auto-save indexing process can cause high disk I/O and intermittent crashes during the first few hours after installation while the initial index builds.
- Legal-Win11 fleet hardware profile: 60% have 8GB RAM, 40% have 4GB RAM

Direct facts (no inference)
- Deployment of Document Manager v2.1 completed across all 45 devices between 09:38 and 09:44.
- A sharp app-crash spike and DEX score drop occurred at 10:00–11:00 with high disk I/O and most crashes attributed to `DocManager.exe`.
- Vendor explicitly documents a known limitation where auto-save indexing on devices with <8GB RAM can cause high Disk I/O and intermittent crashes during initial indexing.
