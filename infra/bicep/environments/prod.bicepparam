// Viral-ready sizing. Deploy to a separate resource group (rg-viral-prod).
using '../main.bicep'

param environment = 'prod'
param namePrefix = 'viral'
param containerImage = 'mcr.microsoft.com/azuredocs/containerapps-helloworld:latest'
param containerCpu = '0.5'
param containerMemory = '1Gi'
param minReplicas = 2
param maxReplicas = 30
// Azure Managed Redis: Balanced_B1 (1 GB) with high availability (two nodes).
param deployRedis = true
param redisSkuName = 'Balanced_B1'
param redisHighAvailability = true
param sqlSkuName = 'GP_Gen5_2'
param sqlSkuTier = 'GeneralPurpose'
param sqlAdminLogin = 'viraladmin'
param sqlAdminPassword = readEnvironmentVariable('SQL_ADMIN_PASSWORD')
