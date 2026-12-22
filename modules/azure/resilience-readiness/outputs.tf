output "enabled" {
  description = "True when the tier is checked: critical and important."
  value       = local.enabled
}

output "service_group" {
  description = "Service group the subscription joins, its zonal goal, and the subscription it holds (null for lower tiers)."
  value = local.enabled ? {
    id           = local.service_group_id
    parent       = azapi_resource.service_group[0].body.properties.parent.resourceId
    member       = azapi_resource.member[0].parent_id
    member_of    = azapi_resource.member[0].body.properties.sourceId
    goal_parent  = azapi_resource.goal[0].parent_id
    zonal_goal   = azapi_resource.goal[0].body.properties.requireZonalResiliency
    goal_api     = azapi_resource.goal[0].type
    service_tier = var.tier
  } : null
}

output "zone_resilience_audit" {
  description = "Policy assignment that audits zone resilience in the subscription (null for lower tiers)."
  value = local.enabled ? {
    policy = azurerm_subscription_policy_assignment.zone_resilient[0].policy_definition_id
    scope  = azurerm_subscription_policy_assignment.zone_resilient[0].subscription_id
  } : null
}
