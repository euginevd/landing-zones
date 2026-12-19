# The pipeline signs in with OIDC through ARM_* variables; no secrets.
provider "azurerm" {
  resource_provider_registrations = "none"
  storage_use_azuread             = true
  features {}
}
