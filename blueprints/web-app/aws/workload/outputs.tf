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

output "web" {
  description = "Image repository (account-level folders only) and this region's ECS cluster."
  value = {
    repository = one(aws_ecr_repository.app[*].name)
    cluster    = aws_ecs_cluster.this.name
  }
}

output "ai" {
  description = "Whether the app's roles may call approved Claude models."
  value       = var.ai
}

output "database" {
  description = "PostgreSQL address, the secret holding its admin login, and the security group its clients join. Null without one."
  value = one([for d in aws_db_instance.postgres : {
    host                   = d.address
    secret_arn             = d.master_user_secret[0].secret_arn
    clients_security_group = aws_security_group.database_clients[0].id
  }])
}
