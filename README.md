# Azure Arc At-Scale Deployment — SQL Server Onboarding

> **⚠️ DISCLAIMER: THIS REPOSITORY IS FOR EXAMPLE AND EDUCATIONAL PURPOSES ONLY.**
>
> All scripts, templates, and instructions provided here are **samples** intended to demonstrate
> how Azure Arc onboarding can be automated. **Do NOT execute any script in this repository
> unless you have thoroughly reviewed it, confirmed it is appropriate for your environment,
> and are absolutely sure of the impact.** The authors accept no responsibility for any
> unintended consequences resulting from the use of these materials.

---

## Overview

This project provides example templates and scripts for onboarding Windows-based SQL Server
machines to **Azure Arc** at scale. It includes:

| File | Purpose |
|------|---------|
| `arm/azuredeploy.json` | ARM template — deploys a Service Principal and resource group for Arc onboarding |
| `bicep/main.bicep` | Bicep template — same deployment, written in Bicep (recommended by Microsoft) |
| `scripts/onboard-arc.ps1` | PowerShell script — installs the Arc agent and connects a server to Azure |
| `scripts/deploy-infra.ps1` | PowerShell script — deploys the ARM or Bicep template to Azure |

---

## Prerequisites

- An **Azure subscription** with Contributor access
- **Azure CLI** installed (`az --version` to verify)
- **Bicep CLI** (bundled with Azure CLI 2.20+)
- **PowerShell 5.1+** on target SQL Servers
- **Outbound HTTPS (port 443)** from target servers to Azure endpoints
- **SQL Server 2012 or later** on target machines

---

## Is Bicep the Right Choice?

**Yes.** Bicep is Microsoft's recommended Infrastructure-as-Code language for Azure. It compiles
down to ARM JSON but is far more readable and maintainable. Both the ARM and Bicep templates
in this repo produce identical deployments — use whichever you prefer.

---

## Step-by-Step Deployment

### Step 1 — Deploy Infrastructure (Resource Group + Service Principal)

You can use either the ARM template or the Bicep template.

#### Option A: Bicep (Recommended)

```powershell
# ⚠️ EXAMPLE ONLY — Review and confirm before executing
az deployment sub create `
  --location eastus `
  --template-file bicep/main.bicep `
  --parameters projectName=arc-sql-onboarding
```

#### Option B: ARM Template

```powershell
# ⚠️ EXAMPLE ONLY — Review and confirm before executing
az deployment sub create `
  --location eastus `
  --template-file arm/azuredeploy.json `
  --parameters projectName=arc-sql-onboarding
```

### Step 2 — Deploy the Infrastructure Script

```powershell
# ⚠️ EXAMPLE ONLY — Review and confirm before executing
.\scripts\deploy-infra.ps1 -Location "eastus" -ProjectName "arc-sql-onboarding"
```

### Step 3 — Onboard SQL Servers to Azure Arc

Run the onboarding script on each target server. You can push it via SCCM, GPO, Ansible,
or remote PowerShell.

```powershell
# ⚠️ EXAMPLE ONLY — Review and confirm before executing
.\scripts\onboard-arc.ps1 `
  -TenantId       "YOUR_TENANT_ID" `
  -SubscriptionId "YOUR_SUBSCRIPTION_ID" `
  -ResourceGroup  "rg-arc-sql-onboarding" `
  -Location       "eastus" `
  -SpnAppId       "YOUR_SPN_APP_ID" `
  -SpnSecret      "YOUR_SPN_SECRET"
```

### Step 4 — Install SQL Server Extension (via Azure Policy)

After the Arc agent is installed, use Azure Policy to automatically deploy the SQL Server
extension to all Arc-enabled machines:

1. Go to **Azure Portal → Policy → Definitions**
2. Search for **"Configure Arc-enabled machines running SQL Server"**
3. Assign the policy to your resource group or subscription
4. The SQL extension will auto-install and discover SQL instances

### Step 5 — Verify

```powershell
# List all Arc-enabled servers
az connectedmachine list --resource-group "rg-arc-sql-onboarding" -o table

# List all Arc-enabled SQL Server instances
az resource list --resource-type "Microsoft.AzureArcData/sqlServerInstances" -o table
```

---

## At-Scale Deployment Tips

| Concern | Recommendation |
|---------|---------------|
| **Authentication** | Always use a Service Principal — never interactive login at scale |
| **Network** | Consider Azure Private Link for Arc if servers are in a restricted network |
| **Organization** | Group servers by environment or region into separate resource groups |
| **SQL Discovery** | Use Azure Policy to auto-deploy the SQL extension after Arc agent install |
| **Monitoring** | Assign policies for Log Analytics agent and Microsoft Defender for SQL |
| **Tagging** | Tag resources with environment, owner, and application metadata |

---

## Cleanup

```powershell
# ⚠️ This will DELETE all Arc-enrolled resources in the resource group
az group delete --name "rg-arc-sql-onboarding" --yes --no-wait
```

---

## References

- [Azure Arc documentation](https://learn.microsoft.com/azure/azure-arc/)
- [Azure Arc Jumpstart — ArcBox](https://jumpstart.azure.com/azure_jumpstart_arcbox)
- [Bicep documentation](https://learn.microsoft.com/azure/azure-resource-manager/bicep/)
- [Connect SQL Server to Azure Arc at scale](https://learn.microsoft.com/sql/sql-server/azure-arc/connect-at-scale)

---

> **⚠️ REMINDER: All content in this repository is for example purposes only.
> Review every script and template carefully before use. Do not execute unless
> you are absolutely sure it is correct for your environment.**
