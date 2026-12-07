targetScope = 'resourceGroup'

@description('Azure region for the virtual network and network security groups.')
param location string = 'northcentralus'

@description('Authorized public IPv4 address for SSH, in /32 CIDR notation.')
param adminSshCidr string

resource privateNsg 'Microsoft.Network/networkSecurityGroups@2025-09-01' = {
  name: 'nsg-private'
  location: location
  tags: {
    environment: 'lab'
    owner: 'student'
    project: 'az104-lab'
  }
  properties: {
    securityRules: [
      {
        name: 'Allow-Web-To-Private-SSH'
        properties: {
          sourcePortRange: '*'
          destinationPortRange: '22'
          sourceAddressPrefix: '10.0.1.0/24'
          destinationAddressPrefix: '10.0.2.0/24'
          priority: 200
          protocol: 'TCP'
          access: 'Allow'
          direction: 'Inbound'
        }
      }
      {
        name: 'Deny-Web-To-Private'
        properties: {
          sourcePortRange: '*'
          destinationPortRange: '*'
          sourceAddressPrefix: '10.0.1.0/24'
          destinationAddressPrefix: '10.0.2.0/24'
          priority: 300
          protocol: '*'
          access: 'Deny'
          direction: 'Inbound'
        }
      }
      {
        name: 'Allow-Web-To-PostgreSQL'
        properties: {
          sourcePortRange: '*'
          destinationPortRange: '5432'
          sourceAddressPrefix: '10.0.1.4/32'
          destinationAddressPrefix: '10.0.2.4/32'
          priority: 250
          protocol: 'TCP'
          access: 'Allow'
          direction: 'Inbound'
        }
      }
    ]
  }
}

resource webNsg 'Microsoft.Network/networkSecurityGroups@2025-09-01' = {
  name: 'nsg-web'
  location: location
  tags: {
    environment: 'lab'
    owner: 'student'
    project: 'az104-lab'
  }
  properties: {
    securityRules: [
      {
        name: 'Allow-HTTP'
        properties: {
          sourcePortRange: '*'
          destinationPortRange: '80'
          sourceAddressPrefix: '*'
          destinationAddressPrefix: '*'
          priority: 200
          protocol: 'TCP'
          access: 'Allow'
          direction: 'Inbound'
        }
      }
      {
        name: 'Allow-SSH-MyIP'
        properties: {
          sourcePortRange: '*'
          destinationPortRange: '22'
          sourceAddressPrefix: adminSshCidr
          destinationAddressPrefix: '*'
          priority: 210
          protocol: 'TCP'
          access: 'Allow'
          direction: 'Inbound'
        }
      }
    ]
  }
}

resource vnet 'Microsoft.Network/virtualNetworks@2025-09-01' = {
  name: 'vnet-az104'
  location: location
  tags: {
    environment: 'lab'
    owner: 'student'
    project: 'az104-lab'
  }
  properties: {
    addressSpace: {
      addressPrefixes: [
        '10.0.0.0/16'
      ]
    }
    encryption: {
      enabled: false
      enforcement: 'AllowUnencrypted'
    }
    privateEndpointVNetPolicies: 'Disabled'
    subnets: [
      {
        name: 'default'
        properties: {
          addressPrefixes: [
            '10.0.0.0/24'
          ]
          delegations: []
          privateEndpointNetworkPolicies: 'Disabled'
          privateLinkServiceNetworkPolicies: 'Enabled'
          defaultOutboundAccess: false
        }
      }
      {
        name: 'subnet-web'
        properties: {
          addressPrefixes: [
            '10.0.1.0/24'
          ]
          networkSecurityGroup: {
            id: webNsg.id
          }
          delegations: []
          privateEndpointNetworkPolicies: 'Disabled'
          privateLinkServiceNetworkPolicies: 'Enabled'
          defaultOutboundAccess: false
        }
      }
      {
        name: 'snet-private'
        properties: {
          addressPrefixes: [
            '10.0.2.0/24'
          ]
          networkSecurityGroup: {
            id: privateNsg.id
          }
          delegations: []
          privateEndpointNetworkPolicies: 'Disabled'
          privateLinkServiceNetworkPolicies: 'Enabled'
          defaultOutboundAccess: false
        }
      }
    ]
    virtualNetworkPeerings: []
    enableDdosProtection: false
  }
}
