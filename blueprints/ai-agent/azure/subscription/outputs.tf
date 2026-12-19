output "subscription_id" {
  description = "The team's subscription."
  value       = module.subscription.subscription_id
}

output "management_group" {
  description = "Corp, Online or Decommissioned."
  value       = module.subscription.management_group
}

output "deploy_identity" {
  description = "Deploy identity client ID and trusted subjects."
  value       = module.subscription.deploy_identity
}

output "vnet_id" {
  description = "Team VNet, connected to the regional hub."
  value       = module.subscription.vnet_id
}

output "lifecycle" {
  description = "Decommission state."
  value       = module.subscription.lifecycle
}

output "readonly_group" {
  description = "The team's Entra read-only group."
  value       = module.groups.groups["readonly"]
}
