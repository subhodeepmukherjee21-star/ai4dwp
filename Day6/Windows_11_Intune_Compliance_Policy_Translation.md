# Windows 11 Intune Compliance Policy Translation

## Current Intune UI path
This was validated against the current Intune creation flow shown in the tenant UI:

- Intune admin center > Devices > Compliance > Policies > + Create policy
- Platform: Windows 10 and later
- Profile type: Windows 10/11 compliance policy
- After selecting the policy type, the next screen includes the required fields:
  - Name: enter the policy name
  - Description: optional but recommended for operational clarity
- Settings are grouped under System security and Device health sections, with Defender-related controls under the security settings depending on tenant configuration.

> Important: The initial create-policy dialog does not show the Name field; it appears on the next page after the policy type is selected. The UI path and option names can still change slightly by tenant rollout, but the current workflow is clearly Windows 10 and later > Windows 10/11 compliance policy.

## Policy baseline
- Platform: Windows 10 and later
- Machine type: Windows 11 corporate endpoints
- Grace period: 7 days for every setting
- Enforcement: mark device non-compliant when any selected control fails

## Requirement mapping

| Requirement | Intune setting name in current UI | Value to set | Effect | False-positive risk | Recommendation |
|---|---|---|---|---|---|
| 1. BitLocker must be enabled on the OS drive | Require BitLocker | Require / Yes | Ensures the operating system drive is encrypted and protected from offline access if a device is lost or stolen. | Devices still building, BitLocker suspended, or using a non-standard OS volume layout can appear non-compliant while encryption is still completing. | Allow the 7-day grace period, confirm the OS drive is the correct volume, and do not publish while the device image is still provisioning. |
| 2. Secure Boot must be enabled | Require Secure Boot to be enabled on the device | Require / Yes | Requires UEFI Secure Boot to be on so the device only boots with a trusted firmware and boot chain. | Older OEM firmware, non-standard images, or devices booted in legacy/compatibility mode can flag as non-compliant even when the device is otherwise healthy. | Validate that approved Windows 11 images use UEFI mode and Secure Boot in firmware. Keep a controlled exception process for any legacy hardware. |
| 3. Minimum OS build: current stable release N-1 (22621.3155 -> 22621.2861) | Minimum OS version | 10.0.22621.2861 | Prevents devices below the approved security baseline from being compliant. | Some devices may report a slightly different build string, or test/VDI images may intentionally lag behind the standard build. | Use the exact approved build value in the tenant and validate version reporting; use exclusions only for approved exceptions, not broad remediation gaps. |
| 4. Windows Defender real-time protection must be on | Require real-time protection to be enabled | Require / Yes | Requires malware scanning to remain active in real time for file and process activity. | Defender startup delays, local maintenance windows, or third-party AV conflicts can cause temporary non-compliance. | Keep Defender as the approved antivirus stack, validate service health, and review exclusions or maintenance windows. |
| 5. Firewall must be enabled for all profiles | Require firewall to be enabled on all profiles | Require / Yes | Ensures Windows Firewall is active on Domain, Private, and Public networks. | Temporary VPN, guest, or trial network states can briefly trigger non-compliance while the network profile is still initialising. | Validate the approved image and ensure firewall is not disabled by scripts or network policy during onboarding. |
| 6. A PIN or password must be configured | Password required | Require / Yes | Requires users to set a password or PIN to unlock the device and protect local access. | First-run onboarding, temporary local account states, and sign-in failures can trigger a false non-compliant result. | Ensure users complete first-run setup and that only supported sign-in methods are allowed. The 7-day grace period should absorb setup delays. |
| 7. Device must not be jailbroken or rooted | No direct Windows compliance setting for jailbroken/rooted state in the Windows 10/11 compliance policy | Use MDE device health / attestation instead of a native Windows compliance rule | The intent is to prevent tampered devices from accessing protected resources. | A native Windows compliance rule does not exist for this, so a health-based signal can produce false positives if MDE data is stale or the device is in a temporary recovery state. | Use Microsoft Defender for Endpoint health and Conditional Access as the enforcement layer, and reserve exceptions only for known-approved break-glass devices. |

