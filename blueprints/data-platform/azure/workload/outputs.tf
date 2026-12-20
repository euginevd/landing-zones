output "state_backend" {
  description = "The team's own state backend."
  value       = module.base.state_backend
}

output "backup" {
  description = "Backup vault protections and tag policies."
  value       = module.base.backup
}

output "repo" {
  description = "Team repo and the Actions variables for this environment."
  value       = module.base.repo
}

output "dr" {
  description = "DR pattern and targets for this workload's tier."
  value       = module.base.dr
}

output "lake" {
  description = "The data lake: account, zones, and how it is protected."
  value = {
    account       = azurerm_storage_account.lake.name
    zones         = sort([for c in azurerm_storage_container.zone : c.name])
    hns           = azurerm_storage_account.lake.is_hns_enabled
    replication   = azurerm_storage_account.lake.account_replication_type
    public_access = azurerm_storage_account.lake.public_network_access
    shared_keys   = azurerm_storage_account.lake.shared_access_key_enabled
    cmk           = length(azurerm_storage_account.lake.customer_managed_key) == 1
    endpoints     = module.base.private_endpoints
  }
}
