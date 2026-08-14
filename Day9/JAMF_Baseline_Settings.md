# JAMF Configuration Settings — Design Team (25 devices)

This expanded document maps the supplied security baseline into JAMF Pro configuration profiles, step-by-step console actions, device verification commands, rollout guidance, remediation steps for common false positives, and sample Smart Group/policy examples. Confirm exact payload names in your JAMF Pro instance — UI labels and option locations can change between JAMF versions.

How to use this document
- Pilot: apply profiles to a small pilot Smart Group (2–3 Design devices) and validate before broad rollout.
- Scope: create separate configuration profiles per payload or group related settings (e.g., `Security & Privacy - Core`) and assign via Smart Groups (Pilot -> Phase 1 -> All Design Devices).
- Verification: use the per-item verification commands on sample devices, and use Jamf Pro reporting (Device Inventory fields + Smart Group membership) to confirm compliance.

1) FileVault disk encryption must be enabled
- Payload type: Security & Privacy -> FileVault (FileVault payload)
- JAMF console steps (example):
	1. In Jamf Pro, go to `Computers` → `Configuration Profiles` → `New` → `General` (set name: "FileVault - Design Team").
	2. Add payload: `Security & Privacy` → `FileVault` (or `FileVault` payload if present).
	3. Set `Enable FileVault` = Yes. Select `Escrow Personal Recovery Key` / `Escrow Institutional Key` as required and enable `Upload recovery key to Jamf Pro`.
	4. Scope to Pilot Smart Group, save, then expand scope after verification.
- Value: FileVault enabled; recovery key escrow to Jamf Pro inventory.
- Effect: Activates full-disk encryption; users will be prompted to enable FileVault and Jamf will escrow the recovery key for recovery and admin operations.
- Device verification (macOS):
	- Check FileVault state: `sudo fdesetup status`  → expected output: `FileVault is On.`
	- In Jamf Pro: verify `FileVault 2` fields and recovery key presence in device inventory.
- False-positive risk:
	- Key escrow failed (network or authentication issue) — device encrypted but key not yet uploaded.
	- User deferred encryption; encryption pending until next reboot or user action.
	- Managed FileVault with non-Jamf escrow (e.g., other MDM/MDM coexistence) can cause apparent non-compliance.
- Remediation steps for false positives:
	- Re-check `fdesetup status` locally. If On but no key: run a forced escrow via Jamf policy or `sudo jamf recon` to push inventory.
	- If user deferred, use Jamf policy to trigger FileVault enablement or notify the user.
- Notes: Jamf's UI label varies; confirm `FileVault` vs `Security & Privacy` placement. Test on pilot devices.

2) Gatekeeper must be enabled (identified developers only)
- Payload type: Security & Privacy -> General OR Restrictions -> Gatekeeper / App Install Restrictions
- JAMF console steps (example):
	1. `Computers` → `Configuration Profiles` → `New` → `General` (name: "Gatekeeper - Design Team").
	2. Add payload: `Security & Privacy` → `General` (or `Restrictions` → `Applications`).
	3. Set `Allow apps downloaded from:` = `App Store and identified developers` (do not enable `Anywhere`).
	4. Scope to pilot group and test with in-house signed apps.
- Value: Gatekeeper enforced for App Store and identified developers.
- Effect: Prevents execution of apps from unidentified/untrusted developers and enforces code-signing checks.
- Device verification (macOS):
	- Check Gatekeeper status: `spctl --status` → `assessments enabled` expected.
	- Confirm allowed sources via UI: System Settings → Privacy & Security → `Allow apps from:` (if shown).
- False-positive risk:
	- Internal apps not notarized or signed with expected Developer ID may be blocked even though they are approved internally.
	- Older installers or legacy apps lacking notarization may be flagged.
- Remediation steps for false positives:
	- For internal apps, ensure proper Developer ID signing and notarization; whitelist via Jamf policy (add to `AllowedApps` settings or deploy code-signing verification exceptions where strictly controlled).
	- Validate with `spctl -a -vvv /path/to/app` to see why Gatekeeper rejects it.
- Notes: JAMF naming for Gatekeeper/Restrictions changes; verify UI labels and test with an internal app.

