# Adding FinBridge Connect v3.1 to the Intune App Catalog — Step-by-step

Purpose: A runnable, followable checklist for DWP engineers to add a Windows LOB app (.intunewin) to Microsoft Intune before any phased rollout.

Worked example: FinBridge Connect v3.1 (Windows LOB .intunewin)
- Installer file: FinBridgeConnect_Setup.exe
- Install command: FinBridgeConnect_Setup.exe /silent
- Uninstall command: FinBridgeConnect_Setup.exe /uninstall /silent
- Detection: registry value HKLM\SOFTWARE\FinBridge\Connect\Version = 3.1

Note: UI labels and navigation paths can vary between tenant versions (Microsoft Endpoint Manager vs Intune portal). Where labels commonly vary I flag it and instruct you to verify the live tenant UI.

1) Where to add an app in Intune
1.1. Open the Intune / Microsoft Endpoint Manager admin center.
  - Typical navigation path: Endpoint Manager admin center -> Apps -> All apps -> + Add
  - Variation warning: Some tenants show "Apps" under "Client apps" or use slightly different menu labels. Verify your portal navigation if you do not see the exact labels.
1.2. Choose the correct app type (select one):
  - Windows LOB app (.intunewin): Select "Windows app (Win32)" or "Line-of-business app" depending on portal wording. Use this for .intunewin packages.
  - Microsoft Store app: Select "Microsoft Store" / "Microsoft Store app (new)".
  - Web link: Select "Web link" / "Link".
  - Variation warning: The exact option text can be "Windows app (Win32)", "Line-of-business app", or simply "Windows" — confirm the description that mentions .intunewin uploading.

2) Required fields when creating an LOB Windows app (use these exact values for the worked example)
2.1. App information (App details screen)
  1. Name: FinBridge Connect v3.1
  2. Description: FinBridge Connect v3.1 — secure finance connector (example: include purpose and support contact).
  3. Publisher: FinBridge
  4. Version: 3.1 (enter exact version string you want Intune to show)
  5. Logo (optional): upload if available for Company Portal display.

2.2. Program (Install/Uninstall commands)
  - Install command (Example): FinBridgeConnect_Setup.exe /silent
  - Uninstall command (Example): FinBridgeConnect_Setup.exe /uninstall /silent
  - Install behavior: choose "System" (install for all users, requires admin). Use System context for LOB apps that write to Program Files or HKLM.
  - Variation warning: Label may read "Install behavior" or "Run this program in" — confirm the option that distinguishes User vs System context.

2.3. Requirements
  - Operating system architecture: x64 (select both x64 and x86 only if you have appropriate builds).
  - Minimum operating system: For this deployment target Windows 11 — set to Windows 10 21H2 or Windows 11 (choose the minimum your environment supports).
  - Disk space or other custom requirements: add if the installer needs additional free space or RAM constraints.
  - Note on older hardware: ~5% of devices have 4GB RAM; consider adding a requirement or a scope tag to exclude them from early rings, or plan compatibility testing (see Compatibility tests TODO).

2.4. Detection rules (how Intune confirms successful install)
  - For FinBridge example use a registry detection rule:
    - Rule type: Registry
    - Hive: HKEY_LOCAL_MACHINE
    - Key path: SOFTWARE\FinBridge\Connect
    - Value name: Version
    - Detection method: Equals (or String match)
    - Value data: 3.1
  - Important: If the app is 32-bit on 64-bit Windows, the registry may live under Wow6432Node. Verify the actual path on a test device using `regedit` or PowerShell before publishing.
  - Alternative detection rules: MSI product code (GUID) or file/path presence. Choose the method that matches the installer behavior.

2.5. Return codes
  - Common mapping to configure in Intune (if editable):
    - 0 = Success
    - 3010 = Success (reboot required)
    - Any non-zero aside from known documented codes = Failure
  - Action: Ensure the installer returns standard exit codes. If the installer uses custom exit codes, add them to Intune's return code mapping so Intune treats them as success.

