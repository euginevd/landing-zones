provider "azurerm" {
  subscription_id                 = module.config.subscriptions.management
  tenant_id                       = module.config.tenant_id
  use_oidc                        = true
  resource_provider_registrations = "none"
  features {}
}
