# Day9 — AVD Provisioning artifacts

Files added:
- `Provisioning.md` — high-level runbook, notes, and troubleshooting guidance.
- `provision_avd.ps1` — parameterized PowerShell script to perform the scripted parts of the deployment.

How to use
1. Open PowerShell on a machine with `az` authenticated.
2. Review and edit `provision_avd.ps1` to fill any missing values (SubscriptionId, ResourceGroup, M365 account, admin credentials for the VM if you choose password-based admin access).
3. Run the script and follow prompts.

Disclaimer
This repository contains helper scripts. Running them will perform operations in your Azure subscription. Review and test in a non-production subscription before broad use.
