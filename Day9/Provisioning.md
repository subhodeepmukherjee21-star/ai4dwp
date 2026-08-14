# Azure Virtual Desktop (AVD) Provisioning — POOL-FIN-01

This document describes the planned steps and the helper script to provision an AVD pooled host pool `POOL-FIN-01` in `Central US` for the Windows 11 migration project. The included script is parameterized and intended to be executed locally from a machine with Azure CLI authenticated.

Required inputs
- Subscription ID
- Resource group name
- Microsoft 365 tenant: zippyops.in
- M365 user to grant access (UPN / email)

High-level steps (manual or scripted)
1. Verify Azure sign-in and the signed-in identity's role permissions on the subscription/resource group.
2. Create or validate the resource group.
3. Ensure the `desktopvirtualization` Azure CLI extension is installed.
4. Create a pooled host pool `POOL-FIN-01` with Breadth-first load balancing and a 5-session-per-host limit.
5. Create a `FinBridge-Workspace` workspace and create a Desktop application group registered to the host pool and workspace.
6. Provision one Windows 11 multi-session VM as a session host (Standard_B2ms) with Trusted Launch (Secure Boot + vTPM), Entra ID (Azure AD) join only.
7. Assign RBAC roles to the supplied M365 account so it can RDP into the VM and access the published desktop via AVD client.
8. Verify the session host reaches `Available` state in AVD; diagnose VM-level issues (services, logs) if it doesn't.

Scripts
- `provision_avd.ps1` — PowerShell script with checks and staged commands to perform steps 1–5 and prepare for session host creation. The script will:
  - validate `az` login and subscription
  - ensure the `desktopvirtualization` extension is installed
  - create the resource group (if missing)
  - create the host pool `POOL-FIN-01` with Breadth-first load balancing and maximum 5 sessions per host
  - create the `FinBridge-Workspace` workspace
  - create a Desktop application group and show the ARM IDs needed to register the app group with the workspace
  - print the `az vm create` sample and role-assignment commands for the session host (the VM creation step is left interactive because image URNs and Trusted Launch flags vary by subscription/region)

Notes and caveats
- The script will attempt role-assignment operations; these require `Microsoft.Authorization/roleAssignments/write` permission. If you lack this permission, the script will stop and tell you explicitly.
- The exact Windows 11 AVD-optimized image URN varies by region and subscription; the script guides you to list and choose an image URN before creating the VM.
- Trusted Launch requires supported VM sizes and the region to support Trusted Launch. If `az vm create` fails with Trusted Launch flags, check the error and consider creating the VM without Trusted Launch and enabling it where supported.
- AVD session hosts must be Azure AD joined and have the AVD agent and the required extensions installed; the script provides guidance for using the VM Custom Script Extension to run post-provisioning configuration.

Troubleshooting session host availability
- Check the VM's boot diagnostics (serial console) and guest agent status in the Azure portal.
- From the VM, run `dsregcmd /status` to confirm Azure AD join state.
- Verify outbound connectivity to Microsoft Entra endpoints and to Windows Update/CRL services — lack of outbound access commonly blocks AAD join or extension onboarding.
- Inspect logs written to `C:\Windows\Temp\AVDProvisioningLogs` (the sample post-provisioning script writes there) or the Azure VM's extension logs under `C:\WindowsAzure\Logs`.

See `Day9\provision_avd.ps1` and `Day9\README.md` for usage and next steps.
