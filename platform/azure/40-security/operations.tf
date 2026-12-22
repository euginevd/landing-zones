# Operations (docs/spec/azure.md section 12): patching, baseline alerts, the Datadog feed, cost and certificates.

resource "azurerm_resource_group" "operations" {
  name     = "rg-lz-operations-syd"
  location = var.location
  tags     = module.tags.tags
}

# Datadog reads platform logs and alerts from Event Hubs; nothing holds a Datadog key in Azure.
resource "azurerm_eventhub_namespace" "datadog" {
  name                          = "evhns-lz-datadog-syd"
  resource_group_name           = azurerm_resource_group.operations.name
  location                      = var.location
  sku                           = "Standard"
  capacity                      = 2
  local_authentication_enabled  = false
  public_network_access_enabled = false
  minimum_tls_version           = "1.2"
  tags                          = module.tags.tags
}

resource "azurerm_eventhub" "datadog" {
  for_each          = toset(["logs", "alerts"])
  name              = each.key
  namespace_id      = azurerm_eventhub_namespace.datadog.id
  partition_count   = 4
  message_retention = 7
}

resource "azurerm_role_assignment" "datadog_reader" {
  scope                = azurerm_eventhub_namespace.datadog.id
  role_definition_name = "Azure Event Hubs Data Receiver"
  principal_id         = var.datadog_principal_id
  principal_type       = "ServicePrincipal"
}

resource "azurerm_log_analytics_data_export_rule" "datadog" {
  name                    = "to-datadog"
  resource_group_name     = "rg-lz-management-syd"
  workspace_resource_id   = local.logging.ops_workspace_id
  destination_resource_id = azurerm_eventhub.datadog["logs"].id
  table_names             = var.datadog_tables
  enabled                 = true
}

resource "azurerm_monitor_action_group" "platform" {
  name                = "ag-lz-platform"
  resource_group_name = azurerm_resource_group.operations.name
  short_name          = "lzplatform"
  email_receiver {
    name                    = "platform-ops"
    email_address           = var.platform_ops_email
    use_common_alert_schema = true
  }
  event_hub_receiver {
    name                    = "datadog"
    event_hub_namespace     = azurerm_eventhub_namespace.datadog.name
    event_hub_name          = azurerm_eventhub.datadog["alerts"].name
    subscription_id         = module.config.subscriptions.management
    use_common_alert_schema = true
  }
  tags = module.tags.tags
}

# Azure Monitor Baseline Alerts by policy on the platform and landing zone groups, through the platform action group.
resource "azurerm_user_assigned_identity" "amba" {
  name                = "id-lz-amba-syd"
  resource_group_name = azurerm_resource_group.operations.name
  location            = var.location
  tags                = module.tags.tags
}

resource "azurerm_role_assignment" "amba" {
  scope                = local.mg_id.root
  role_definition_name = "Monitoring Contributor"
  principal_id         = azurerm_user_assigned_identity.amba.principal_id
  principal_type       = "ServicePrincipal"
}

locals {
  amba_defaults = {
    amba_alz_management_subscription_id            = jsonencode({ value = module.config.subscriptions.management })
    amba_alz_resource_group_name                   = jsonencode({ value = azurerm_resource_group.operations.name })
    amba_alz_resource_group_location               = jsonencode({ value = var.location })
    amba_alz_resource_group_tags                   = jsonencode({ value = module.tags.tags })
    amba_alz_user_assigned_managed_identity_name   = jsonencode({ value = azurerm_user_assigned_identity.amba.name })
    amba_alz_byo_user_assigned_managed_identity_id = jsonencode({ value = azurerm_user_assigned_identity.amba.id })
    amba_alz_byo_action_group                      = jsonencode({ value = [azurerm_monitor_action_group.platform.id] })
    amba_alz_action_group_email                    = jsonencode({ value = [var.platform_ops_email] })
    amba_alz_disable_tag_name                      = jsonencode({ value = "monitor-disable" })
    amba_alz_disable_tag_values                    = jsonencode({ value = ["true"] })
  }
}

module "amba" {
  source  = "Azure/avm-ptn-alz/azurerm"
  version = "0.24.0"

