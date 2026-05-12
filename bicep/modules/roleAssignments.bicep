// ============================================================================
// ⚠️  WARNING: THIS FILE IS FOR EXAMPLE AND EDUCATIONAL PURPOSES ONLY.
//     Do NOT deploy unless you have reviewed it and confirmed it is appropriate
//     for your environment.
// ============================================================================

@description('Object ID of the Service Principal for Arc onboarding.')
param spnObjectId string

@description('Resource ID of the Contributor role definition.')
param contributorRoleId string

@description('Resource ID of the Azure Connected Machine Onboarding role definition.')
param arcOnboardingRoleId string

// Contributor — allows the SPN to manage resources in the resource group
resource contributorAssignment 'Microsoft.Authorization/roleAssignments@2022-04-01' = {
  name: guid(resourceGroup().id, spnObjectId, 'contributor')
  properties: {
    roleDefinitionId: contributorRoleId
    principalId: spnObjectId
    principalType: 'ServicePrincipal'
    description: 'EXAMPLE ONLY — Contributor role for Arc onboarding SPN'
  }
}

// Azure Connected Machine Onboarding — minimum role needed to register Arc agents
resource arcOnboardingAssignment 'Microsoft.Authorization/roleAssignments@2022-04-01' = {
  name: guid(resourceGroup().id, spnObjectId, 'arc-onboarding')
  properties: {
    roleDefinitionId: arcOnboardingRoleId
    principalId: spnObjectId
    principalType: 'ServicePrincipal'
    description: 'EXAMPLE ONLY — Arc Onboarding role for the service principal'
  }
}
