output "state_backend" {
  description = "The team's own state bucket."
  value       = { bucket = module.state.bucket, protection = module.state.protection }
}

output "backup" {
  description = "Team backup vault, plans and enrolled resources."
  value       = { vault = module.backup.vault, plans = module.backup.plans, protected = module.backup.protected }
}

output "repo" {
  description = "Team repo and the Actions variables for this environment."
  value       = { name = module.naming.repo, variables = local.repo_variables, files = module.repo.files }
}

output "location" {
  description = "Google Cloud region for the region folder."
  value       = local.location
}
