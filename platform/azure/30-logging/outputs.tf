output "ops_workspace_id" {
  description = "Operations Log Analytics workspace ID, the ALZ default for logging policies."
  value       = azurerm_log_analytics_workspace.ops.id
}

output "sentinel_workspace_id" {
  description = "Sentinel workspace ID."
  value       = azurerm_log_analytics_workspace.sentinel.id
}

output "sentinel_workspace_guid" {
  description = "Sentinel workspace ID (GUID), for the sentinel input of each AWS 30-logging region."
  value       = azurerm_log_analytics_workspace.sentinel.workspace_id
}

output "archive_storage_id" {
  description = "Immutable log archive storage account ID."
  value       = azurerm_storage_account.archive.id
}

output "ama_identity_id" {
  description = "User-assigned identity for the Azure Monitor Agent."
  value       = azurerm_user_assigned_identity.ama.id
}

output "data_collection_rule_ids" {
  description = "DCR IDs for the ALZ AMA policies."
  value = {
    vm_insights     = azurerm_monitor_data_collection_rule.vm_insights.id
    change_tracking = azurerm_monitor_data_collection_rule.change_tracking.id
    defender_sql    = azurerm_monitor_data_collection_rule.defender_sql.id
  }
}

output "protection" {
  description = "Settings the tests check."
  value = {
    ops_local_auth      = azurerm_log_analytics_workspace.ops.local_authentication_enabled
    sentinel_local_auth = azurerm_log_analytics_workspace.sentinel.local_authentication_enabled
    archive_immutable   = azurerm_storage_account.archive.immutability_policy[0].state
    archive_days        = azurerm_storage_account.archive.immutability_policy[0].period_since_creation_in_days
    locks               = [azurerm_management_lock.ops.lock_level, azurerm_management_lock.sentinel.lock_level, azurerm_management_lock.archive.lock_level]
    entra_categories    = [for l in azurerm_monitor_aad_diagnostic_setting.entra.enabled_log : l.category]
    activity_targets    = keys(azurerm_monitor_diagnostic_setting.activity)
    activity_workspace  = distinct([for d in azurerm_monitor_diagnostic_setting.activity : d.log_analytics_workspace_id])
    archive_export      = azurerm_log_analytics_data_export_rule.archive.table_names
    defender_xdr        = azurerm_sentinel_data_connector_microsoft_threat_protection.defender_xdr.log_analytics_workspace_id
    aws_connectors      = { for k, c in azurerm_sentinel_data_connector_aws_s3.aws : k => { table = c.destination_table, sqs_urls = c.sqs_urls, role_arn = c.aws_role_arn, workspace = c.log_analytics_workspace_id } }
    detections          = { for k, r in azurerm_sentinel_alert_rule_scheduled.rule : k => { query = r.query, severity = r.severity, display_name = r.display_name, query_frequency = r.query_frequency, query_period = r.query_period, trigger_operator = r.trigger_operator, tactics = r.tactics, techniques = r.techniques } }
    sentinel_health     = [for l in azurerm_monitor_diagnostic_setting.sentinel_health.enabled_log : l.category]
  }
}

output "private_endpoint_targets" {
  description = "Stores and vaults that 50-network gives a private endpoint: name => resource ID and subresource."
  value = {
    st-logarch = { id = azurerm_storage_account.archive.id, subresource = "blob" }
    kv-logarch = { id = module.archive_key.key_vault_id, subresource = "vault" }
  }
}
