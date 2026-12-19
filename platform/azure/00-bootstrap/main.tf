module "config" {
  source = "../../../modules/azure/platform-config"
}

module "tags" {
  source      = "../../../modules/shared/tags"
  app         = "landing-zone"
  owner       = "platform"
  cost_centre = "cc-1000"
  environment = "prod"
  data_class  = "internal"
  criticality = "critical"
  commit      = var.commit
}

locals {
  location  = module.config.regions.sydney.location
  tenant_mg = "/providers/Microsoft.Management/managementGroups/${module.config.tenant_id}"
}

module "state" {
  source               = "../../../modules/azure/state-backend"
  resource_group_name  = module.config.state.resource_group_name
  storage_account_name = module.config.state.storage_account_name
  key_vault_name       = "kv-lz-tfstate-syd"
  location             = local.location
  tenant_id            = module.config.tenant_id
  allowed_subnet_ids   = var.runner_subnet_ids
  setup_ips            = var.setup_ips
  tags                 = module.tags.tags
}

resource "azurerm_resource_group" "identity" {
  name     = "rg-lz-pipeline-syd"
  location = local.location
  tags     = module.tags.tags
}

# Read-only identity for pull request plans; the data role lets it take the state lease.
module "plan" {
  source              = "../../../modules/azure/github-oidc-identity"
  name                = "id-lz-plan"
  resource_group_name = azurerm_resource_group.identity.name
  location            = local.location
  github_repository   = var.github_repository
  subjects            = ["pull_request", "environment:azure-plan"]
  role_assignments = {
    tenant = { scope = local.tenant_mg, role = "Reader" }
    state  = { scope = module.state.container_id, role = "Storage Blob Data Contributor" }
  }
  tags = module.tags.tags
}

# Deploy identity for main, behind the azure-prod environment's required reviewers.
module "deploy" {
  source              = "../../../modules/azure/github-oidc-identity"
  name                = "id-lz-deploy"
  resource_group_name = azurerm_resource_group.identity.name
  location            = local.location
  github_repository   = var.github_repository
  subjects            = ["environment:azure-prod"]
  role_assignments = {
    tenant = { scope = local.tenant_mg, role = "Owner" }
    state  = { scope = module.state.container_id, role = "Storage Blob Data Contributor" }
  }
  tags = module.tags.tags
}
