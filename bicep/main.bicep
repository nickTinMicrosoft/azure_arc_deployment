// ============================================================================
// ⚠️  WARNING: THIS BICEP TEMPLATE IS FOR EXAMPLE AND EDUCATIONAL PURPOSES ONLY.
//     Do NOT deploy unless you have reviewed it thoroughly and confirmed it is
//     appropriate for your environment. Do NOT execute unless you are absolutely sure.
// ============================================================================

targetScope = 'subscription'

// ---------------------------------------------------------------------------
// Parameters
// ---------------------------------------------------------------------------

@description('Short project name used to derive resource names.')
param projectName string = 'arc-sql-onboarding'

@description('Azure region for all resources.')
param location string = 'eastus'

@description('Object ID of the Service Principal used for Arc onboarding.')
param spnObjectId string

@description('Tags applied to every resource.')
param tags object = {
  project: 'azure-arc-onboarding'
  environment: 'example'
  disclaimer: 'FOR EXAMPLE PURPOSES ONLY'
}

// ---------------------------------------------------------------------------
// Variables
// ---------------------------------------------------------------------------

var resourceGroupName = 'rg-${projectName}'

// Built-in role: Contributor
var contributorRoleId = subscriptionResourceId(
  'Microsoft.Authorization/roleDefinitions',
  'b24988ac-6180-42a0-ab88-20f7382dd24c'
)

// Built-in role: Azure Connected Machine Onboarding
var arcOnboardingRoleId = subscriptionResourceId(
  'Microsoft.Authorization/roleDefinitions',
  'b64e21ea-ac4e-4cdf-9dc9-5b892992bee7'
)

// ---------------------------------------------------------------------------
// Resource Group
// ---------------------------------------------------------------------------

resource rg 'Microsoft.Resources/resourceGroups@2022-09-01' = {
  name: resourceGroupName
  location: location
  tags: tags
}

// ---------------------------------------------------------------------------
// Module: Role Assignments (scoped to the resource group)
// ---------------------------------------------------------------------------

module roleAssignments 'modules/roleAssignments.bicep' = {
  name: 'arcRoleAssignments'
  scope: rg
  params: {
    spnObjectId: spnObjectId
    contributorRoleId: contributorRoleId
    arcOnboardingRoleId: arcOnboardingRoleId
  }
}

// ---------------------------------------------------------------------------
// Outputs
// ---------------------------------------------------------------------------

output resourceGroupName string = rg.name
output resourceGroupId string = rg.id
output location string = location
output disclaimer string = 'THIS DEPLOYMENT IS FOR EXAMPLE PURPOSES ONLY. Verify all resources before use.'
