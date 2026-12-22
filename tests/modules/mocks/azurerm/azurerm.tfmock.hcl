# Shared mock data for the azurerm provider. Fictional IDs that pass the provider's ID parsing.
mock_data "azurerm_client_config" {
  defaults = {
    client_id       = "00000000-0000-0000-0000-00000000c11e"
    object_id       = "00000000-0000-0000-0000-0000000000a1"
    tenant_id       = "00000000-0000-0000-0000-00000000a7e0"
    subscription_id = "00000000-0000-0000-0000-000000000101"
  }
}

mock_data "azurerm_subscription" {
  defaults = {
    id              = "/subscriptions/00000000-0000-0000-0000-000000000101"
    subscription_id = "00000000-0000-0000-0000-000000000101"
    tenant_id       = "00000000-0000-0000-0000-00000000a7e0"
  }
}

mock_resource "azurerm_resource_group" {
  defaults = {
    id = "/subscriptions/00000000-0000-0000-0000-000000000101/resourceGroups/rg-mock"
  }
}

mock_resource "azurerm_user_assigned_identity" {
  defaults = {
    id           = "/subscriptions/00000000-0000-0000-0000-000000000101/resourceGroups/rg-mock/providers/Microsoft.ManagedIdentity/userAssignedIdentities/id-mock"
    principal_id = "00000000-0000-0000-0000-0000000000b1"
    client_id    = "00000000-0000-0000-0000-0000000000b2"
    tenant_id    = "00000000-0000-0000-0000-00000000a7e0"
  }
}

mock_resource "azurerm_key_vault" {
  defaults = {
    id        = "/subscriptions/00000000-0000-0000-0000-000000000101/resourceGroups/rg-mock/providers/Microsoft.KeyVault/vaults/kv-mock"
    vault_uri = "https://kv-mock.vault.azure.net/"
  }
}

mock_resource "azurerm_key_vault_key" {
  defaults = {
    id                      = "https://kv-mock.vault.azure.net/keys/key-mock/00000000000000000000000000000001"
    versionless_id          = "https://kv-mock.vault.azure.net/keys/key-mock"
    resource_id             = "/subscriptions/00000000-0000-0000-0000-000000000101/resourceGroups/rg-mock/providers/Microsoft.KeyVault/vaults/kv-mock/keys/key-mock/versions/00000000000000000000000000000001"
    resource_versionless_id = "/subscriptions/00000000-0000-0000-0000-000000000101/resourceGroups/rg-mock/providers/Microsoft.KeyVault/vaults/kv-mock/keys/key-mock"
  }
}

mock_resource "azurerm_storage_account" {
  defaults = {
    id = "/subscriptions/00000000-0000-0000-0000-000000000101/resourceGroups/rg-mock/providers/Microsoft.Storage/storageAccounts/stmock"
  }
}

mock_resource "azurerm_storage_container" {
  defaults = {
    id = "/subscriptions/00000000-0000-0000-0000-000000000101/resourceGroups/rg-mock/providers/Microsoft.Storage/storageAccounts/stmock/blobServices/default/containers/mock"
  }
}

mock_resource "azurerm_log_analytics_workspace" {
  defaults = {
    id           = "/subscriptions/00000000-0000-0000-0000-000000000101/resourceGroups/rg-mock/providers/Microsoft.OperationalInsights/workspaces/log-mock"
    workspace_id = "00000000-0000-0000-0000-0000000000c1"
  }
}

mock_resource "azurerm_virtual_network" {
  defaults = {
    id = "/subscriptions/00000000-0000-0000-0000-000000000102/resourceGroups/rg-mock/providers/Microsoft.Network/virtualNetworks/vnet-mock"
  }
}

mock_resource "azurerm_subnet" {
  defaults = {
    id = "/subscriptions/00000000-0000-0000-0000-000000000102/resourceGroups/rg-mock/providers/Microsoft.Network/virtualNetworks/vnet-mock/subnets/snet-mock"
  }
}

