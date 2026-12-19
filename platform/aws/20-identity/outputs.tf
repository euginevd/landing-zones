output "identity_center_instance_arn" {
  description = "IAM Identity Center instance."
  value       = local.instance_arn
}

output "identity_store_id" {
  description = "Identity store ID, for vending's group lookups."
  value       = local.identity_store_id
}

output "permission_set_arns" {
  description = "Permission set ARNs by name. Vending assigns lz-readonly to team groups."
  value       = { for k, p in aws_ssoadmin_permission_set.this : k => p.arn }
}

output "break_glass_role_name" {
  description = "Break-glass role name, exempted by the GR-05 SCP."
  value       = module.break_glass.role_name
}
