param name string
param location string
@allowed(['Basic', 'Standard', 'Premium'])
param skuName string = 'Basic'
param capacity int = 0
param tags object

var family = skuName == 'Premium' ? 'P' : 'C'

resource redis 'Microsoft.Cache/redis@2024-03-01' = {
  name: name
  location: location
  tags: tags
  properties: {
    sku: {
      name: skuName
      family: family
      capacity: capacity
    }
    enableNonSslPort: false
    minimumTlsVersion: '1.2'
  }
}

output id string = redis.id
output hostName string = redis.properties.hostName
output sslPort int = redis.properties.sslPort
