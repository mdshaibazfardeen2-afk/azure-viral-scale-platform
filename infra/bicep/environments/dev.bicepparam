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
// Azure Managed Redis is OFF by default in dev (deployRedis = false) - the starter API does not use Redis.
// When the app needs a cache, set deployRedis = true: Balanced_B0 is the smallest/cheapest SKU (0.5 GB),
// no HA (dev/test only), ~$13/month.
param deployRedis = false
param redisSkuName = 'Balanced_B0'
param redisHighAvailability = false
param sqlSkuName = 'Basic'
param sqlSkuTier = 'Basic'
param sqlAdminLogin = 'viraladmin'
param sqlAdminPassword = readEnvironmentVariable('SQL_ADMIN_PASSWORD')
