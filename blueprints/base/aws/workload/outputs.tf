output "deploy_role_arn" {
  description = "Deploy role the team's repo assumes (account-level folders only)."
  value       = var.account_level ? module.baseline[0].deploy_role_arn : null
}

output "backup_vault" {
  description = "Local backup vault in this region."
  value       = aws_backup_vault.local.name
}

output "repo_files" {
  description = "Starter files written to the team repo (owning folder only)."
  value       = var.account_level ? module.repo[0].files : []
}

output "repo" {
  description = "Team repo, GitHub environment and the variables the pipeline reads (account-level folders only)."
  value = var.account_level ? {
    name        = module.repo[0].repository
    environment = module.repo[0].environment
    variables   = module.repo[0].variables
  } : null
}

output "permissions_boundary_arn" {
  description = "The boundary every team-made role must carry (account-level folders only)."
  value       = var.account_level ? aws_iam_policy.boundary[0].arn : null
}

output "dr" {
  description = "DR pattern and targets for this workload's tier."
  value       = merge(local.dr, { regions = var.regions })
}

output "vpc_id" {
  description = "The team's private VPC in this region, or null if the request didn't ask for one."
  value       = one(module.vpc[*].vpc_id)
}

output "vpc_cidr" {
  description = "Range IPAM gave the VPC, or null without one."
  value       = one(module.vpc[*].cidr)
}

output "has_vpc" {
  description = "Whether the VPC is there: asked for, and not yet removed by decommissioning. Known at plan time."
  value       = length(module.vpc) > 0
}

output "subnet_ids" {
  description = "Private subnet IDs, one per availability zone."
  value       = flatten(module.vpc[*].subnet_ids)
}

output "account_id" {
  description = "The team's account."
  value       = local.account_id
}

output "aws_region" {
  description = "AWS region name for the region folder."
  value       = local.aws_region
}

output "kms_key_arn" {
  description = "The account's KMS key in this region."
  value       = local.kms_key_arn
}

output "log_bucket" {
  description = "Log Archive bucket for this region's logs. Singapore's is Sydney's (decision 0084)."
  value       = local.log_bucket
}

output "boundary_actions" {
  description = "Actions the workload type lets this environment's app roles use."
  value       = var.boundary_actions
}

output "readiness" {
  description = "Readiness checks for the tier: Resilience Hub registration (primary folder) and recovery point rules."
  value       = { enabled = module.readiness.enabled, resilience_hub = module.readiness.resilience_hub, recovery_point_rules = module.readiness.recovery_point_rules }
}
