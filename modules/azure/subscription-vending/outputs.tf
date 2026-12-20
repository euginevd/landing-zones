output "subscription_id" {
  description = "Subscription ID."
  value       = module.sub.subscription_id
}

output "management_group" {
  description = "Where the subscription sits: Corp, Online or Decommissioned."
  value       = local.management_group
}

output "deploy_identity" {
  description = "Team deploy identity: client ID for AZURE_CLIENT_ID, and its trusted subjects."
  value = {
    client_id    = try(module.sub.umi_client_ids["deploy"], null)
    principal_id = try(module.sub.umi_principal_ids["deploy"], null)
    subjects     = [for s in values(local.subjects) : "repo:${var.github.owner}/${var.github.repository}:${s}"]
    roles        = keys(local.deploy_roles)
  }
}

output "vnet_id" {
  description = "Team VNet ID."
  value       = try(module.sub.virtual_network_resource_ids["main"], null)
}

output "lifecycle" {
  description = "Decommission state: hub connection, people's access, cancel date, whether cancel runs now and whether the VNet stays."
  value = {
    hub_connected = !local.decommissioning
    team_access   = keys(local.team_roles)
    cancel_after  = local.cancel_after
    cancelled     = local.cancel_now
    vnet_kept     = !local.cancel_now
  }
}

output "rbac_condition" {
  description = "Condition on the deploy identity's RBAC admin role."
  value       = local.rbac_condition
}