3) Assignment basics (targeting types and recommendation)
3.1. Assignment types explained
  1. Required (Install): Intune will push and enforce installation on targeted devices/users.
  2. Available for enrolled devices (aka Available/Optional): App appears in Company Portal and users can choose to install it.
  3. Uninstall: Targets devices/users to remove the app.
  - Variation warning: The UI might show "Available for enrolled devices" as "Available" or "Available in Company Portal". Verify wording in your tenant.

3.2. Why assign to a small pilot group first
  - Risk mitigation: Target a small pilot (e.g., 10-50 devices, and the Finance 500 group for Week 1) to catch packaging, detection, and compatibility issues before broad rollout.
  - Troubleshooting scope: Problems discovered in a small cohort are easier to diagnose and remediate; avoid impacting the entire 10,000-device fleet.
  - Rollback: If a problem requires rollback, it's faster and less disruptive when fewer devices are affected.

3.3. Example assignment plan for FinBridge v3.1
  - Pilot ring: 10 devices (IT), Required
  - Finance Week1: 500 finance users (target only those users/devices), Required
  - Expanded ring: 2,000 devices, Required or staged optional then required
  - Full production: Remaining devices, Required

4) Verification steps (confirm app presence and install status)
4.1. Confirm the app appears in the catalog
  1. In Endpoint Manager -> Apps -> All apps, search for "FinBridge Connect v3.1".
  2. Open the app record and verify App information, Program, Requirements, Detection rules, and Assignments reflect your settings.
  3. Variation warning: If you cannot find the app under "All apps", check "Client apps" -> "Apps" or use the portal search; tenant menus differ.

4.2. Check install status on an assigned test device (use both device and admin views)
  - Admin view (recommended):
    1. In Endpoint Manager -> Apps -> All apps -> select the app -> Monitor -> Device install status (or "Per-device install status").
    2. Find the test device and review the status column and any error code.
  - Device view (test user):
    1. Open Company Portal on the test device and check the App list -> find FinBridge Connect -> see "Installed" or "Install" action.
    2. If install failed, Company Portal may show the failure reason or prompt to retry.

4.3. Common statuses and meaning
  - Installed: Intune's detection rule matched and reported success. The app is present on device.
  - Failed: The install process returned a failure code or detection rule did not match. Click the device entry in the admin console to view the specific error/failure code and logs.
  - Not applicable: The app does not apply to that device — common causes: device not targeted, OS/architecture requirements not met, or assignment scope is user-only while checking a device.

4.4. Troubleshooting tips
  - Verify the detection registry key on the test device manually with PowerShell:
    ```powershell
    Get-ItemProperty -Path 'HKLM:\SOFTWARE\FinBridge\Connect' -Name Version
    ```
  - If the key is not present, check installer logs on the device (often in %TEMP% or vendor-specified logs) to find why installation did not complete.
  - Check Intune Management Extension logs on the device: `C:\ProgramData\Microsoft\IntuneManagementExtension\Logs`.
  - Common fixes: adjust detection rule path (Wow6432Node), add missing prerequisite, mark 3010 as success if installer requires reboot.

5) Final checklist before saving and assigning the app
  1. Verify .intunewin integrity and signer certificate.
  2. Confirm install/uninstall commands work silently on a clean test VM.
  3. Confirm the registry detection rule matches a live test install (including 32-bit/64-bit registry nuances).
  4. Add return-code mappings for any non-standard successful exit codes (e.g., 3010 = success + reboot).
  5. Assign to a small IT pilot group (Required) and validate for 48–72 hours before assigning Finance Week1 (500 users).

Appendix: Quick PowerShell snippets
  - Verify registry detection value:
    ```powershell
    $v = (Get-ItemProperty -Path 'HKLM:\SOFTWARE\FinBridge\Connect' -Name Version -ErrorAction SilentlyContinue).Version
    if ($v -eq '3.1') { Write-Host 'Detected: 3.1' } else { Write-Host "Detected: $v" }
    ```

  - Check Intune Management Extension logs (example path):
    ```powershell
    Get-ChildItem -Path 'C:\ProgramData\Microsoft\IntuneManagementExtension\Logs' -Filter '*.log' | Select-Object -Last 5
    ```

End of guide. If you want, I can also produce a copyable checklist for use by the deployment runbook or create a companion test script for the 4GB RAM devices.