mock_resource "azurerm_public_ip" {
  defaults = {
    id = "/subscriptions/00000000-0000-0000-0000-000000000102/resourceGroups/rg-mock/providers/Microsoft.Network/publicIPAddresses/pip-mock"
  }
}

mock_resource "azurerm_policy_definition" {
  defaults = {
    id = "/providers/Microsoft.Management/managementGroups/reef/providers/Microsoft.Authorization/policyDefinitions/mock"
  }
}

mock_resource "azurerm_management_group_policy_set_definition" {
  defaults = {
    id = "/providers/Microsoft.Management/managementGroups/reef/providers/Microsoft.Authorization/policySetDefinitions/mock"
  }
}

mock_resource "azurerm_management_group_policy_definition" {
  defaults = {
    id = "/providers/Microsoft.Management/managementGroups/reef/providers/Microsoft.Authorization/policyDefinitions/mock"
  }
}

mock_resource "azurerm_management_group_policy_assignment" {
  defaults = {
    id = "/providers/Microsoft.Management/managementGroups/reef/providers/Microsoft.Authorization/policyAssignments/mock"
  }
}

mock_resource "azurerm_management_group" {
  defaults = {
    id = "/providers/Microsoft.Management/managementGroups/reef"
  }
}

mock_resource "azurerm_monitor_action_group" {
  defaults = {
    id = "/subscriptions/00000000-0000-0000-0000-000000000101/resourceGroups/rg-mock/providers/Microsoft.Insights/actionGroups/ag-mock"
  }
}

mock_resource "azurerm_data_protection_backup_vault" {
  defaults = {
    id = "/subscriptions/00000000-0000-0000-0000-000000000101/resourceGroups/rg-mock/providers/Microsoft.DataProtection/backupVaults/bvault-mock"
  }
}

mock_resource "azurerm_recovery_services_vault" {
  defaults = {
    id = "/subscriptions/00000000-0000-0000-0000-000000000101/resourceGroups/rg-mock/providers/Microsoft.RecoveryServices/vaults/rsv-mock"
  }
}

mock_data "azurerm_key_vault_secret" {
  defaults = {
    value = "bW9jay1ub3QtYS1zZWNyZXQ="
  }
}

mock_resource "azurerm_network_security_group" {
  defaults = {
    id = "/subscriptions/00000000-0000-0000-0000-000000000103/resourceGroups/rg-mock/providers/Microsoft.Network/networkSecurityGroups/nsg-mock"
  }
}

mock_resource "azurerm_active_directory_domain_service" {
  defaults = {
    id = "/subscriptions/00000000-0000-0000-0000-000000000103/resourceGroups/rg-mock/providers/Microsoft.AAD/domainServices/aadds-mock/initialReplicaSetId/00000000-0000-0000-0000-0000000000d1"
  }
}

mock_resource "azurerm_role_assignment" {
  defaults = {
    id = "/providers/Microsoft.Management/managementGroups/reef/providers/Microsoft.Authorization/roleAssignments/00000000-0000-0000-0000-0000000000f1"
  }
}

mock_resource "azurerm_virtual_wan" {
  defaults = {
    id = "/subscriptions/00000000-0000-0000-0000-000000000102/resourceGroups/rg-mock/providers/Microsoft.Network/virtualWans/vwan-mock"
  }
}

mock_resource "azurerm_virtual_hub" {
  defaults = {
    id = "/subscriptions/00000000-0000-0000-0000-000000000102/resourceGroups/rg-mock/providers/Microsoft.Network/virtualHubs/vhub-mock"
  }
}

mock_resource "azurerm_network_ddos_protection_plan" {
  defaults = {
    id = "/subscriptions/00000000-0000-0000-0000-000000000102/resourceGroups/rg-mock/providers/Microsoft.Network/ddosProtectionPlans/ddos-mock"
  }
}

mock_resource "azurerm_private_dns_zone" {
  defaults = {
    id = "/subscriptions/00000000-0000-0000-0000-000000000102/resourceGroups/rg-mock/providers/Microsoft.Network/privateDnsZones/mock.internal"
  }
}

