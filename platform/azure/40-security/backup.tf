# Central backup vault in infra-management (docs/spec/azure.md section 8); team vaults come with vending.
resource "azurerm_resource_group" "backup" {
  name     = "rg-lz-backup-syd"
  location = var.location
  tags     = module.tags.tags
}

module "central_backup" {
  source              = "../../../modules/azure/backup-vault"
  name                = "lz-central-syd"
  resource_group_name = azurerm_resource_group.backup.name
  location            = var.location
  tiers               = yamldecode(file("${path.module}/../../../policies/backup/tiers.yaml")).tiers
  central             = true
  resource_guard_id   = "/subscriptions/${module.config.subscriptions.security}/resourceGroups/rg-lz-resource-guard-syd/providers/Microsoft.DataProtection/resourceGuards/rg-lz-central-syd"
  tags                = module.tags.tags
  depends_on          = [azurerm_data_protection_resource_guard.central]
}

# Resource Guard in the security subscription; approvers hold Backup MUA Operator here through PIM.
resource "azurerm_resource_group" "resource_guard" {
  provider = azurerm.security
  name     = "rg-lz-resource-guard-syd"
  location = var.location
  tags     = module.tags.tags
}

resource "azurerm_data_protection_resource_guard" "central" {
  provider            = azurerm.security
  name                = "rg-lz-central-syd"
  resource_group_name = azurerm_resource_group.resource_guard.name
  location            = var.location
  tags                = module.tags.tags
}

resource "azurerm_management_lock" "resource_guard" {
  provider   = azurerm.security
  name       = "lock-resource-guard"
  scope      = azurerm_data_protection_resource_guard.central.id
  lock_level = "CanNotDelete"
  notes      = "Removing the guard would drop multi-user authorisation on the central vaults (GR-14)."
}
