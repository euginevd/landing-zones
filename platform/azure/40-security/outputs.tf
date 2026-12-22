output "guardrail_assignments" {
  description = "Guardrail assignments: key is hierarchy/GR, with scope and enforcement."
  value       = { for k, a in azurerm_management_group_policy_assignment.guardrail : k => { scope = a.management_group_id, enforce = a.enforce } }
}

output "guardrail_sets" {
  description = "Policy references in each GR's set."
  value       = { for k, s in azurerm_management_group_policy_set_definition.guardrail : k => [for r in s.policy_definition_reference : r.reference_id] }
}

output "custom_definitions" {
  description = "Custom policy definitions and their GR IDs."
  value       = { for k, d in azurerm_policy_definition.custom : k => jsondecode(d.metadata).grId }
}

output "alz_policy_assignments" {
  description = "ALZ default policy assignment IDs."
  value       = module.alz.policy_assignment_resource_ids
}

output "alz_settings" {
  description = "Defaults and modifications passed to ALZ, for the tests."
  value = {
    defaults  = keys(local.policy_default_values)
    modify    = local.assignments_to_modify
    workspace = jsondecode(local.policy_default_values.log_analytics_workspace_id).value
    corp      = one([for g in jsondecode(file("${path.module}/../lib/reef.alz_architecture_definition.json")).management_groups : g.archetypes if g.id == "reef-corp"])
  }
}

output "app_secrets_banned" {
  description = "Credential types refused on new app registrations (GR-09)."
  value       = [for r in local.credential_bans : r.restrictionType]
}

output "central_backup" {
  description = "Central backup vault protections."
  value       = module.central_backup.protection
}

output "guardrail_set_ids" {
  description = "Policy set ID per GR, and its live stage."
  value       = { for k, s in azurerm_management_group_policy_set_definition.guardrail : k => { id = s.id, stage = var.guardrail_stages[k], scope = local.all_guardrails[k].scope } }
}

output "approved_resource_types" {
  description = "GR-11 approved resource types."
  value       = local.approved_types
}

output "operations" {
  description = "Patch rings, baseline alerts and where they go."
  value = {
    patch_rings        = sort(keys(azurerm_maintenance_configuration.ring))
    patch_scopes       = { for k, a in azurerm_management_group_policy_assignment.patch_ring : k => a.management_group_id }
    amba_architecture  = "reef-amba"
    amba_assignments   = module.amba.policy_assignment_resource_ids
    amba_action_groups = jsondecode(local.amba_defaults.amba_alz_byo_action_group).value
  }
}

output "private_endpoint_targets" {
  description = "Stores and vaults that 50-network gives a private endpoint: name => resource ID and subresource."
  value = {
    st-forensics = { id = azurerm_storage_account.forensics.id, subresource = "blob" }
    kv-forensics = { id = module.forensics_key.key_vault_id, subresource = "vault" }
    st-cost      = { id = azurerm_storage_account.cost.id, subresource = "blob" }
    kv-cost      = { id = module.cost_key.key_vault_id, subresource = "vault" }
    kv-certs     = { id = azurerm_key_vault.certs.id, subresource = "vault" }
  }
}

output "defender_export" {
  description = "Continuous export per platform subscription: its scope, sources and target workspace."
  value = { for k, r in azapi_resource.defender_export : k => {
    scope     = one(r.body.properties.scopes).scopePath
    sources   = [for s in r.body.properties.sources : s.eventSource]
    workspace = one(r.body.properties.actions).workspaceResourceId
    type      = one(r.body.properties.actions).actionType
  } }
}

output "cspm_subscriptions" {
  description = "Platform subscriptions with Defender CSPM set in code."
  value       = { for k, r in azapi_resource.cspm : k => r.body.properties.pricingTier }
}