## Actual Intune setting names to search for in the UI
When editing the policy in Intune, search for these exact labels in the policy editor:

- Require BitLocker
- Require Secure Boot to be enabled on the device
- Minimum OS version
- Require real-time protection to be enabled
- Require firewall to be enabled on all profiles
- Password required
- Device health / Microsoft Defender for Endpoint attestation (if using a tamper signal; no direct Windows jailbreak/rooted field exists)

## UI path notes
- Create policy path: Intune admin center > Devices > Compliance > Policies > + Create policy
- Platform: Windows 10 and later
- Profile type: Windows 10/11 compliance policy
- The setting categories currently appear as System security and Device health, and some Defender controls may appear under the security section depending on tenant configuration.

## Corrected policy summary
- Name: Windows 11 Standard Compliance Baseline
- Description: Corporate baseline for supported Windows 11 endpoints
- Platform: Windows 10 and later
- Profile type: Windows 10/11 compliance policy
- Compliance action: mark devices non-compliant if any selected control fails
- Grace period: 7 days for every setting
- Assignment: All corporate Windows 11 devices; exclude only approved break-glass or test devices

## Validation steps in Intune after a device sync

### 1) Where to check the device’s compliance status for this policy
Use the following path in the Intune admin center:

- Intune admin center > Devices > All devices
- Select the target device
- Open the device details page
- Review the Compliance status card or the Policy status section
- For the exact policy, open:
  - Device > Monitor > Compliance policies
  - Or Device > Device compliance > Policy status

The quickest way to validate a single device:

- Devices > All devices > select the device > Overview
- Look for the Compliance status field
- Then open the Policy status or Device compliance section to see whether this policy is Compliant, Not compliant, or In grace period

### 2) What each status means for Conditional Access impact
- Compliant: the device meets the policy requirements and is eligible to access compliant resources through Conditional Access.
- Not compliant: the device fails one or more controls. Conditional Access will block or restrict access to protected workloads (for example, Exchange, SharePoint, Teams, or other compliance-required apps) until the issue is fixed.
- In grace period: the device is still within the configured grace period. It may be considered non-compliant for reporting, but Conditional Access often does not immediately block access during the grace period depending on policy design. This is the intended period to allow short-lived issues to self-heal without causing user outage.

### 3) BitLocker false positive: top 3 causes and fastest checks
If a device shows Not compliant on BitLocker even though BitLocker is enabled, the three most common false-positive causes are:

1. BitLocker is enabled but the OS drive is not the correct drive or is suspended
   - Fastest check: On the device, run `manage-bde -status` and inspect the Operating System Drive state.
   - Common symptom: BitLocker shows protection as Off, suspended, or not active for the OS volume even though the user believes it is enabled.

2. Intune compliance status is stale or has not refreshed after a policy change or device restart
   - Fastest check: Force a device sync and confirm the last check-in time in Intune. Also confirm the device has recently reported a refreshed compliance state.
   - Common symptom: Device shows old compliance data even though the end-user has already turned BitLocker on.

3. BitLocker is enabled only for data volumes or for a different volume, but not the actual OS drive
   - Fastest check: Check the OS drive in the BitLocker status output and confirm that the Operating System Drive is protected, not just a secondary drive.
   - Common symptom: User sees BitLocker enabled globally, but the OS volume remains unprotected.

### Recommended first 24-hour validation plan
- Check the device’s compliance status immediately after the sync
- Confirm the policy status for the exact policy name on the device page
- Review the policy’s last compliance status and timestamp
- Compare the compliance message with the device’s actual `manage-bde -status` output
- If BitLocker is reported as non-compliant, verify the OS drive state, not just the presence of a BitLocker icon in Settings
- Monitor for 24 hours to confirm the device moves into Compliant or remains In grace period without a sudden fleet-wide spike

## Final implementation note
The current Intune UI is most accurately represented by a Windows 10 and later compliance policy using the Windows 10/11 compliance policy profile type. The key correction compared with older guidance is that the admin center uses the current Windows compliance policy structure rather than older generic categories. For requirement 7, there is no direct Windows “jailbroken/rooted” Intune compliance switch; the real-world approach is to use Microsoft Defender for Endpoint health and attestation combined with Conditional Access.
