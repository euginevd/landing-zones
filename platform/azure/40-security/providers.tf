provider "alz" {
  tenant_id = module.config.tenant_id
  use_oidc  = true
  library_references = [{
    custom_url = "${path.root}/../lib"
  }]
}

provider "azapi" {
  subscription_id = module.config.subscriptions.management
  tenant_id       = module.config.tenant_id
  use_oidc        = true
}

provider "azurerm" {
  subscription_id                 = module.config.subscriptions.management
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

provider "azurerm" {
  alias                           = "security"
  subscription_id                 = module.config.subscriptions.security
  tenant_id                       = module.config.tenant_id
  use_oidc                        = true
  resource_provider_registrations = "none"
  features {}
}

provider "azurerm" {
  alias                           = "forensics"
  subscription_id                 = module.config.subscriptions.forensics
  tenant_id                       = module.config.tenant_id
  use_oidc                        = true
  resource_provider_registrations = "none"
  features {}
}

provider "azurerm" {
  alias                           = "recovery"
  subscription_id                 = module.config.subscriptions.recovery
  tenant_id                       = module.config.tenant_id
  use_oidc                        = true
  resource_provider_registrations = "none"
  features {}
}
