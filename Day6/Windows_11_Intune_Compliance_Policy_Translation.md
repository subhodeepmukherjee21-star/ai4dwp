# Windows 11 Intune Compliance Policy Translation

## Policy baseline
- Platform: Windows 10 and later
- Assign to: All corporate Windows 11 devices
- Grace period: 7 days for every setting
- Intune UI note: Microsoft occasionally renames or reorganizes setting categories in the Intune admin center. The path below is the latest known pattern, but always verify the tenant-specific UI before publishing.

## Recommended Intune compliance policy structure
- Intune admin center > Devices > Compliance > Policies > + Create policy
- Platform: Windows 10 and later
- Settings categories to review:
  - System security
  - Device health
  - Device properties
  - Microsoft Defender for Endpoint / Endpoint protection (if tenant has MDE integration)

## Requirement mapping

| Requirement | Intune setting name | Value | Effect | False-positive risk | Recommendation |
|---|---|---|---|---|---|
| 1. BitLocker must be enabled on the OS drive | Require BitLocker | Yes / Require | A compliant Windows device must have BitLocker protection enabled for the operating system drive. This prevents offline access to the OS volume if a device is lost or stolen. | Healthy devices with BitLocker suspended, delayed encryption, or a nonstandard OS volume layout can be reported as non-compliant until encryption completes or the OS drive is correctly detected. | Keep policies aligned to the approved BitLocker baseline, allow the device time to finish encryption, and avoid setting compliance too aggressively while the device is still provisioning. Use a 7-day grace period and monitor the BitLocker status in the device timeline. |
| 2. Secure Boot must be enabled | Require Secure Boot to be enabled on the device | Yes / Require | Requires the device firmware to boot with Secure Boot enabled for a trusted startup path. This blocks many common tampering and rootkit attacks before Windows loads. | Some older or custom OEM firmware, virtual desktop images, or devices booted in legacy/compatibility mode may appear non-compliant even though the device is otherwise healthy. | Confirm OEM firmware is configured to use UEFI mode with Secure Boot enabled, and ensure the base image is not using legacy BIOS boot. Keep a clear exception process for approved legacy hardware. |
| 3. Minimum OS build: current stable release N-1 (22621.3155 -> 22621.2861) | Minimum OS version | 10.0.22621.2861 | Devices below the minimum Windows build are blocked from compliance. This enforces a supported and patched baseline and reduces exposure to known issues. | Devices that are on the correct feature release but have a slightly different build string, or devices that are not yet reporting the full build number, can be flagged. Also some managed VDI or test images may be lower than the standard corporate baseline. | Prefer the exact corporate approved build string and validate the version reporting in Intune. If a small number of images are intentionally behind the standard baseline, identify them with a group exclusion rather than weakening the policy. |
| 4. Windows Defender real-time protection must be on | Require real-time protection to be enabled | Yes / Require | Requires Microsoft Defender Antivirus real-time scanning to be active. This helps detect and stop malware as files are created, modified, or accessed. | Healthy devices with transient security agent startup delays, a disabled local policy during maintenance, or third-party AV conflicts can be briefly marked non-compliant. | Use Defender only as the approved AV stack, keep the device agent healthy, and review any enterprise AV exclusions or maintenance windows. The 7-day grace period reduces short-lived false positives. |
| 5. Firewall must be enabled for all profiles | Require firewall to be enabled on all profiles | Yes / Require | Ensures Windows Firewall is active for domain, private, and public network profiles. This reduces exposure to unauthorised inbound traffic and weak network posture. | Devices with a managed network profile that is still initializing, temporary VPN/guest network profiles, or a deliberately quarantined network state may appear non-compliant until the profile is fully established. | Validate that the firewall service is enabled on the approved image and make sure VPN or network policy scripts do not disable firewall during initial provisioning. Avoid broad exclusions; use a limited exception list only when required. |
| 6. A PIN or password must be configured | Password required | Yes / Require password to unlock the device | Requires a local sign-in mechanism such as a PIN or password before a device can be used and unlock. This provides a basic barrier against unauthorised local access. | Healthy devices enrolling into a managed environment can sometimes show this as non-compliant while the user is still in first-run setup, temporary local accounts are in use, or after a corporate account sign-in issue. | Enforce this at the standard Windows sign-in policy, ensure first-run tasks complete before checking compliance, and confirm the user is not using unsupported sign-in methods. The 7-day grace period should absorb brief setup delays. |
| 7. Device must not be jailbroken or rooted | No native Windows 11 Intune compliance setting for jailbroken/rooted status | Use a device health / MDE attestation compliance signal, not a direct Windows compliance rule | The intent is to block devices that have been tampered with or altered beyond the trusted baseline. | Windows 11 does not have a native Intune compliance control equivalent to iOS/Android jailbroken/rooted checks. Using a proxy signal such as MDE health can produce false positives on devices with stale compliance data, repaired OS, or partial security agent health issues. | Use Microsoft Defender for Endpoint device health and Conditional Access as the enforcement layer for tamper detection. Keep attestation healthy, validate security agent state, and exclude only known-good testing or break-glass devices. |

## UI path and known-change notes

### Latest known Intune UI path
- Intune admin center > Devices > Compliance > Policies > + Create policy > Windows 10 and later
- Then review these settings sections:
  - System security
  - Device health
  - Microsoft Defender Antivirus / Endpoint protection (if tenant has the relevant integration)

### UI-change flags
- The category names can shift over time: for example, Microsoft sometimes moves settings between System security, Device health, and Endpoint protection. 
- The exact naming of some security controls may differ slightly in the UI depending on tenant configuration, feature rollout, or whether Defender for Endpoint is enabled.
- The safest method before publishing is to search the policy editor by the setting name (for example, “Require BitLocker”, “Minimum OS version”, “Require firewall to be enabled on all profiles”).

## Suggested Intune policy summary for publication
- Policy name: Windows 11 Standard Compliance Baseline
- Platform: Windows 10 and later
- Mark device as noncompliant when any selected control fails
- Grace period: 7 days for all settings
- Assign to: All Windows 11 corporate devices (exclude approved break-glass/test devices only)

## Final implementation note
This policy translates the baseline into Intune compliance controls as closely as possible for Windows 11. The one area that is not a native Windows compliance control is the “jailbroken or rooted” check. For that requirement, the practical and safer approach is to enforce device integrity via Microsoft Defender for Endpoint health and attestation, rather than to rely on a direct Intune root/jailbreak rule that does not exist for the Windows platform.
