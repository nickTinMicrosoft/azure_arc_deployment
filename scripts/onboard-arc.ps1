#Requires -Version 5.1
#Requires -RunAsAdministrator
<#
.SYNOPSIS
    Installs the Azure Arc Connected Machine agent and connects a SQL Server to Azure Arc.

.DESCRIPTION
    ⚠️  WARNING: THIS SCRIPT IS FOR EXAMPLE AND EDUCATIONAL PURPOSES ONLY.
    Do NOT execute unless you have reviewed it thoroughly, confirmed it is
    appropriate for your environment, and are absolutely sure of the impact.

    This script is designed to run on each target SQL Server machine. It:
    1. Downloads and installs the Azure Connected Machine agent
    2. Connects the machine to Azure Arc using a Service Principal
    3. Verifies the connection

    Push this script to target servers via SCCM, GPO, Ansible, or remote PowerShell.

.PARAMETER TenantId
    Your Azure AD (Entra ID) tenant ID.

.PARAMETER SubscriptionId
    The Azure subscription ID to register the server in.

.PARAMETER ResourceGroup
    The resource group where Arc-enabled servers will appear.

.PARAMETER Location
    Azure region (must match the resource group location).

.PARAMETER SpnAppId
    Application (client) ID of the Service Principal.

.PARAMETER SpnSecret
    Client secret of the Service Principal.

.PARAMETER Tags
    Optional. Comma-separated tags in the format 'key=value'.

.EXAMPLE
    .\onboard-arc.ps1 `
        -TenantId       "xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx" `
        -SubscriptionId "xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx" `
        -ResourceGroup  "rg-arc-sql-onboarding" `
        -Location       "eastus" `
        -SpnAppId       "xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx" `
        -SpnSecret      "your-spn-secret"
#>

[CmdletBinding()]
param (
    [Parameter(Mandatory)]
    [string]$TenantId,

    [Parameter(Mandatory)]
    [string]$SubscriptionId,

    [Parameter(Mandatory)]
    [string]$ResourceGroup,

    [Parameter(Mandatory)]
    [string]$Location,

    [Parameter(Mandatory)]
    [string]$SpnAppId,

    [Parameter(Mandatory)]
    [string]$SpnSecret,

    [Parameter()]
    [string]$Tags = "project=arc-sql-onboarding,environment=example"
)

# ============================================================================
# ⚠️  THIS SCRIPT IS FOR EXAMPLE PURPOSES ONLY.
#     Review every command before executing. Do NOT run in production without
#     thorough validation for your environment.
# ============================================================================

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

Write-Host ""
Write-Host "============================================================" -ForegroundColor Yellow
Write-Host " ⚠️  WARNING: EXAMPLE SCRIPT — FOR EDUCATIONAL USE ONLY"     -ForegroundColor Yellow
Write-Host " Do NOT execute unless you are absolutely sure."              -ForegroundColor Yellow
Write-Host "============================================================" -ForegroundColor Yellow
Write-Host ""

# --- Pre-flight checks ----------------------------------------------------------

# Check if already connected
$agentPath = "$env:ProgramFiles\AzureConnectedMachineAgent\azcmagent.exe"
if (Test-Path $agentPath) {
    $status = & $agentPath show --json 2>$null | ConvertFrom-Json
    if ($status.status -eq "Connected") {
        Write-Host "This machine is already connected to Azure Arc." -ForegroundColor Green
        Write-Host "  Resource Name : $($status.resourceName)"
        Write-Host "  Resource Group: $($status.resourceGroup)"
        Write-Host "Skipping installation."
        exit 0
    }
}

# --- Download the agent ---------------------------------------------------------
$installerUrl = "https://aka.ms/AzureConnectedMachineAgent"
$installerPath = "$env:TEMP\AzureConnectedMachineAgent.msi"

Write-Host "Downloading Azure Connected Machine agent..." -ForegroundColor Cyan
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
Invoke-WebRequest -Uri $installerUrl -OutFile $installerPath -UseBasicParsing

if (-not (Test-Path $installerPath)) {
    Write-Error "Failed to download the agent installer."
}

# --- Install the agent ----------------------------------------------------------
Write-Host "Installing Azure Connected Machine agent..." -ForegroundColor Cyan
$installArgs = '/i "{0}" /qn /norestart' -f $installerPath
$process = Start-Process msiexec.exe -ArgumentList $installArgs -Wait -PassThru

if ($process.ExitCode -ne 0) {
    Write-Error "Agent installation failed with exit code $($process.ExitCode)."
}

Write-Host "Agent installed successfully." -ForegroundColor Green

# --- Connect to Azure Arc -------------------------------------------------------
Write-Host "Connecting to Azure Arc..." -ForegroundColor Cyan

& "$env:ProgramFiles\AzureConnectedMachineAgent\azcmagent.exe" connect `
    --service-principal-id $SpnAppId `
    --service-principal-secret $SpnSecret `
    --tenant-id $TenantId `
    --subscription-id $SubscriptionId `
    --resource-group $ResourceGroup `
    --location $Location `
    --tags $Tags

if ($LASTEXITCODE -ne 0) {
    Write-Error "Failed to connect to Azure Arc. Check the output above."
}

# --- Verify connection -----------------------------------------------------------
Write-Host "Verifying connection..." -ForegroundColor Cyan
& "$env:ProgramFiles\AzureConnectedMachineAgent\azcmagent.exe" show

Write-Host ""
Write-Host "============================================================" -ForegroundColor Green
Write-Host " ✅ Machine connected to Azure Arc (EXAMPLE ONLY)"           -ForegroundColor Green
Write-Host "============================================================" -ForegroundColor Green
Write-Host ""
Write-Host "Next steps:"
Write-Host "  1. Verify the machine in the Azure Portal under Azure Arc → Servers"
Write-Host "  2. The SQL Server extension will be auto-installed if Azure Policy is assigned"
Write-Host ""
Write-Host "⚠️  REMINDER: This is an example script. Verify the connection in the Azure Portal." -ForegroundColor Yellow

# --- Cleanup --------------------------------------------------------------------
Remove-Item $installerPath -Force -ErrorAction SilentlyContinue
