output "ou_ids" {
  description = "OU IDs by key: security, infrastructure, workloads, workloads_prod, workloads_nonprod, sandbox, policy_staging, exceptions, transitional, suspended."
  value       = local.ou_ids
}

output "account_ids" {
  description = "Platform account IDs by name."
  value       = local.account_ids
}

output "delegated_admins" {
  description = "Service principal to delegated admin account name."
  value       = local.delegated_admins
}

output "ou_arns" {
  description = "OU ARNs by key (Security excluded; it's registered by the landing zone)."
  value       = local.ou_arns
}