3) Minimum macOS version: current stable minus one point release
- Payload type: Implement using Smart Groups (OS Version criteria) + Policies for remediation; optionally use Restrictions/OS Update payload for enforcement messaging.
- JAMF console steps (example):
	1. Create Smart Group: `Computers` → `Smart Computer Groups` → `New`.
	2. Name: `Design - Below Min macOS <x.y>`.
	3. Criteria: `OS Version` `is less than` `<min-version>` (enter numeric version exactly, e.g., 14.5).
	4. Create a Policy scoped to the group to notify users, enforce OS updates, or block access to sensitive resources via Conditional Access integration.
- Value: Smart Group membership for devices below chosen minimum (e.g., stable-1).
- Effect: Identifies and targets devices running older OS releases for remediation and limits exposure.
- Device verification (macOS):
	- Check version locally: `sw_vers -productVersion` → expected >= `<min-version>`.
	- In Jamf, confirm device appears in Smart Group membership.
- False-positive risk:
	- Minor version formatting differences (14.5 vs 14.5.0) — use string comparison carefully.
	- Devices on seed/beta channels or with custom builds may report unexpected version strings.
- Remediation steps for false positives:
	- Verify `sw_vers` output on device; adjust Smart Group operator or use `is less than` with canonical version formatting.
	- For devices that cannot update, document exceptions and use compensating controls.
- Notes: Jamf Pro usually requires Smart Groups + Policies to enforce OS minimums (no single toggle). Integrate with your identity provider for Conditional Access blocks if available.

4) Firewall must be enabled
- Payload type: Security & Privacy -> Firewall (Application Firewall) payload
- JAMF console steps (example):
	1. `Computers` → `Configuration Profiles` → `New` → `General` (name: "Firewall - Design Team").
	2. Add payload: `Security & Privacy` → `Firewall`.
	3. Set `Enable Firewall` = Yes. Recommended: `Block all incoming connections` = No (unless strict lockdown desired). Enable `Stealth Mode` = Yes. Configure `Automatically allow signed software to receive incoming connections` depending on environment.
	4. Scope to pilot and test network services (AirDrop, file sharing, VPN).
- Value: Firewall enabled; Stealth Mode on; default block behavior per policy.
- Effect: Blocks unsolicited inbound connections and reduces exposure to network-based attacks.
- Device verification (macOS):
	- Check firewall state: `/usr/libexec/ApplicationFirewall/socketfilterfw --getglobalstate` → `enabled` expected.
	- Stealth mode: `/usr/libexec/ApplicationFirewall/socketfilterfw --getstealthmode` → `Stealth mode enabled` expected.
	- Alternative: `defaults read /Library/Preferences/com.apple.alf globalstate` (1 = on, 0 = off, 2 = block all).
- False-positive risk:
	- Developer tools, local services, or VPN clients may be blocked until approved and appear non-compliant.
	- Some management profiles or third-party firewalls may override settings.
- Remediation steps for false positives:
	- Create exceptions for known services in the firewall payload or via additional policies.
	- Validate third-party firewall interactions and coordinate exceptions.
- Notes: Jamf UI may expose different firewall options depending on macOS version; confirm payload behavior on pilot devices.

5) Login password required after sleep/screen saver
- Payload type: Security & Privacy -> General OR Login Window / Security payload
- JAMF console steps (example):
	1. `Computers` → `Configuration Profiles` → `New` → `General` (name: "Lock on Sleep - Design Team").
	2. Add payload: `Login Window` OR `Security & Privacy` → `General`.
	3. Set `Require password` = `Immediately` (or `0 seconds`) after sleep or screen saver.
	4. Scope to pilot devices.
- Value: Require password immediately after sleep/screensaver (askForPassword=1, askForPasswordDelay=0).
- Effect: Ensures devices lock on idle/sleep and need authentication to unlock.
- Device verification (macOS):
	- Check values: `defaults -currentHost read com.apple.screensaver askForPassword` → expected `1`.
	- Delay: `defaults -currentHost read com.apple.screensaver askForPasswordDelay` → expected `0`.
	- Alternatively, test by invoking screensaver and confirming lock.