  architecture_name               = "reef-amba"
  parent_resource_id              = module.config.tenant_id
  location                        = var.location
  enable_telemetry                = var.enable_telemetry
  policy_default_values           = local.amba_defaults
  policy_assignments_dependencies = [azurerm_role_assignment.amba.id]
}

# A platform fault in the management subscription raises an alert even if AMBA is mid-rollout.
resource "azurerm_monitor_activity_log_alert" "service_health" {
  name                = "alert-lz-service-health"
  resource_group_name = azurerm_resource_group.operations.name
  location            = "global"
  scopes              = ["/subscriptions/${module.config.subscriptions.management}"]
  description         = "Service issues and planned maintenance in the group's regions."
  criteria {
    category = "ServiceHealth"
    service_health {
      events    = ["Incident", "Maintenance", "Security"]
      locations = ["Australia East", "Australia Southeast", "Southeast Asia", "Global"]
    }
  }
  action {
    action_group_id = azurerm_monitor_action_group.platform.id
  }
  tags = module.tags.tags
}

# Azure Update Manager: assessment comes from ALZ (Enable-AUM-CheckUpdates); these rings install updates on
# Azure VMs and Arc servers alike, picked by the patch-ring tag.
resource "azurerm_maintenance_configuration" "ring" {
  for_each                 = var.patch_rings
  name                     = "mc-lz-patch-${each.key}"
  resource_group_name      = azurerm_resource_group.operations.name
  location                 = var.location
  scope                    = "InGuestPatch"
  in_guest_user_patch_mode = "User"
  visibility               = "Custom"
  install_patches {
    reboot = "IfRequired"
    windows {
      classifications_to_include = ["Critical", "Security", "UpdateRollup", "Definition"]
    }
    linux {
      classifications_to_include = ["Critical", "Security"]
    }
  }
  window {
    start_date_time = each.value.start
    time_zone       = "AUS Eastern Standard Time"
    duration        = "03:55"
    recur_every     = each.value.recur
  }
  tags = module.tags.tags
}

resource "azurerm_user_assigned_identity" "patching" {
  name                = "id-lz-patching-syd"
  resource_group_name = azurerm_resource_group.operations.name
  location            = var.location
  tags                = module.tags.tags
}

resource "azurerm_role_assignment" "patching" {
  for_each             = toset(["Virtual Machine Contributor", "Azure Connected Machine Resource Administrator", "Scheduled Patching Contributor"])
  scope                = local.mg_id.root
  role_definition_name = each.key
  principal_id         = azurerm_user_assigned_identity.patching.principal_id
  principal_type       = "ServicePrincipal"
}

resource "azurerm_management_group_policy_assignment" "patch_ring" {
  for_each             = var.patch_rings
  name                 = "lz-patch-${each.key}"
  display_name         = "Patch ring ${each.key}: ${each.value.recur}"
  management_group_id  = local.mg_id.root
  policy_definition_id = "/providers/Microsoft.Authorization/policyDefinitions/ba0df93e-e4ac-479a-aac2-134bbae39a1a"
  location             = var.location
  parameters = jsonencode({
    maintenanceConfigurationResourceId = { value = azurerm_maintenance_configuration.ring[each.key].id }
    tagValues                          = { value = [{ key = "patch-ring", value = each.key }] }
    effect                             = { value = "DeployIfNotExists" }
  })
  identity {
    type         = "UserAssigned"
    identity_ids = [azurerm_user_assigned_identity.patching.id]
  }
  non_compliance_message {
    content = "Machines tagged patch-ring=${each.key} must be on the ${each.key} schedule."
  }
}

# Arc: on-premises servers connect privately and land under the same policies.
resource "azurerm_resource_group" "arc" {
  name     = "rg-lz-arc-syd"
  location = var.location
  tags     = module.tags.tags
}

resource "azurerm_arc_private_link_scope" "this" {
  name                          = "pls-lz-arc-syd"
  resource_group_name           = azurerm_resource_group.arc.name
  location                      = var.location
  public_network_access_enabled = false
  tags                          = module.tags.tags
}

