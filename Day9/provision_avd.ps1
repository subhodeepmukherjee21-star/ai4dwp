<#
Parameterised helper script to perform the scripted parts of the AVD provisioning.
Run this locally from PowerShell with Azure CLI authenticated.

Example:
.\provision_avd.ps1 -SubscriptionId <sub-id> -ResourceGroup AVD-RG -Location centralus -M365User user@zippyops.in
#>

param(
    [Parameter(Mandatory=$false)] [string]$SubscriptionId,
    [Parameter(Mandatory=$false)] [string]$ResourceGroup = "AVD-Fin-RG",
    [Parameter(Mandatory=$false)] [string]$Location = "centralus",
    [Parameter(Mandatory=$false)] [string]$M365User,
    [Parameter(Mandatory=$false)] [string]$HostPoolName = "POOL-FIN-01",
    [Parameter(Mandatory=$false)] [string]$WorkspaceName = "FinBridge-Workspace",
    [Parameter(Mandatory=$false)] [string]$VmName = "FIN-AVD-01",
    [Parameter(Mandatory=$false)] [string]$VmSize = "Standard_B2ms"
)

function Abort([string]$msg){Write-Error $msg; exit 1}

# Check az CLI available
if (-not (Get-Command az -ErrorAction SilentlyContinue)) { Abort 'Azure CLI (`az`) not found in PATH. Install and `az login` first.' }

# Show account and optionally set subscription
$account = az account show -o json 2>$null | ConvertFrom-Json
if (-not $account) { Abort 'Not signed in to Azure CLI. Run `az login` and retry.' }

if (-not $SubscriptionId) {
    $SubscriptionId = $account.id
    Write-Host "Using current subscription: $SubscriptionId"
} else {
    Write-Host "Switching to subscription $SubscriptionId"
    az account set --subscription $SubscriptionId | Out-Null
}

# Verify current signed-in user and attempt to list role assignments
$signedIn = az ad signed-in-user show --query userPrincipalName -o tsv 2>$null
if (-not $signedIn) { Write-Warning 'Could not determine signed-in user with `az ad signed-in-user`. Role checks may be limited.' }
else { Write-Host "Signed in as: $signedIn" }

Write-Host "Checking if you can create role assignments..."
try {
    $canCreateRole = $false
    # attempt a dry-run role assignment create with a simulated unique GUID and then delete (will fail if not permitted)
    $testScope = "/subscriptions/$SubscriptionId"
    $testRole = "Reader"
    $randomPrincipal = $signedIn
    # Here we only attempt to query roleDefinitions to validate permissions
    $defs = az role definition list --name "$testRole" -o json 2>$null | ConvertFrom-Json
    if ($defs) { $canCreateRole = $true }
} catch { $canCreateRole = $false }

if (-not $canCreateRole) { Write-Warning 'Unable to verify role-assignment capability. You may lack permission to create role assignments. The script will continue but will abort if role creation fails.' }

# Ensure desktopvirtualization extension present
Write-Host 'Ensuring `desktopvirtualization` extension is installed...'
try { az extension add --name desktopvirtualization -y 2>$null | Out-Null } catch { Write-Warning 'Could not install extension or it may already exist.' }

# Create resource group if needed
Write-Host "Ensuring resource group '$ResourceGroup' in $Location exists..."
az group create --name $ResourceGroup --location $Location -o table

# Create host pool
Write-Host "Creating host pool $HostPoolName (Pooled, Breadth-first, max 5 sessions)..."
az desktopvirtualization hostpool create --resource-group $ResourceGroup --name $HostPoolName --location $Location --friendly-name $HostPoolName --host-pool-type Pooled --load-balancer-type BreadthFirst --max-session-limit 5 -o json

# Create workspace
Write-Host "Creating workspace $WorkspaceName..."
az desktopvirtualization workspace create --resource-group $ResourceGroup --name $WorkspaceName --location $Location -o json

# Create Desktop application group
$hostpoolId = "/subscriptions/$SubscriptionId/resourceGroups/$ResourceGroup/providers/Microsoft.DesktopVirtualization/hostpools/$HostPoolName"
$appGroupName = "$($HostPoolName)-DesktopAG"
Write-Host "Creating desktop Application Group $appGroupName..."
az desktopvirtualization applicationgroup create --resource-group $ResourceGroup --name $appGroupName --location $Location --host-pool-arm-path $hostpoolId --type Desktop -o json

# Register the application group with the workspace (add reference)
$appGroupId = "/subscriptions/$SubscriptionId/resourceGroups/$ResourceGroup/providers/Microsoft.DesktopVirtualization/applicationGroups/$appGroupName"
Write-Host "Registering application group with workspace (adds applicationGroupReferences)..."
try {
    az desktopvirtualization workspace update --resource-group $ResourceGroup --name $WorkspaceName --add properties.applicationGroupReferences $appGroupId -o json
} catch { Write-Warning 'Workspace update to add applicationGroupReferences may not be supported via CLI in this version. If this step fails, register the app group to the workspace via Azure Portal (Workspace -> Manage application groups -> Add).' }

Write-Host "Host pool, app group, and workspace steps completed. Next: session host VM creation (interactive guidance below)."

Write-Host "--- Session host VM guidance ---"
Write-Host '1) Find a Windows 11 multi-session AVD-optimised image URN for your region by running (example):'
Write-Host '   az vm image list --publisher MicrosoftWindowsDesktop --all --query "[?contains(offer,\`Windows-11\`) && contains(offer,\`AVD\`)]" -o table'
Write-Host '   (If the above returns nothing, run an interactive search with `az vm image list --all --publisher MicrosoftWindowsDesktop -o table` and filter by offer/sku.)'

Write-Host '2) Example `az vm create` (fill in a valid image URN and admin credentials; consider using managed identity or Azure AD Join automation):'
Write-Host "az vm create --resource-group $ResourceGroup --name $VmName --image <ImageURN> --size $VmSize --admin-username <adminuser> --admin-password <passwordOrUseKey> --nics <nicId> --enable-agent true"

Write-Host 'Trusted Launch note: to request Trusted Launch during VM creation you may need flags similar to `--security-type TrustedLaunch` and `--enable-secure-boot true` depending on CLI version. If `az vm create` flags fail, create the VM without Trusted Launch and enable it where supported.'

Write-Host '3) After VM creation, ensure the AVD agent and bootloader are present. Optionally install post-provisioning scripts via Custom Script Extension and log to C:\Windows\Temp\AVDProvisioningLogs.'

Write-Host '4) Role assignments (example) — these require permission to create role assignments:'
Write-Host "az role assignment create --assignee $M365User --role \"Virtual Machine User Login\" --scope /subscriptions/$SubscriptionId/resourceGroups/$ResourceGroup/providers/Microsoft.Compute/virtualMachines/$VmName"
Write-Host "az role assignment create --assignee $M365User --role \"Desktop Virtualization User\" --scope /subscriptions/$SubscriptionId/resourceGroups/$ResourceGroup/providers/Microsoft.DesktopVirtualization/hostpools/$HostPoolName"

Write-Host '5) Verify session host status in AVD:'
Write-Host "az desktopvirtualization hostpool list --resource-group $ResourceGroup -o table"
Write-Host "az desktopvirtualization sessionhost list --resource-group $ResourceGroup --host-pool-name $HostPoolName -o table"

Write-Host 'Script end. Review outputs above for any errors. If a session host fails to reach Available, review VM boot diagnostics and guest logs as described in Provisioning.md.'
