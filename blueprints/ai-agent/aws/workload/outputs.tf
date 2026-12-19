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
