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
  tags                = module.tags.tags
}
