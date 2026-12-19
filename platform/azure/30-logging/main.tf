module "config" {
  source = "../../../modules/azure/platform-config"
}

module "tags" {
  source      = "../../../modules/shared/tags"
  app         = "landing-zone"
  owner       = "platform"
  cost_centre = "cc-1000"
  environment = "prod"
  data_class  = "confidential"
  criticality = "critical"
  commit      = var.commit
}

data "terraform_remote_state" "identity" {
  backend = "azurerm"
  config  = merge(module.config.state, { key = "${module.config.state_key}/20-identity.tfstate" })
}

locals {
  location = module.config.regions.sydney.location
  tags     = module.tags.tags
}

# Operations workspace in infra-management, as ALZ recommends.
resource "azurerm_resource_group" "management" {
  name     = "rg-lz-management-syd"
  location = local.location
  tags     = local.tags
}

resource "azurerm_log_analytics_workspace" "ops" {
  name                            = "law-lz-ops-syd"
  resource_group_name             = azurerm_resource_group.management.name
  location                        = local.location
  sku                             = "PerGB2018"
  retention_in_days               = var.ops_retention_days
  local_authentication_enabled    = false
  allow_resource_only_permissions = true
  tags                            = local.tags
}

# Identity the Azure Monitor Agent uses on every VM, assigned by the ALZ policies.
resource "azurerm_user_assigned_identity" "ama" {
  name                = "id-lz-ama-syd"
  resource_group_name = azurerm_resource_group.management.name
  location            = local.location
  tags                = local.tags
}

resource "azurerm_monitor_data_collection_rule" "vm_insights" {
  name                = "dcr-lz-vminsights-syd"
  resource_group_name = azurerm_resource_group.management.name
  location            = local.location
  description         = "VM insights performance and dependency data, used by the ALZ AMA policies."
  tags                = local.tags

  destinations {
    log_analytics {
      name                  = "ops"
      workspace_resource_id = azurerm_log_analytics_workspace.ops.id
    }
  }
  data_flow {
    streams      = ["Microsoft-InsightsMetrics"]
    destinations = ["ops"]
  }
  data_flow {
    streams      = ["Microsoft-ServiceMap"]
    destinations = ["ops"]
  }
  data_sources {
    performance_counter {
      name                          = "vmInsightsPerfCounters"
      streams                       = ["Microsoft-InsightsMetrics"]
      sampling_frequency_in_seconds = 60
      counter_specifiers            = ["\\VmInsights\\DetailedMetrics"]
    }
    extension {
      name           = "dependencyAgent"
      extension_name = "DependencyAgent"
      streams        = ["Microsoft-ServiceMap"]
    }
  }
}

resource "azurerm_monitor_data_collection_rule" "change_tracking" {
  name                = "dcr-lz-changetracking-syd"
  resource_group_name = azurerm_resource_group.management.name
  location            = local.location
  description         = "Change tracking and inventory, used by the ALZ AMA policies."
  tags                = local.tags

  destinations {
    log_analytics {
      name                  = "ops"
      workspace_resource_id = azurerm_log_analytics_workspace.ops.id
    }
  }
  data_flow {
    streams      = ["Microsoft-ConfigurationChange", "Microsoft-ConfigurationChangeV2", "Microsoft-ConfigurationData"]
    destinations = ["ops"]
  }
  data_sources {
    extension {
      name           = "CTDataSource-Windows"
      extension_name = "ChangeTracking-Windows"
      streams        = ["Microsoft-ConfigurationChange", "Microsoft-ConfigurationChangeV2", "Microsoft-ConfigurationData"]
    }
    extension {
      name           = "CTDataSource-Linux"
      extension_name = "ChangeTracking-Linux"
      streams        = ["Microsoft-ConfigurationChange", "Microsoft-ConfigurationChangeV2", "Microsoft-ConfigurationData"]
    }
  }
}

resource "azurerm_monitor_data_collection_rule" "defender_sql" {
  name                = "dcr-lz-defendersql-syd"
  resource_group_name = azurerm_resource_group.management.name
  location            = local.location
  description         = "Defender for SQL on machines, used by the ALZ policies."
  tags                = local.tags

  destinations {
    log_analytics {
      name                  = "ops"
      workspace_resource_id = azurerm_log_analytics_workspace.ops.id
    }
  }
  data_flow {
    streams      = ["Microsoft-DefenderForSqlAlerts", "Microsoft-DefenderForSqlLogins", "Microsoft-DefenderForSqlTelemetry", "Microsoft-DefenderForSqlScanEvents", "Microsoft-DefenderForSqlScanResults"]
    destinations = ["ops"]
  }
  data_sources {
    extension {
      name           = "MicrosoftDefenderForSQL"
      extension_name = "MicrosoftDefenderForSQL"
      streams        = ["Microsoft-DefenderForSqlAlerts", "Microsoft-DefenderForSqlLogins", "Microsoft-DefenderForSqlTelemetry", "Microsoft-DefenderForSqlScanEvents", "Microsoft-DefenderForSqlScanResults"]
      extension_json = jsonencode({ enableCollectionOfSqlQueriesForSecurityResearch = false })
    }
  }
}

resource "azurerm_management_lock" "ops" {
  name       = "lock-law-ops"
  scope      = azurerm_log_analytics_workspace.ops.id
  lock_level = "CanNotDelete"
  notes      = "Central operations logs (GR-06)."
}
