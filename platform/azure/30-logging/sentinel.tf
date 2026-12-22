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

# Sentinel health events (SentinelHealth table) for analytics rules, automation and data connectors.
resource "azurerm_monitor_diagnostic_setting" "sentinel_health" {
  provider                   = azurerm.security
  name                       = "lz-sentinel-health"
  target_resource_id         = "${azurerm_sentinel_log_analytics_workspace_onboarding.this.workspace_id}/providers/Microsoft.SecurityInsights/settings/SentinelHealth"
  log_analytics_workspace_id = azurerm_log_analytics_workspace.sentinel.id

  dynamic "enabled_log" {
    for_each = toset(["Analytics", "Automation", "DataConnectors"])
    content {
      category = enabled_log.value
    }
  }
}

# Detection rules as code: one YAML file per rule in detections/, checked by scripts/check-detections.py (decision 0075).
locals {
  detections_dir = "${path.module}/../../../detections"
  detection_vars = {
    break_glass_object_ids = join(", ", [for id in data.terraform_remote_state.identity.outputs.break_glass_object_ids : "\"${id}\""])
  }
  detections = {
    for f in fileset(local.detections_dir, "*.yaml") : trimsuffix(f, ".yaml") => yamldecode(templatefile("${local.detections_dir}/${f}", local.detection_vars))
    if !endswith(f, ".samples.yaml")
  }
  iso_duration     = { m = "PT%sM", h = "PT%sH", d = "P%sD" }
  trigger_operator = { gt = "GreaterThan", lt = "LessThan", eq = "Equal", ne = "NotEqual" }
}

resource "azurerm_sentinel_alert_rule_scheduled" "rule" {
  for_each                   = local.detections
  provider                   = azurerm.security
  name                       = each.key
  display_name               = each.value.name
  description                = each.value.description
  log_analytics_workspace_id = azurerm_sentinel_log_analytics_workspace_onboarding.this.workspace_id
  severity                   = each.value.severity
  query_frequency            = format(local.iso_duration[substr(each.value.queryFrequency, -1, 1)], trimsuffix(each.value.queryFrequency, substr(each.value.queryFrequency, -1, 1)))
  query_period               = format(local.iso_duration[substr(each.value.queryPeriod, -1, 1)], trimsuffix(each.value.queryPeriod, substr(each.value.queryPeriod, -1, 1)))
  trigger_operator           = local.trigger_operator[each.value.triggerOperator]
  trigger_threshold          = each.value.triggerThreshold
  tactics                    = each.value.tactics
  techniques                 = each.value.relevantTechniques
  query                      = each.value.query

  dynamic "entity_mapping" {
    for_each = try(each.value.entityMappings, [])
    content {
      entity_type = entity_mapping.value.entityType
      dynamic "field_mapping" {
        for_each = entity_mapping.value.fieldMappings
        content {
          identifier  = field_mapping.value.identifier
          column_name = field_mapping.value.columnName
        }
      }
    }
  }
}

moved {
  from = azurerm_sentinel_alert_rule_scheduled.break_glass
  to   = azurerm_sentinel_alert_rule_scheduled.rule["lz-break-glass-sign-in"]
}
