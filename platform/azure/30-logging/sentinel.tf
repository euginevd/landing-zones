# Sentinel workspace in sec-security-tooling, for the SOC.
resource "azurerm_resource_group" "sentinel" {
  provider = azurerm.security
  name     = "rg-lz-sentinel-syd"
  location = local.location
  tags     = local.tags
}

resource "azurerm_log_analytics_workspace" "sentinel" {
  provider                        = azurerm.security
  name                            = "law-lz-sentinel-syd"
  resource_group_name             = azurerm_resource_group.sentinel.name
  location                        = local.location
  sku                             = "PerGB2018"
  retention_in_days               = var.security_retention_days
  local_authentication_enabled    = false
  allow_resource_only_permissions = false
  tags                            = local.tags
}

resource "azurerm_sentinel_log_analytics_workspace_onboarding" "this" {
  provider     = azurerm.security
  workspace_id = azurerm_log_analytics_workspace.sentinel.id
}

resource "azurerm_management_lock" "sentinel" {
  provider   = azurerm.security
  name       = "lock-law-sentinel"
  scope      = azurerm_log_analytics_workspace.sentinel.id
  lock_level = "CanNotDelete"
  notes      = "Security logs (GR-06)."
}

# Any break-glass sign-in pages the SOC (docs/spec/identity.md section 5).
resource "azurerm_sentinel_alert_rule_scheduled" "break_glass" {
  provider                   = azurerm.security
  name                       = "lz-break-glass-sign-in"
  display_name               = "Break-glass account sign-in"
  description                = "A break-glass account signed in. Confirm an incident ticket exists, then rotate its credentials."
  log_analytics_workspace_id = azurerm_sentinel_log_analytics_workspace_onboarding.this.workspace_id
  severity                   = "High"
  query_frequency            = "PT5M"
  query_period               = "PT5M"
  trigger_operator           = "GreaterThan"
  trigger_threshold          = 0
  tactics                    = ["InitialAccess", "PrivilegeEscalation"]
  techniques                 = ["T1078"]
  query                      = <<-KQL
    SigninLogs
    | where UserId in (${join(", ", [for id in data.terraform_remote_state.identity.outputs.break_glass_object_ids : "\"${id}\""])})
    | project TimeGenerated, UserPrincipalName, IPAddress, Location, ResultType, AppDisplayName
  KQL

  entity_mapping {
    entity_type = "Account"
    field_mapping {
      identifier  = "FullName"
      column_name = "UserPrincipalName"
    }
  }
}
