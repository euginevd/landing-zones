output "state_backend" {
  description = "The team's own state backend."
  value       = module.state.backend_config
}

output "backup" {
  description = "Backup vault protections and tag policies."
  value       = { protection = module.backup.protection, tag_policies = module.backup.tag_policies }
}

output "repo" {
  description = "Team repo and the Actions variables for this environment."
  value       = { name = module.naming.repo, variables = local.repo_variables, files = module.repo.files }
}
