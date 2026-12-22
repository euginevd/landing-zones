provider "azurerm" {
  subscription_id                 = module.config.subscriptions.identity
  tenant_id                       = module.config.tenant_id
  use_oidc                        = true
  resource_provider_registrations = "none"
  features {}
}

provider "azuread" {
  tenant_id = module.config.tenant_id
  use_oidc  = true
}

provider "msgraph" {
  tenant_id = module.config.tenant_id
  use_oidc  = true
}
