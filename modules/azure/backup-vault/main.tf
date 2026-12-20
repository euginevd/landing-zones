# Azure Backup for managed services (docs/spec/azure.md section 8): locked immutability, soft delete always on, cross-region restore.
resource "azurerm_recovery_services_vault" "this" {
  name                          = "rsv-${var.name}"
  resource_group_name           = var.resource_group_name
  location                      = var.location
  sku                           = "Standard"
  storage_mode_type             = "GeoRedundant"
  cross_region_restore_enabled  = true
  immutability                  = "Locked"
  public_network_access_enabled = false
  tags                          = var.tags

  identity {
    type = "SystemAssigned"
  }
  monitoring {
    alerts_for_all_job_failures_enabled            = true
    alerts_for_critical_operation_failures_enabled = true
  }
}

resource "azurerm_data_protection_backup_vault" "this" {
  name                         = "bvault-${var.name}"
  resource_group_name          = var.resource_group_name
  location                     = var.location
  datastore_type               = "VaultStore"
  redundancy                   = "GeoRedundant"
  cross_region_restore_enabled = true
  immutability                 = "Locked"
  soft_delete                  = "AlwaysOn"
  retention_duration_in_days   = 14
  tags                         = var.tags
  identity {
    type = "SystemAssigned"
  }
}

locals {
  retention = { for k, t in var.tiers : k => var.central ? t.central_retention_days : t.local_retention_days }
}

# One VM policy per tier; Enhanced policies allow the hourly schedule critical workloads need.
resource "azurerm_backup_policy_vm" "tier" {
  for_each                       = var.tiers
  name                           = each.key
  resource_group_name            = var.resource_group_name
  recovery_vault_name            = azurerm_recovery_services_vault.this.name
  policy_type                    = "V2"
  timezone                       = "AUS Eastern Standard Time"
  instant_restore_retention_days = 7

  backup {
    frequency     = each.value.frequency == "hourly" ? "Hourly" : "Daily"
    time          = "02:00"
    hour_interval = each.value.frequency == "hourly" ? 4 : null
    hour_duration = each.value.frequency == "hourly" ? 24 : null
  }
  retention_daily {
    count = min(local.retention[each.key], 9999)
  }
  dynamic "retention_yearly" {
    for_each = local.retention[each.key] > 365 ? [1] : []
    content {
      count  = ceil(local.retention[each.key] / 365)
      months = ["January"]
      days   = [1]
    }
  }
}

resource "azurerm_management_lock" "vaults" {
  for_each   = { rsv = azurerm_recovery_services_vault.this.id, bvault = azurerm_data_protection_backup_vault.this.id }
  name       = "lock-${each.key}"
  scope      = each.value
  lock_level = "CanNotDelete"
  notes      = "Backups can't be deleted early (GR-14)."
}

# Multi-user authorisation: critical operations on both vaults need approval in the guard's subscription.
resource "azurerm_recovery_services_vault_resource_guard_association" "this" {
  count             = var.resource_guard_id == null ? 0 : 1
  vault_id          = azurerm_recovery_services_vault.this.id
  resource_guard_id = var.resource_guard_id
}

resource "azurerm_data_protection_backup_vault_resource_guard_association" "this" {
  count                             = var.resource_guard_id == null ? 0 : 1
  data_protection_backup_vault_id   = azurerm_data_protection_backup_vault.this.id
  data_protection_resource_guard_id = var.resource_guard_id
}
