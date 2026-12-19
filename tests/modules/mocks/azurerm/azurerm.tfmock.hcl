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
    id = "/providers/Microsoft.Management/managementGroups/bank/providers/Microsoft.Authorization/policyDefinitions/mock"
  }
}

mock_resource "azurerm_management_group_policy_set_definition" {
  defaults = {
    id = "/providers/Microsoft.Management/managementGroups/bank/providers/Microsoft.Authorization/policySetDefinitions/mock"
  }
}

mock_resource "azurerm_management_group_policy_definition" {
  defaults = {
    id = "/providers/Microsoft.Management/managementGroups/bank/providers/Microsoft.Authorization/policyDefinitions/mock"
  }
}

mock_resource "azurerm_management_group_policy_assignment" {
  defaults = {
    id       = "/providers/Microsoft.Management/managementGroups/bank/providers/Microsoft.Authorization/policyAssignments/mock"
  }
}

mock_resource "azurerm_management_group" {
  defaults = {
    id = "/providers/Microsoft.Management/managementGroups/bank"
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
    value = "mock-not-a-secret"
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
    id = "/providers/Microsoft.Management/managementGroups/bank/providers/Microsoft.Authorization/roleAssignments/00000000-0000-0000-0000-0000000000f1"
  }
}