mock_resource "azurerm_network_manager" {
  defaults = {
    id = "/subscriptions/00000000-0000-0000-0000-000000000102/resourceGroups/rg-mock/providers/Microsoft.Network/networkManagers/avnm-mock"
  }
}

mock_resource "azurerm_network_manager_network_group" {
  defaults = {
    id = "/subscriptions/00000000-0000-0000-0000-000000000102/resourceGroups/rg-mock/providers/Microsoft.Network/networkManagers/avnm-mock/networkGroups/ng-mock"
  }
}

mock_resource "azurerm_network_manager_security_admin_configuration" {
  defaults = {
    id = "/subscriptions/00000000-0000-0000-0000-000000000102/resourceGroups/rg-mock/providers/Microsoft.Network/networkManagers/avnm-mock/securityAdminConfigurations/sac-mock"
  }
}

mock_resource "azurerm_network_manager_admin_rule_collection" {
  defaults = {
    id = "/subscriptions/00000000-0000-0000-0000-000000000102/resourceGroups/rg-mock/providers/Microsoft.Network/networkManagers/avnm-mock/securityAdminConfigurations/sac-mock/ruleCollections/arc-mock"
  }
}

mock_resource "azurerm_network_manager_ipam_pool" {
  defaults = {
    id = "/subscriptions/00000000-0000-0000-0000-000000000102/resourceGroups/rg-mock/providers/Microsoft.Network/networkManagers/avnm-mock/ipamPools/pool-mock"
  }
}

mock_resource "azurerm_firewall_policy" {
  defaults = {
    id = "/subscriptions/00000000-0000-0000-0000-000000000102/resourceGroups/rg-mock/providers/Microsoft.Network/firewallPolicies/afwp-mock"
  }
}

mock_resource "azurerm_firewall" {
  defaults = {
    id = "/subscriptions/00000000-0000-0000-0000-000000000102/resourceGroups/rg-mock/providers/Microsoft.Network/azureFirewalls/afw-mock"
  }
}

mock_resource "azurerm_express_route_port" {
  defaults = {
    id = "/subscriptions/00000000-0000-0000-0000-000000000102/resourceGroups/rg-mock/providers/Microsoft.Network/expressRoutePorts/erport-mock"
  }
}

mock_resource "azurerm_express_route_circuit" {
  defaults = {
    id = "/subscriptions/00000000-0000-0000-0000-000000000102/resourceGroups/rg-mock/providers/Microsoft.Network/expressRouteCircuits/erc-mock"
  }
}

mock_resource "azurerm_express_route_circuit_peering" {
  defaults = {
    id = "/subscriptions/00000000-0000-0000-0000-000000000102/resourceGroups/rg-mock/providers/Microsoft.Network/expressRouteCircuits/erc-mock/peerings/AzurePrivatePeering"
  }
}

mock_resource "azurerm_express_route_gateway" {
  defaults = {
    id = "/subscriptions/00000000-0000-0000-0000-000000000102/resourceGroups/rg-mock/providers/Microsoft.Network/expressRouteGateways/ergw-mock"
  }
}

mock_resource "azurerm_vpn_gateway" {
  defaults = {
    id = "/subscriptions/00000000-0000-0000-0000-000000000102/resourceGroups/rg-mock/providers/Microsoft.Network/vpnGateways/vpngw-mock"
  }
}

mock_resource "azurerm_vpn_site" {
  defaults = {
    id = "/subscriptions/00000000-0000-0000-0000-000000000102/resourceGroups/rg-mock/providers/Microsoft.Network/vpnSites/vst-mock"
  }
}

mock_resource "azurerm_private_dns_resolver" {
  defaults = {
    id = "/subscriptions/00000000-0000-0000-0000-000000000102/resourceGroups/rg-mock/providers/Microsoft.Network/dnsResolvers/dnspr-mock"
  }
}

