output "recovery_vault_id" {
  description = "Recovery Services vault ID."
  value       = azurerm_recovery_services_vault.this.id
}

output "backup_vault_id" {
  description = "Data Protection backup vault ID."
  value       = azurerm_data_protection_backup_vault.this.id
}

output "policy_ids" {
  description = "VM backup policy ID by tier, for the tag-based policy assignments."
  value       = { for k, p in azurerm_backup_policy_vm.tier : k => p.id }
}

output "protection" {
  description = "Settings the tests check."
  value = {
    rsv_immutability    = azurerm_recovery_services_vault.this.immutability
    bvault_immutability = azurerm_data_protection_backup_vault.this.immutability
    soft_delete         = azurerm_data_protection_backup_vault.this.soft_delete
    cross_region        = azurerm_recovery_services_vault.this.cross_region_restore_enabled && azurerm_data_protection_backup_vault.this.cross_region_restore_enabled
    retention_days      = local.retention
    frequency           = { for k, p in azurerm_backup_policy_vm.tier : k => p.backup[0].frequency }
    resource_guard      = length(azurerm_recovery_services_vault_resource_guard_association.this) + length(azurerm_data_protection_backup_vault_resource_guard_association.this) == 2
  }
}

output "tag_policies" {
  description = "Tag-based backup assignments by tier (empty for the central vault)."
  value       = { for k, a in azurerm_subscription_policy_assignment.tier : k => jsondecode(a.parameters).inclusionTagValue.value }
}
