provider "azurerm" {
  subscription_id                 = module.config.subscriptions.management
  tenant_id                       = module.config.tenant_id
  resource_provider_registrations = "none"
  storage_use_azuread             = true
  features {}
}