mock_resource "azurerm_private_dns_resolver_outbound_endpoint" {
  defaults = {
    id = "/subscriptions/00000000-0000-0000-0000-000000000102/resourceGroups/rg-mock/providers/Microsoft.Network/dnsResolvers/dnspr-mock/outboundEndpoints/out-mock"
  }
}

mock_resource "azurerm_private_dns_resolver_dns_forwarding_ruleset" {
  defaults = {
    id = "/subscriptions/00000000-0000-0000-0000-000000000102/resourceGroups/rg-mock/providers/Microsoft.Network/dnsForwardingRulesets/rs-mock"
  }
}

mock_resource "azurerm_palo_alto_virtual_network_appliance" {
  defaults = {
    id = "/subscriptions/00000000-0000-0000-0000-000000000102/resourceGroups/rg-mock/providers/Microsoft.Network/networkVirtualAppliances/nva-mock"
  }
}

mock_resource "azurerm_palo_alto_next_generation_firewall_virtual_hub_panorama" {
  defaults = {
    id = "/subscriptions/00000000-0000-0000-0000-000000000102/resourceGroups/rg-mock/providers/PaloAltoNetworks.Cloudngfw/firewalls/ngfw-mock"
  }
}

mock_resource "azurerm_cdn_frontdoor_profile" {
  defaults = {
    id = "/subscriptions/00000000-0000-0000-0000-000000000102/resourceGroups/rg-mock/providers/Microsoft.Cdn/profiles/afd-mock"
  }
}

mock_resource "azurerm_cdn_frontdoor_firewall_policy" {
  defaults = {
    id = "/subscriptions/00000000-0000-0000-0000-000000000102/resourceGroups/rg-mock/providers/Microsoft.Network/frontDoorWebApplicationFirewallPolicies/wafmock"
  }
}

mock_resource "azurerm_cdn_frontdoor_endpoint" {
  defaults = {
    id = "/subscriptions/00000000-0000-0000-0000-000000000102/resourceGroups/rg-mock/providers/Microsoft.Cdn/profiles/afd-mock/afdEndpoints/ep-mock"
  }
}

mock_resource "azurerm_backup_policy_vm" {
  defaults = {
    id = "/subscriptions/00000000-0000-0000-0000-000000000101/resourceGroups/rg-mock/providers/Microsoft.RecoveryServices/vaults/rsv-mock/backupPolicies/mock"
  }
}

mock_resource "azurerm_subscription_policy_assignment" {
  defaults = {
    id = "/subscriptions/00000000-0000-0000-0000-000000000201/providers/Microsoft.Authorization/policyAssignments/mock"
  }
}

mock_data "azurerm_user_assigned_identity" {
  defaults = {
    id           = "/subscriptions/00000000-0000-0000-0000-000000000201/resourceGroups/rg-mock/providers/Microsoft.ManagedIdentity/userAssignedIdentities/id-mock"
    principal_id = "00000000-0000-0000-0000-0000000002e1"
    client_id    = "00000000-0000-0000-0000-0000000002c1"
  }
}

mock_resource "azurerm_cognitive_account" {
  defaults = {
    id       = "/subscriptions/00000000-0000-0000-0000-000000000106/resourceGroups/rg-mock/providers/Microsoft.CognitiveServices/accounts/ais-mock"
    endpoint = "https://ais-mock.cognitiveservices.azure.com/"
  }
}

mock_resource "azurerm_cognitive_account_rai_policy" {
  defaults = {
    id = "/subscriptions/00000000-0000-0000-0000-000000000106/resourceGroups/rg-mock/providers/Microsoft.CognitiveServices/accounts/ais-mock/raiPolicies/lz-default"
  }
}

mock_resource "azurerm_cognitive_deployment" {
  defaults = {
    id = "/subscriptions/00000000-0000-0000-0000-000000000106/resourceGroups/rg-mock/providers/Microsoft.CognitiveServices/accounts/ais-mock/deployments/dep-mock"
  }
}

mock_resource "azurerm_cognitive_account_project" {
  defaults = {
    id = "/subscriptions/00000000-0000-0000-0000-000000000201/resourceGroups/rg-mock/providers/Microsoft.CognitiveServices/accounts/ais-mock/projects/proj-mock"
  }
}

