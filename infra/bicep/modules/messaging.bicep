param namespaceName string
param location string
@allowed(['Basic', 'Standard', 'Premium'])
param skuName string = 'Basic'
param queueName string = 'signup-emails'
param tags object

resource serviceBusNamespace 'Microsoft.ServiceBus/namespaces@2024-01-01' = {
  name: namespaceName
  location: location
  tags: tags
  sku: {
    name: skuName
    tier: skuName
  }
}

resource queue 'Microsoft.ServiceBus/namespaces/queues@2024-01-01' = {
  parent: serviceBusNamespace
  name: queueName
  properties: {
    maxDeliveryCount: 10
    lockDuration: 'PT30S'
  }
}

output namespaceName string = serviceBusNamespace.name
output queueName string = queue.name
output queueId string = queue.id
