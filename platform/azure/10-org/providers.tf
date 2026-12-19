# The alz provider reads built-in policy metadata from Azure, so it signs in like azapi.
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
