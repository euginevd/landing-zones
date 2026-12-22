# Data platform blueprint, workload part: the shared base plus a private ADLS Gen2 lake with a group-owned key.

module "config" {
  source = "../../../../modules/azure/platform-config"
}

module "naming" {
  source      = "../../../../modules/shared/naming"
  app         = var.app
  environment = var.environment
  region      = var.region
}

locals {
  code = module.config.regions[var.region].code
  lake = substr(replace("st${var.app}${var.environment}${local.code}dl", "-", ""), 0, 24)
}

module "base" {
  source           = "../../../base/azure/workload"
  app              = var.app
  environment      = var.environment
  region           = var.region
  regions          = var.regions
  subscription_id  = var.subscription_id
  deploy_client_id = var.deploy_client_id
  tags             = var.tags
  owns_repo        = var.owns_repo
  team_slug        = var.team_slug
  environments     = var.environments
  template_values  = var.template_values
  extra_repo_variables = {
    LAKE_STORAGE_ACCOUNT = local.lake
    LAKE_ZONES_JSON      = jsonencode(var.zones)
  }
  private_network = true
  private_endpoints = {
    dfs   = { id = azurerm_storage_account.lake.id, sub = "dfs", zones = ["privatelink.dfs.core.windows.net"] }
    blob  = { id = azurerm_storage_account.lake.id, sub = "blob", zones = ["privatelink.blob.core.windows.net"] }
    vault = { id = module.key.key_vault_id, sub = "vault", zones = ["privatelink.vaultcore.azure.net"] }
  }
}

# GR-04: a group-owned HSM key for the lake, in its own private vault.
module "key" {
  source              = "../../../../modules/azure/storage-key"
  name                = "${var.app}${var.environment}dl"
  region_code         = local.code
  resource_group_name = module.base.resource_group.name
  location            = module.base.location
  tenant_id           = module.config.tenant_id
  tags                = var.tags
}

resource "azurerm_storage_account" "lake" {
  name                              = local.lake
  resource_group_name               = module.base.resource_group.name
  location                          = module.base.location
  account_tier                      = "Standard"
  account_replication_type          = var.tags["backup-tier"] == "tier-critical" ? "GZRS" : "ZRS"
  is_hns_enabled                    = true
  min_tls_version                   = "TLS1_2"
  shared_access_key_enabled         = false
  default_to_oauth_authentication   = true
  allow_nested_items_to_be_public   = false
  public_network_access             = "Disabled"
  infrastructure_encryption_enabled = true
  identity {
    type         = "UserAssigned"
    identity_ids = [module.key.identity_id]
  }
  customer_managed_key {
    key_vault_key_id          = module.key.key_id
    user_assigned_identity_id = module.key.identity_id
  }
  blob_properties {
    delete_retention_policy {
      days = 30
    }
    container_delete_retention_policy {
      days = 30
    }
  }
  network_rules {
    default_action = "Deny"
    bypass         = ["AzureServices"]
  }
  tags = var.tags
}

resource "azurerm_storage_container" "zone" {
  for_each              = toset(var.zones)
  name                  = each.value
  storage_account_id    = azurerm_storage_account.lake.id
  container_access_type = "private"
}

# The team's pipeline loads and transforms data; people get read access through their groups in the subscription part.
resource "azurerm_role_assignment" "deploy_lake" {
  scope                = azurerm_storage_account.lake.id
  role_definition_name = "Storage Blob Data Contributor"
  principal_id         = data.azurerm_user_assigned_identity.deploy.principal_id
  principal_type       = "ServicePrincipal"
}

data "azurerm_user_assigned_identity" "deploy" {
  name                = "id-${module.naming.account}-deploy"
  resource_group_name = "rg-${module.naming.account}-deploy"
}
