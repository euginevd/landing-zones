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

output "web" {
  description = "The web app and how it is reached."
  value = {
    name          = azurerm_linux_web_app.this.name
    https_only    = azurerm_linux_web_app.this.https_only
    public_access = azurerm_linux_web_app.this.public_network_access_enabled
    route_all     = nonsensitive(one(azurerm_linux_web_app.this.site_config).vnet_route_all_enabled)
    min_tls       = nonsensitive(one(azurerm_linux_web_app.this.site_config).minimum_tls_version)
    workers       = azurerm_service_plan.this.worker_count
    zonal         = azurerm_service_plan.this.zone_balancing_enabled
    endpoints     = module.base.private_endpoints
  }
}