- False-positive risk:
	- Touch ID or Apple Watch unlock may mask the lock behavior in UI tests but still enforce auth.
	- MDM reporting lag — device may not yet reflect policy changes until next check-in.
- Remediation steps for false positives:
	- Re-run MDM policy on device (`sudo jamf policy`) to force settings, or restart the device.
	- Confirm that biometric unlock methods meet organizational policy; document exceptions.

6) Automatic security updates enabled
- Payload type: Software Update (or OS Update / Software Updates payload)
- JAMF console steps (example):
	1. `Computers` → `Configuration Profiles` → `New` → `General` (name: "Auto Security Updates - Design Team").
	2. Add payload: `Software Update` (or `OS Update`).
	3. Enable: `Automatically install system data files and security updates` (often shown as `ConfigDataInstall` / `CriticalUpdateInstall`). Optionally enable `Automatically install macOS updates` and `Automatically install app updates` if acceptable.
	4. Scope to pilot group and monitor update compliance.
- Value: Enable automatic installation of system data files and security updates; enable macOS update automation where policy permits.
- Effect: Ensures critical security updates install automatically and reduces exposure window.
- Device verification (macOS):
	- Check schedule: `sudo softwareupdate --schedule` → `Automatic check enabled: 1` expected.
	- Check preferences: `defaults read /Library/Preferences/com.apple.SoftwareUpdate` and look for `ConfigDataInstall` = 1, `CriticalUpdateInstall` = 1. (Exact keys may vary across macOS versions.)
	- Confirm recent updates: `softwareupdate --history`.
- False-positive risk:
	- Devices offline or behind restricted proxies may show setting enabled but cannot download/install updates.
	- Major macOS upgrades may require user consent and are not applied automatically; this can be mistaken for non-compliance.
- Remediation steps for false positives:
	- Ensure network access to Apple update servers or use a local caching server (Content Caching / SUS).
	- For devices behind managed network segments, allow update servers or use Jamf policies to push updates.

Rollout and validation plan
- Phase 1 (Pilot): Target 3 devices in a `Design Pilot` Smart Group. Apply all profiles and validate each verification command locally and via Jamf inventory.
- Phase 2 (Phased rollout): Expand to 25% of the fleet after 48 hours of stable pilot results. Monitor Jamf Smart Groups for non-compliant devices and collect false-positive cases.
- Phase 3 (Full rollout): Apply to remaining devices. Use Jamf Policies to remediate (run scripts, notify users, schedule reboots where needed).
- Verification: Create a `Compliance` Smart Group that aggregates devices failing any of the policies and run weekly reports. Use Jamf Pro's Smart Group membership and device inventory fields to track compliance numerically.

Remediation script examples (to push via Jamf Policy if safe)
- Force a Jamf policy run on a device:
```powershell
sudo jamf policy
```
- Re-check FileVault status and push inventory (on macOS):
```bash
sudo fdesetup status
sudo jamf recon
```
- Enable Gatekeeper (if disabled):
```bash
sudo spctl --master-enable
spctl --status
```
- Check firewall state:
```bash
/usr/libexec/ApplicationFirewall/socketfilterfw --getglobalstate
/usr/libexec/ApplicationFirewall/socketfilterfw --getstealthmode
```

Notes on labels and UI drift
- JAMF Pro frequently updates payload labels and the location of certain options. Where I provided a payload name (e.g., `Security & Privacy`, `FileVault`, `Software Update`), please verify in your Jamf Pro version and test on pilot devices rather than relying solely on label text — same discipline as Day 6 Intune labs.

Appendix: Example Smart Group criteria
- FileVault Not Enabled
	- Criteria: `FileVault 2 Status` `is` `Not Enabled` OR `FileVault 2 Personal Key` `is` `not uploaded`
- Below Minimum OS
	- Criteria: `OS Version` `is less than` `14.5` (example)
- Lock Not Required
	- Criteria: `askForPassword` `is not` `1` OR `askForPasswordDelay` `is not` `0`

If you want, I can now: generate Jamf profile XML/JSON payload templates for your Jamf Pro version, create the Smart Group definitions in an importable format, or craft the Jamf Policy scripts to remediate common false positives. Tell me which you'd prefer.
