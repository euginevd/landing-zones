output "placement" {
  description = "Where each brownfield subscription sits."
  value       = { for k, a in azurerm_management_group_subscription_association.brownfield : k => a.management_group_id }
}

output "blockers" {
  description = "What each subscription still has to fix."
  value       = local.failures
}

output "transitional_audits" {
  description = "Guardrails assigned in DoNotEnforce on Transitional."
  value       = merge({ for k, a in azurerm_management_group_policy_assignment.audit : k => a.enforce }, { for k, a in azurerm_management_group_policy_assignment.audit_landing_zone : k => a.enforce })
}
