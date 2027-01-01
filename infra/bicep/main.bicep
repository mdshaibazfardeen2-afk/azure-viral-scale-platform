// Azure Viral-Scale Platform — main composition (resource group scope)
// Deploy: az deployment group create -g <rg> --template-file infra/bicep/main.bicep --parameters infra/bicep/environments/dev.bicepparam

targetScope = 'resourceGroup'

@description('Short lowercase prefix for resource names (2-10 chars).')
@minLength(2)
@maxLength(10)
param namePrefix string = 'viral'

@description('Environment name. dev = cost-optimised baseline; prod = viral-ready sizing.')
@allowed(['dev', 'prod'])
param environment string = 'dev'

@description('Azure region for the workload resources.')
param location string = resourceGroup().location

@description('Container image for the API.')
param containerImage string = 'mcr.microsoft.com/azuredocs/containerapps-helloworld:latest'

@description('SQL administrator login name.')
param sqlAdminLogin string = 'viraladmin'

@description('SQL administrator password - pass in from an environment variable; never commit it.')
@secure()
param sqlAdminPassword string

// --- sizing: defaults = cheap baseline; environments/prod.bicepparam overrides ---
param containerCpu string = '0.25'
param containerMemory string = '0.5Gi'
param minReplicas int = 0
param maxReplicas int = 3

@description('Deploy Azure Managed Redis. Set to false in dev to save cost - the starter API does not use Redis.')
param deployRedis bool = true
param redisSkuName string = 'Balanced_B0'
param redisHighAvailability bool = false
param sqlSkuName string = 'Basic'
param sqlSkuTier string = 'Basic'

param tags object = {
  project: 'azure-viral-scale-platform'
  owner: 'mdshaibazfardeen2-afk'
}

var baseName = toLower('${namePrefix}-${environment}')
var shortHash = uniqueString(resourceGroup().id)

// ---------------------------------------------------------------------------------------------
// Observability: Log Analytics + Application Insights
// ---------------------------------------------------------------------------------------------
module observability 'modules/observability.bicep' = {
  name: 'observability'
  params: {
    location: location
    workspaceName: '${baseName}-law'
    appInsightsName: '${baseName}-ai'
    tags: tags
  }
}

// ---------------------------------------------------------------------------------------------
// Identity: user-assigned managed identity for the app (no passwords in env vars)
// ---------------------------------------------------------------------------------------------
module identity 'modules/identity.bicep' = {
  name: 'identity'
  params: {
    location: location
    name: '${baseName}-id'
    tags: tags
  }
}

// ---------------------------------------------------------------------------------------------
// Network: VNet with the Container Apps subnet (delegated) + private-endpoints subnet
// ---------------------------------------------------------------------------------------------
module network 'modules/network.bicep' = {
  name: 'network'
  params: {
    location: location
    vnetName: '${baseName}-vnet'
    tags: tags
  }
}

// ---------------------------------------------------------------------------------------------
// Cache: Azure Managed Redis (sessions, hot reads, rate-limit counters)
// ---------------------------------------------------------------------------------------------
module cache 'modules/cache.bicep' = if (deployRedis) {
  name: 'cache'
  params: {
    name: '${baseName}-redis'
    location: location
    skuName: redisSkuName
    highAvailability: redisHighAvailability
    tags: tags
  }
}

// ---------------------------------------------------------------------------------------------
// Database: Azure SQL server + app database
// ---------------------------------------------------------------------------------------------
module database 'modules/database.bicep' = {
  name: 'database'
  params: {
    serverName: '${baseName}-sql-${shortHash}'
    databaseName: '${namePrefix}${environment}db'
    location: 'northeurope'
    adminLogin: sqlAdminLogin
    adminPassword: sqlAdminPassword
    skuName: sqlSkuName
    skuTier: sqlSkuTier
    tags: tags
  }
}

// ---------------------------------------------------------------------------------------------
// Messaging: Service Bus namespace + queue (welcome emails / non-blocking writes)
// ---------------------------------------------------------------------------------------------
module messaging 'modules/messaging.bicep' = {
  name: 'messaging'
  params: {
    namespaceName: '${baseName}-sb-${shortHash}'
    location: location
    tags: tags
  }
}

// ---------------------------------------------------------------------------------------------
// Compute: Container Apps environment + API container app (autoscale on HTTP + CPU)
// ---------------------------------------------------------------------------------------------
module compute 'modules/compute.bicep' = {
  name: 'compute'
  params: {
    environmentName: '${baseName}-cae'
    containerAppName: '${baseName}-api'
    location: location
    image: containerImage
    cpu: containerCpu
    memory: containerMemory
    minReplicas: minReplicas
    maxReplicas: maxReplicas
    acaSubnetId: network.outputs.acaSubnetId
    appInsightsConnectionString: observability.outputs.appInsightsConnectionString
    identityId: identity.outputs.id
    #disable-next-line BCP318 // conditional module: only accessed when deployRedis is true
    redisHostName: deployRedis ? cache.outputs.hostName : ''
    #disable-next-line BCP318
    redisSslPort: deployRedis ? cache.outputs.sslPort : 0
    sqlServerFqdn: database.outputs.serverFqdn
    sqlDatabaseName: database.outputs.databaseName
    serviceBusNamespace: messaging.outputs.namespaceName
    tags: tags
  }
}

// ---------------------------------------------------------------------------------------------
// Edge: Azure Front Door (Standard) in front of the Container App
// ---------------------------------------------------------------------------------------------
module frontdoor 'modules/frontdoor.bicep' = {
  name: 'frontdoor'
  params: {
    profileName: '${baseName}-afd-${shortHash}'
    endpointName: '${baseName}-endpoint'
    originHostName: compute.outputs.containerAppFqdn
    tags: tags
  }
}

// ---------------------------------------------------------------------------------------------
// Outputs
// ---------------------------------------------------------------------------------------------
output resourceGroupName string = resourceGroup().name
output frontDoorEndpointHostName string = frontdoor.outputs.endpointHostName
output containerAppFqdn string = compute.outputs.containerAppFqdn
output sqlServerFqdn string = database.outputs.serverFqdn
output sqlDatabaseName string = database.outputs.databaseName
#disable-next-line BCP318 // conditional module: only accessed when deployRedis is true
output redisHostName string = deployRedis ? cache.outputs.hostName : ''
output appInsightsName string = observability.outputs.appInsightsName
output managedIdentityClientId string = identity.outputs.clientId
output serviceBusNamespace string = messaging.outputs.namespaceName
