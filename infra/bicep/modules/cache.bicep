// Azure Managed Redis (Microsoft.Cache/redisEnterprise) - replaces Azure Cache for Redis (Basic/Standard).
// GA 19 May 2025. Needs API version 2025-04-01 or newer for the Balanced_* SKUs.
param name string
param location string
@description('Azure Managed Redis SKU: Balanced_B0 (0.5 GB, cheapest), Balanced_B1 (1 GB), Balanced_B3 (3 GB), ...')
param skuName string = 'Balanced_B0'
@description('High availability (two nodes). Leave false for dev/test only - disabling it means no SLA and data loss on failover.')
param highAvailability bool = false
param tags object

resource redis 'Microsoft.Cache/redisEnterprise@2025-04-01' = {
  name: name
  location: location
  tags: tags
  sku: {
    name: skuName
  }
  properties: {
    highAvailability: highAvailability ? 'Enabled' : 'Disabled'
    minimumTlsVersion: '1.2'
  }
}

resource database 'Microsoft.Cache/redisEnterprise/databases@2025-04-01' = {
  parent: redis
  name: 'default'
  properties: {
    clientProtocol: 'Encrypted'
    port: 10000
    // OSSCluster = Redis Cluster protocol: needs a cluster-aware client (e.g. StackExchange.Redis
    // configured for cluster, or a cluster-capable node-redis client). If your client is not
    // cluster-aware, use clusteringPolicy 'EnterpriseCluster' instead.
    clusteringPolicy: 'OSSCluster'
    // VolatileLRU only evicts keys that have an expiry set - every cache entry MUST be written
    // with a TTL (e.g. SET key value EX seconds / PX), otherwise it is never evicted.
    evictionPolicy: 'VolatileLRU'
    persistence: {
      aofEnabled: false
      rdbEnabled: false
    }
  }
}

output id string = redis.id
output hostName string = redis.properties.hostName
output sslPort int = 10000