resource "azurerm_role_assignment" "arc_onboarding" {
  scope                = azurerm_resource_group.arc.id
  role_definition_name = "Azure Connected Machine Onboarding"
  principal_id         = var.arc_onboarding_group_id
  principal_type       = "Group"
}

# Cost: daily FOCUS-style exports for the whole enrolment, and a budget per cost centre on the cost-centre tag.
module "cost_key" {
  source              = "../../../modules/azure/storage-key"
  name                = "cost"
  resource_group_name = azurerm_resource_group.operations.name
  location            = var.location
  tenant_id           = module.config.tenant_id
  setup_ips           = var.setup_ips
  tags                = module.tags.tags
}

resource "azurerm_storage_account" "cost" {
  name                            = "reeflzcostsyd"
  resource_group_name             = azurerm_resource_group.operations.name
  location                        = var.location
  account_tier                    = "Standard"
  account_replication_type        = "ZRS"
  min_tls_version                 = "TLS1_2"
  shared_access_key_enabled       = false
  allow_nested_items_to_be_public = false
  public_network_access           = "Disabled"
  identity {
    type         = "UserAssigned"
    identity_ids = [module.cost_key.identity_id]
  }
  customer_managed_key {
    key_vault_key_id          = module.cost_key.key_id
    user_assigned_identity_id = module.cost_key.identity_id
  }
  network_rules {
    default_action = "Deny"
    bypass         = ["AzureServices"]
  }
  blob_properties {
    delete_retention_policy {
      days = 30
    }
  }
  tags = module.tags.tags
}

resource "azurerm_storage_container" "cost" {
  name               = "exports"
  storage_account_id = azurerm_storage_account.cost.id
}

resource "azurerm_billing_account_cost_management_export" "this" {
  for_each                     = toset(["ActualCost", "AmortizedCost"])
  name                         = "lz-${lower(each.key)}-daily"
  billing_account_id           = split("/", module.config.subscriptions.billing_scope)[4]
  recurrence_type              = "Daily"
  recurrence_period_start_date = "2027-01-01T00:00:00Z"
  recurrence_period_end_date   = "2032-01-01T00:00:00Z"
  file_format                  = "Csv"
  export_data_storage_location {
    container_id     = azurerm_storage_container.cost.id
    root_folder_path = lower(each.key)
  }
  export_data_options {
    type       = each.key
    time_frame = "MonthToDate"
  }
}

resource "azurerm_consumption_budget_management_group" "cost_centre" {
  for_each            = var.cost_centre_budgets
  name                = "budget-${each.key}"
  management_group_id = local.mg_id.root
  amount              = each.value.monthly
  time_grain          = "Monthly"
  time_period {
    start_date = "2027-01-01T00:00:00Z"
  }
  filter {
    tag {
      name   = "cost-centre"
      values = [each.key]
    }
  }
  dynamic "notification" {
    for_each = { actual-80 = [80, "Actual"], actual-100 = [100, "Actual"], forecast-100 = [100, "Forecasted"] }
    content {
      threshold      = notification.value[0]
      threshold_type = notification.value[1]
      operator       = "GreaterThan"
      contact_emails = each.value.contacts
    }
  }
}

# Certificates live in Key Vault; Venafi discovers them for the cross-cloud inventory, read-only.
resource "azurerm_key_vault" "certs" {
  name                          = "kv-lz-certs-syd"
  resource_group_name           = azurerm_resource_group.operations.name
  location                      = var.location
  tenant_id                     = module.config.tenant_id
  sku_name                      = "premium"
  rbac_authorization_enabled    = true
  purge_protection_enabled      = true
  soft_delete_retention_days    = 90
  public_network_access_enabled = false
  network_acls {
    default_action = "Deny"
    bypass         = "AzureServices"
  }
  tags = module.tags.tags
}

resource "azurerm_role_assignment" "venafi" {
  for_each             = toset(["Key Vault Reader", "Key Vault Certificate User"])
  scope                = local.mg_id.root
  role_definition_name = each.key
  principal_id         = var.venafi_principal_id
  principal_type       = "ServicePrincipal"
}