mock_resource "azurerm_api_management" {
  defaults = {
    id                   = "/subscriptions/00000000-0000-0000-0000-000000000106/resourceGroups/rg-mock/providers/Microsoft.ApiManagement/service/apim-mock"
    gateway_url          = "https://apim-mock.azure-api.net"
    private_ip_addresses = ["10.100.128.4"]
  }
}

mock_resource "azurerm_api_management_api" {
  defaults = {
    id = "/subscriptions/00000000-0000-0000-0000-000000000106/resourceGroups/rg-mock/providers/Microsoft.ApiManagement/service/apim-mock/apis/api-mock"
  }
}

mock_resource "azurerm_api_management_backend" {
  defaults = {
    id = "/subscriptions/00000000-0000-0000-0000-000000000106/resourceGroups/rg-mock/providers/Microsoft.ApiManagement/service/apim-mock/backends/be-mock"
  }
}

mock_resource "azurerm_private_endpoint" {
  defaults = {
    id = "/subscriptions/00000000-0000-0000-0000-000000000106/resourceGroups/rg-mock/providers/Microsoft.Network/privateEndpoints/pe-mock"
  }
}

mock_resource "azurerm_search_service" {
  defaults = {
    id = "/subscriptions/00000000-0000-0000-0000-000000000201/resourceGroups/rg-mock/providers/Microsoft.Search/searchServices/srch-mock"
  }
}

mock_resource "azurerm_cosmosdb_account" {
  defaults = {
    id = "/subscriptions/00000000-0000-0000-0000-000000000201/resourceGroups/rg-mock/providers/Microsoft.DocumentDB/databaseAccounts/cosmos-mock"
  }
}

mock_resource "azurerm_eventhub_namespace" {
  defaults = {
    id = "/subscriptions/00000000-0000-0000-0000-000000000101/resourceGroups/rg-mock/providers/Microsoft.EventHub/namespaces/evhns-mock"
  }
}

mock_resource "azurerm_eventhub" {
  defaults = {
    id = "/subscriptions/00000000-0000-0000-0000-000000000101/resourceGroups/rg-mock/providers/Microsoft.EventHub/namespaces/evhns-mock/eventhubs/evh-mock"
  }
}

mock_resource "azurerm_maintenance_configuration" {
  defaults = {
    id = "/subscriptions/00000000-0000-0000-0000-000000000101/resourceGroups/rg-mock/providers/Microsoft.Maintenance/maintenanceConfigurations/mc-mock"
  }
}

mock_resource "azurerm_arc_private_link_scope" {
  defaults = {
    id = "/subscriptions/00000000-0000-0000-0000-000000000101/resourceGroups/rg-mock/providers/Microsoft.HybridCompute/privateLinkScopes/pls-mock"
  }
}

mock_resource "azurerm_monitor_activity_log_alert" {
  defaults = {
    id = "/subscriptions/00000000-0000-0000-0000-000000000101/resourceGroups/rg-mock/providers/Microsoft.Insights/activityLogAlerts/alert-mock"
  }
}

mock_resource "azurerm_key_vault_managed_hardware_security_module" {
  defaults = {
    id      = "/subscriptions/00000000-0000-0000-0000-000000000104/resourceGroups/rg-mock/providers/Microsoft.KeyVault/managedHSMs/hsm-mock"
    hsm_uri = "https://hsm-mock.managedhsm.azure.net/"
  }
}

mock_resource "azurerm_service_plan" {
  defaults = {
    id = "/subscriptions/00000000-0000-0000-0000-000000000101/resourceGroups/rg-mock/providers/Microsoft.Web/serverFarms/asp-mock"
  }
}

mock_resource "azurerm_linux_web_app" {
  defaults = {
    id = "/subscriptions/00000000-0000-0000-0000-000000000101/resourceGroups/rg-mock/providers/Microsoft.Web/sites/app-mock"
  }
}
