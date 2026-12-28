// Cheap baseline (10k users). Never put the SQL password in this file -
// it is read from the SQL_ADMIN_PASSWORD environment variable at deploy time.
using '../main.bicep'

param environment = 'dev'
param namePrefix = 'viral'
param containerImage = 'mcr.microsoft.com/azuredocs/containerapps-helloworld:latest'
param containerCpu = '0.25'
param containerMemory = '0.5Gi'
param minReplicas = 0
param maxReplicas = 3
param redisSkuName = 'Basic'
param redisCapacity = 0
param sqlSkuName = 'Basic'
param sqlSkuTier = 'Basic'
param sqlAdminLogin = 'viraladmin'
param sqlAdminPassword = readEnvironmentVariable('SQL_ADMIN_PASSWORD')
