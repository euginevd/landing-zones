output "state_backend" {
  description = "The team's own state backend."
  value       = module.base.state_backend
}

output "backup" {
  description = "Backup vault protections and tag policies."
  value       = module.base.backup
}

output "repo" {
  description = "Team repo and the Actions variables for this environment."
  value       = module.base.repo
}

output "dr" {
  description = "DR pattern and targets for this workload's tier."
  value       = module.base.dr
}
