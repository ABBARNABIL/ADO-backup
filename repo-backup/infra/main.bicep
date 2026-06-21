// =============================================================================
// main.bicep
// -----------------------------------------------------------------------------
// Provisions a hardened Azure Storage account and a private blob container for
// Azure DevOps repository backups.
//
// Security & DR posture:
//   - GZRS redundancy (geo-redundant) for disaster recovery
//   - HTTPS only, minimum TLS 1.2
//   - Shared Key authorization disabled (Entra ID / RBAC only)
//   - Public blob (anonymous) access disabled
//   - Blob versioning + blob/container soft-delete enabled
// =============================================================================

@description('Name of the storage account (3-24 lowercase letters/numbers, globally unique).')
@minLength(3)
@maxLength(24)
param storageAccountName string

@description('Azure region for the storage account.')
param location string = resourceGroup().location

@description('Name of the blob container that will hold the repository bundles.')
param containerName string = 'repo-backups'

@description('Redundancy / SKU. GZRS recommended for geo-redundant DR.')
@allowed([
  'Standard_LRS'
  'Standard_ZRS'
  'Standard_GRS'
  'Standard_GZRS'
  'Standard_RAGRS'
])
param skuName string = 'Standard_GZRS'

@description('Soft-delete retention in days for blobs and containers.')
@minValue(1)
@maxValue(365)
param softDeleteRetentionDays int = 90

resource storageAccount 'Microsoft.Storage/storageAccounts@2023-05-01' = {
  name: storageAccountName
  location: location
  sku: {
    name: skuName
  }
  kind: 'StorageV2'
  properties: {
    accessTier: 'Hot'
    supportsHttpsTrafficOnly: true
    minimumTlsVersion: 'TLS1_2'
    allowBlobPublicAccess: false
    allowSharedKeyAccess: false
    publicNetworkAccess: 'Enabled'
    encryption: {
      services: {
        blob: {
          enabled: true
        }
      }
      keySource: 'Microsoft.Storage'
    }
    networkAcls: {
      defaultAction: 'Allow' // tighten to 'Deny' + rules/private endpoint if required
    }
  }
}

resource blobService 'Microsoft.Storage/storageAccounts/blobServices@2023-05-01' = {
  parent: storageAccount
  name: 'default'
  properties: {
    isVersioningEnabled: true
    deleteRetentionPolicy: {
      enabled: true
      days: softDeleteRetentionDays
    }
    containerDeleteRetentionPolicy: {
      enabled: true
      days: softDeleteRetentionDays
    }
  }
}

resource container 'Microsoft.Storage/storageAccounts/blobServices/containers@2023-05-01' = {
  parent: blobService
  name: containerName
  properties: {
    publicAccess: 'None'
  }
}

output storageAccountId string = storageAccount.id
output storageAccountName string = storageAccount.name
output containerName string = container.name
