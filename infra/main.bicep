// Azure Bicep template for cloud application deployment
// Infrastructure as Code for Azure resources

param location string = resourceGroup().location
param environment string = 'production'
param appName string = 'cloud-deployment-app'
param projectName string = 'cloud-app'
param containerPort int = 5000
param containerImage string = 'cloud-app:latest'

// Tags for all resources
param tags object = {
  environment: environment
  project: projectName
  managedBy: 'Bicep'
  createdDate: utcNow('u')
}

// Storage Account
resource storageAccount 'Microsoft.Storage/storageAccounts@2021-06-01' = {
  name: replace('${projectName}storage', '-', '')
  location: location
  kind: 'StorageV2'
  sku: {
    name: 'Standard_LRS'
  }
  properties: {
    accessTier: 'Hot'
    minimumTlsVersion: 'TLS1_2'
    supportsHttpsTrafficOnly: true
  }
  tags: tags
}

// Blob Container for static assets
resource blobContainer 'Microsoft.Storage/storageAccounts/blobServices/containers@2021-06-01' = {
  name: '${storageAccount.name}/default/static'
  properties: {
    publicAccess: 'None'
  }
}

// App Service Plan
resource appServicePlan 'Microsoft.Web/serverfarms@2021-02-01' = {
  name: '${projectName}-plan'
  location: location
  sku: {
    name: 'B1'
    tier: 'Basic'
    capacity: 1
  }
  kind: 'linux'
  properties: {
    reserved: true
  }
  tags: tags
}

// App Service (Web App)
resource appService 'Microsoft.Web/sites@2021-02-01' = {
  name: appName
  location: location
  kind: 'app,linux,container'
  identity: {
    type: 'SystemAssigned'
  }
  properties: {
    serverFarmId: appServicePlan.id
    siteConfig: {
      alwaysOn: true
      http20Enabled: true
      minTlsVersion: '1.2'
      linuxFxVersion: 'NODE|18-lts'
      appSettings: [
        {
          name: 'NODE_ENV'
          value: environment
        }
        {
          name: 'PORT'
          value: string(containerPort)
        }
        {
          name: 'WEBSITES_CONTAINER_START_TIME_LIMIT'
          value: '230'
        }
        {
          name: 'DOCKER_REGISTRY_SERVER_URL'
          value: 'https://index.docker.io'
        }
      ]
      connectionStrings: [
        {
          name: 'DefaultConnection'
          connectionString: 'Server=${postgresServer.properties.fullyQualifiedDomainName};Database=${postgresDatabase.name};User Id=${postgresPassword};Password=${postgresAdminPassword};'
          type: 'PostgreSQL'
        }
      ]
      healthCheckPath: '/api/health'
    }
    httpsOnly: true
  }
  tags: tags
}

// App Insights for monitoring
resource appInsights 'Microsoft.Insights/components@2020-02-02' = {
  name: '${appName}-insights'
  location: location
  kind: 'web'
  properties: {
    Application_Type: 'web'
    RetentionInDays: 30
    WorkspaceResourceId: logAnalytics.id
  }
  tags: tags
}

// Log Analytics Workspace
resource logAnalytics 'Microsoft.OperationalInsights/workspaces@2021-06-01' = {
  name: '${projectName}-logs'
  location: location
  properties: {
    sku: {
      name: 'PerGB2018'
    }
    retentionInDays: 7
  }
  tags: tags
}

// Key Vault for secrets management
resource keyVault 'Microsoft.KeyVault/vaults@2021-06-01-preview' = {
  name: replace('${projectName}-kv', '-', '')
  location: location
  properties: {
    tenantId: subscription().tenantId
    sku: {
      family: 'A'
      name: 'standard'
    }
    accessPolicies: [
      {
        tenantId: subscription().tenantId
        objectId: appService.identity.principalId
        permissions: {
          secrets: [
            'get'
            'list'
          ]
          certificates: [
            'get'
          ]
        }
      }
    ]
    enableSoftDelete: true
    softDeleteRetentionInDays: 7
  }
  tags: tags
}

// PostgreSQL Server (simple definition)
resource postgresServer 'Microsoft.DBforPostgreSQL/servers@2017-12-01' = {
  name: '${projectName}-db-${uniqueString(resourceGroup().id)}'
  location: location
  sku: {
    name: 'B_Gen5_1'
    tier: 'Basic'
    capacity: 1
    family: 'Gen5'
  }
  properties: {
    createMode: 'Default'
    version: '11'
    administratorLogin: 'dbadmin'
    administratorLoginPassword: postgresAdminPassword
    storageProfile: {
      storageMB: 51200
      backupRetentionDays: 7
      geoRedundantBackup: 'Disabled'
    }
    sslEnforcement: 'ENABLED'
  }
  tags: tags
}

// PostgreSQL Database
resource postgresDatabase 'Microsoft.DBforPostgreSQL/servers/databases@2017-12-01' = {
  name: '${postgresServer.name}/cloud_app_prod'
  properties: {
    charset: 'UTF8'
    collation: 'en_US.utf8'
  }
}

// CDN for static content
resource cdnProfile 'Microsoft.Cdn/profiles@2021-06-01' = {
  name: '${projectName}-cdn'
  location: location
  sku: {
    name: 'Standard_Microsoft'
  }
  tags: tags
}

// CDN Endpoint
resource cdnEndpoint 'Microsoft.Cdn/profiles/endpoints@2021-06-01' = {
  name: '${cdnProfile.name}/${projectName}-endpoint'
  location: location
  properties: {
    originHostHeader: '${storageAccount.name}.blob.core.windows.net'
    origins: [
      {
        name: 'storage'
        properties: {
          hostName: '${storageAccount.name}.blob.core.windows.net'
        }
      }
    ]
    isCompressionEnabled: true
    queryStringCachingBehavior: 'IgnoreQueryString'
    contentTypesToCompress: [
      'text/plain'
      'text/html'
      'text/xml'
      'text/css'
      'text/javascript'
      'application/x-javascript'
      'application/javascript'
      'application/json'
    ]
  }
}

// Container Registry (ACR)
resource containerRegistry 'Microsoft.ContainerRegistry/registries@2021-09-01' = {
  name: replace('${projectName}acr', '-', '')
  location: location
  sku: {
    name: 'Basic'
  }
  properties: {
    adminUserEnabled: true
    publicNetworkAccess: 'Enabled'
  }
  tags: tags
}

// Variables
var postgresAdminPassword = 'P@ssw0rd123!'
var postgresPassword = 'dbuser'

// Outputs
output appServiceUrl string = 'https://${appService.properties.defaultHostName}'
output storageAccountName string = storageAccount.name
output cdnEndpointUrl string = cdnEndpoint.properties.hostName
output containerRegistryName string = containerRegistry.name
output keyVaultName string = keyVault.name
output appInsightsKey string = appInsights.properties.InstrumentationKey
