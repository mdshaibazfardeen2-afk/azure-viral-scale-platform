param environmentName string
param containerAppName string
param location string
param image string
param cpu string
param memory string
param minReplicas int
param maxReplicas int
param acaSubnetId string
param appInsightsConnectionString string
param identityId string
param redisHostName string
param redisSslPort int
param sqlServerFqdn string
param sqlDatabaseName string
param serviceBusNamespace string
param tags object

resource environment 'Microsoft.App/managedEnvironments@2024-03-01' = {
  name: environmentName
  location: location
  tags: tags
  properties: {
    vnetConfiguration: {
      infrastructureSubnetId: acaSubnetId
      internal: false
    }
  }
}

resource containerApp 'Microsoft.App/containerApps@2024-03-01' = {
  name: containerAppName
  location: location
  tags: tags
  identity: {
    type: 'UserAssigned'
    userAssignedIdentities: {
      '${identityId}': {}
    }
  }
  properties: {
    managedEnvironmentId: environment.id
    configuration: {
      activeRevisionsMode: 'Multiple'
      ingress: {
        external: true
        targetPort: 3000
        allowInsecure: false
        transport: 'auto'
      }
    }
    template: {
      containers: [
        {
          name: 'api'
          image: image
          resources: {
            cpu: json(cpu)
            memory: memory
          }
          env: [
            {
              name: 'APPINSIGHTS_CONNECTION_STRING'
              value: appInsightsConnectionString
            }
            {
              name: 'REDIS_HOST'
              value: redisHostName
            }
            {
              name: 'REDIS_PORT'
              value: string(redisSslPort)
            }
            {
              name: 'SQL_SERVER'
              value: sqlServerFqdn
            }
            {
              name: 'SQL_DATABASE'
              value: sqlDatabaseName
            }
            {
              name: 'SERVICE_BUS_NAMESPACE'
              value: serviceBusNamespace
            }
          ]
        }
      ]
      scale: {
        minReplicas: minReplicas
        maxReplicas: maxReplicas
        // A CPU utilisation rule (custom type 'cpu') cannot scale from zero: the platform needs a
        // running replica to measure it, so it always keeps at least one replica when minReplicas is 0.
        // dev (minReplicas 0)  -> HTTP rule only (scales to zero from incoming requests)
        // prod (minReplicas>0) -> HTTP rule + CPU utilisation rule (custom type 'cpu', 70 %)
        rules: minReplicas > 0
          ? [
              {
                name: 'http-scale'
                http: {
                  metadata: {
                    concurrentRequests: '100'
                  }
                }
              }
              {
                name: 'cpu-scale'
                custom: {
                  type: 'cpu'
                  metadata: {
                    type: 'Utilization'
                    value: '70'
                  }
                }
              }
            ]
          : [
              {
                name: 'http-scale'
                http: {
                  metadata: {
                    concurrentRequests: '100'
                  }
                }
              }
            ]
      }
    }
  }
}

output containerAppId string = containerApp.id
output containerAppName string = containerApp.name
output containerAppFqdn string = containerApp.properties.configuration.ingress.fqdn
output managedEnvironmentName string = environment.name
