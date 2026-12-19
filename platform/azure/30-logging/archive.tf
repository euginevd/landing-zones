# Seven-year immutable copy of activity and Entra logs (docs/spec/azure.md section 4).
module "archive_key" {
  source              = "../../../modules/azure/storage-key"
  name                = "logarch"
  resource_group_name = azurerm_resource_group.management.name
  location            = local.location
  tenant_id           = module.config.tenant_id
  setup_ips           = var.setup_ips
  tags                = local.tags
}

resource "azurerm_storage_account" "archive" {
  name                              = "banklzlogarchsyd"
  resource_group_name               = azurerm_resource_group.management.name
  location                          = local.location
  account_kind                      = "StorageV2"
  account_tier                      = "Standard"
  account_replication_type          = "RAGZRS"
  min_tls_version                   = "TLS1_2"
  https_traffic_only_enabled        = true
  shared_access_key_enabled         = false
  default_to_oauth_authentication   = true
  allow_nested_items_to_be_public   = false
  cross_tenant_replication_enabled  = false
  infrastructure_encryption_enabled = true
  public_network_access             = "Disabled"
  identity {
    type         = "UserAssigned"
    identity_ids = [module.archive_key.identity_id]
  }
  customer_managed_key {
    key_vault_key_id          = module.archive_key.key_id
    user_assigned_identity_id = module.archive_key.identity_id
  }

  immutability_policy {
    state                         = "Locked"
    period_since_creation_in_days = var.archive_retention_days
    allow_protected_append_writes = true
  }
  blob_properties {
    versioning_enabled = true
    delete_retention_policy {
      days = 365
    }
    container_delete_retention_policy {
      days = 365
    }
  }
  network_rules {
    default_action = "Deny"
    bypass         = ["AzureServices"]
  }
  tags = local.tags
}

resource "azurerm_management_lock" "archive" {
  name       = "lock-log-archive"
  scope      = azurerm_storage_account.archive.id
  lock_level = "CanNotDelete"
  notes      = "Seven-year log archive (GR-06)."
}

# Entra sign-in and audit logs to Sentinel and the archive.
resource "azurerm_monitor_aad_diagnostic_setting" "entra" {
  name                       = "lz-entra-logs"
  log_analytics_workspace_id = azurerm_log_analytics_workspace.sentinel.id
  storage_account_id         = azurerm_storage_account.archive.id

  dynamic "enabled_log" {
    for_each = toset(["SignInLogs", "AuditLogs", "NonInteractiveUserSignInLogs", "ServicePrincipalSignInLogs", "ManagedIdentitySignInLogs", "ProvisioningLogs", "RiskyUsers", "UserRiskEvents", "MicrosoftGraphActivityLogs"])
    content {
      category = enabled_log.value
    }
  }
}

# Platform subscriptions' activity logs go to both workspaces and the archive now; 40-security's policy does it for every other subscription.
resource "azurerm_monitor_diagnostic_setting" "activity" {
  for_each                   = { for k, v in module.config.subscriptions : k => v if k != "billing_scope" }
  name                       = "lz-activity-logs"
  target_resource_id         = "/subscriptions/${each.value}"
  log_analytics_workspace_id = azurerm_log_analytics_workspace.ops.id
  storage_account_id         = azurerm_storage_account.archive.id

  dynamic "enabled_log" {
    for_each = toset(["Administrative", "Security", "Policy", "Alert", "ServiceHealth", "ResourceHealth", "Recommendation", "Autoscale"])
    content {
      category = enabled_log.value
    }
  }
}
