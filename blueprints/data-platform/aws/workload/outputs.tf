output "deploy_role_arn" {
  description = "Deploy role the team's repo assumes (account-level folders only)."
  value       = module.base.deploy_role_arn
}

output "backup_vault" {
  description = "Local backup vault in this region."
  value       = module.base.backup_vault
}

output "repo_files" {
  description = "Starter files written to the team repo (owning folder only)."
  value       = module.base.repo_files
}

output "repo" {
  description = "Team repo, GitHub environment and the variables the pipeline reads (account-level folders only)."
  value       = module.base.repo
}

output "permissions_boundary_arn" {
  description = "The boundary every team-made role must carry (account-level folders only)."
  value       = module.base.permissions_boundary_arn
}

output "dr" {
  description = "DR pattern and targets for this workload's tier."
  value       = module.base.dr
}

output "vpc_id" {
  description = "The team's private VPC in this region, or null if the request didn't ask for one."
  value       = module.base.vpc_id
}

output "vpc_cidr" {
  description = "Range IPAM gave the VPC, or null without one."
  value       = module.base.vpc_cidr
}

output "subnet_ids" {
  description = "Private subnet IDs, one per availability zone."
  value       = module.base.subnet_ids
}

output "lake" {
  description = "Lake buckets, Glue databases and the Athena workgroup (account-level folders only)."
  value = local.lake ? {
    buckets   = local.bucket
    databases = local.databases
    workgroup = aws_athena_workgroup.this[0].name
  } : null
}
