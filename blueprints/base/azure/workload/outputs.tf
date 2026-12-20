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

output "location" {
  description = "Azure region name for the region folder."
  value       = local.location
}

output "resource_group" {
  description = "The workload's platform resource group."
  value       = { name = azurerm_resource_group.platform.name, id = azurerm_resource_group.platform.id }
}
