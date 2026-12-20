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

output "inference_profile_arn" {
  description = "The app's application inference profile in this region."
  value       = aws_bedrock_inference_profile.app.arn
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

output "subnet_ids" {
  description = "Private subnet IDs, one per availability zone."
  value       = flatten(module.vpc[*].subnet_ids)
}

output "policy_engine_arn" {
  description = "The tools gateway's policy engine in this region; the team repo writes its Cedar policies into it."
  value       = aws_bedrockagentcore_policy_engine.tools.policy_engine_arn
}
