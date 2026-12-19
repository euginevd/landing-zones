output "management_group_ids" {
  description = "Live management group resource IDs by name."
  value       = module.alz.management_group_resource_ids
}

output "canary_management_group_ids" {
  description = "Canary management group resource IDs by name."
  value       = module.canary.management_group_resource_ids
}

output "hierarchy" {
  description = "Live hierarchy from the library: management group to parent."
  value       = { for m in local.live_architecture.management_groups : m.id => m.parent_id }
}

output "canary_hierarchy" {
  description = "Canary hierarchy from the library: management group to parent."
  value       = { for m in local.canary_architecture.management_groups : m.id => m.parent_id }
}

output "subscription_placement" {
  description = "Platform subscription placement."
  value       = local.placement
}

output "hierarchy_settings" {
  description = "Default management group and whether creation needs authorisation."
  value = {
    default_management_group = local.mg.decommissioned
    require_authorization    = true
  }
}
