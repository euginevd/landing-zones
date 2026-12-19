output "tenant_id" {
  description = "Entra tenant ID."
  value       = local.tenant_id
}

output "subscriptions" {
  description = "Platform subscription IDs by role, plus the billing scope used for vending."
  value       = local.subscriptions
}

output "subscription_names" {
  description = "Platform subscription display names by role."
  value       = local.subscription_names
}

output "regions" {
  description = "Azure location, three-letter code and paired region per region folder."
  value       = local.regions
}

output "management_groups" {
  description = "Management group IDs by role, live or canary."
  value       = local.management_groups
}

output "state" {
  description = "Backend settings shared by every Azure layer; append key."
  value       = local.state
}

output "state_key" {
  description = "State key prefix for platform layers."
  value       = "platform/azure"
}

output "shared_networks" {
  description = "Platform VNet ranges per region: hub, dns, identity, ai_platform, edge, management."
  value       = local.shared_networks
}

output "ip_plan" {
  description = "Azure part of the IP plan: region => { block, environments }."
  value       = module.ip_plan.plan.azure
}

output "onprem_ranges" {
  description = "On-premises ranges, for routes and firewall rules."
  value       = module.ip_plan.onprem_ranges
}

output "connectivity" {
  description = "Connectivity resource group, DNS zone resource group and DDoS plan ID."
  value       = local.connectivity
}
