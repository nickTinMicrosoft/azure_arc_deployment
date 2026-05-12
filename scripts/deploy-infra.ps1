#Requires -Version 5.1
<#
.SYNOPSIS
    Deploys the Azure Arc onboarding infrastructure using Bicep or ARM.

.DESCRIPTION
    ⚠️  WARNING: THIS SCRIPT IS FOR EXAMPLE AND EDUCATIONAL PURPOSES ONLY.
    Do NOT execute unless you have reviewed it thoroughly, confirmed it is
    appropriate for your environment, and are absolutely sure of the impact.

    This script:
    1. Creates a Service Principal for Arc onboarding
    2. Deploys the Bicep (or ARM) template to create a resource group and role assignments

.PARAMETER Location
    Azure region for the deployment. Default: eastus

.PARAMETER ProjectName
    Short name used to derive resource names. Default: arc-sql-onboarding

.PARAMETER UseBicep
    If set, deploys the Bicep template. Otherwise, deploys the ARM template.

.EXAMPLE
    .\deploy-infra.ps1 -Location "eastus" -ProjectName "arc-sql-onboarding" -UseBicep
#>

[CmdletBinding()]
param (
    [Parameter()]
    [string]$Location = "eastus",

    [Parameter()]
    [string]$ProjectName = "arc-sql-onboarding",

    [Parameter()]
    [switch]$UseBicep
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

# --- Confirm before proceeding -------------------------------------------------
$confirmation = Read-Host "Type 'YES' to proceed with deployment (anything else to abort)"
if ($confirmation -ne "YES") {
    Write-Host "Aborted by user." -ForegroundColor Red
    exit 0
}

# --- Verify Azure CLI -----------------------------------------------------------
Write-Host "Checking Azure CLI..." -ForegroundColor Cyan
az --version | Select-Object -First 1
if ($LASTEXITCODE -ne 0) {
    Write-Error "Azure CLI is not installed. Please install it from https://aka.ms/installazurecli"
}

# --- Login check ----------------------------------------------------------------
$account = az account show 2>$null | ConvertFrom-Json
if (-not $account) {
    Write-Host "Not logged in. Running 'az login'..." -ForegroundColor Cyan
    az login
}

Write-Host "Using subscription: $($account.name) ($($account.id))" -ForegroundColor Green

# --- Create Service Principal ---------------------------------------------------
$spnName = "spn-$ProjectName"
Write-Host "Creating Service Principal: $spnName ..." -ForegroundColor Cyan

$spn = az ad sp create-for-rbac --name $spnName --skip-assignment 2>$null | ConvertFrom-Json
if (-not $spn) {
    Write-Error "Failed to create Service Principal."
}

Write-Host "Service Principal created." -ForegroundColor Green
Write-Host "  App ID  : $($spn.appId)"
Write-Host "  Tenant  : $($spn.tenant)"
Write-Host ""
Write-Warning "Save the SPN secret securely — it will not be shown again: $($spn.password)"

# --- Get SPN Object ID ----------------------------------------------------------
$spnObjectId = (az ad sp show --id $spn.appId --query id -o tsv)

# --- Deploy template ------------------------------------------------------------
$scriptRoot = Split-Path -Parent $MyInvocation.MyCommand.Path

if ($UseBicep) {
    $templateFile = Join-Path $scriptRoot "..\bicep\main.bicep"
    Write-Host "Deploying Bicep template: $templateFile" -ForegroundColor Cyan
} else {
    $templateFile = Join-Path $scriptRoot "..\arm\azuredeploy.json"
    Write-Host "Deploying ARM template: $templateFile" -ForegroundColor Cyan
}

az deployment sub create `
    --location $Location `
    --template-file $templateFile `
    --parameters projectName=$ProjectName spnObjectId=$spnObjectId `
    --name "$ProjectName-deployment" `
    --output table

if ($LASTEXITCODE -ne 0) {
    Write-Error "Deployment failed. Check the output above for details."
}

# --- Summary --------------------------------------------------------------------
Write-Host ""
Write-Host "============================================================" -ForegroundColor Green
Write-Host " Deployment complete (EXAMPLE ONLY)"                          -ForegroundColor Green
Write-Host "============================================================" -ForegroundColor Green
Write-Host ""
Write-Host "Resource Group : rg-$ProjectName"
Write-Host "Location       : $Location"
Write-Host "SPN App ID     : $($spn.appId)"
Write-Host "SPN Object ID  : $spnObjectId"
Write-Host ""
Write-Host "Next step: Run onboard-arc.ps1 on each target SQL Server."
Write-Host ""
Write-Host "⚠️  REMINDER: This is an example deployment. Review all resources in the Azure Portal." -ForegroundColor Yellow
