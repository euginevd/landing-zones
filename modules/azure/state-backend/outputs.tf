output "storage_account_id" {
  description = "State storage account ID."
  value       = azurerm_storage_account.this.id
}

output "key_vault_id" {
  description = "Vault holding the state key."
  value       = azurerm_key_vault.this.id
}

output "container_id" {
  description = "State container ID, the scope for pipeline data roles."
  value       = azurerm_storage_container.state.id
}

output "resource_group_id" {
  description = "State resource group ID."
  value       = azurerm_resource_group.this.id
}

output "backend_config" {
  description = "azurerm backend settings; add key per folder. Locking uses blob leases."
  value = {
    resource_group_name  = azurerm_resource_group.this.name
    storage_account_name = azurerm_storage_account.this.name
    container_name       = azurerm_storage_container.state.name
    use_azuread_auth     = true
    use_oidc             = true
  }
}

output "protection" {
  description = "Settings the tests check."
  value = {
    versioning     = azurerm_storage_account.this.blob_properties[0].versioning_enabled
    soft_delete    = azurerm_storage_account.this.blob_properties[0].delete_retention_policy[0].days
    shared_key     = azurerm_storage_account.this.shared_access_key_enabled
    cmk            = length(azurerm_storage_account.this.customer_managed_key) == 1
    min_tls        = azurerm_storage_account.this.min_tls_version
    purge_protect  = azurerm_key_vault.this.purge_protection_enabled
    delete_locked  = azurerm_management_lock.state.lock_level == "CanNotDelete"
    public_network = azurerm_storage_account.this.public_network_access
  }
}
