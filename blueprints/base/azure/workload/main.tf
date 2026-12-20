# Shared workload base: state, backup vault, DR checks and the team repo, in the team's subscription and GitHub.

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
  repo_variables = merge({
    AZURE_CLIENT_ID       = var.deploy_client_id
    AZURE_SUBSCRIPTION_ID = var.subscription_id
    AZURE_TENANT_ID       = module.config.tenant_id
    AZURE_LOCATION        = local.location
    STATE_STORAGE_ACCOUNT = local.state_account
    FIRST_ENVIRONMENT     = var.environments[0]
    ENVIRONMENTS_JSON     = jsonencode(var.environments)
    TAGS_JSON             = jsonencode(var.tags)
  }, var.extra_repo_variables)
  location = module.config.regions[var.region].location
  code     = module.config.regions[var.region].code
  # Storage account names: 24 lowercase letters or digits.
  state_account = substr(replace("st${var.app}${var.environment}${local.code}", "-", ""), 0, 24)
}

resource "azurerm_resource_group" "platform" {
  name     = "rg-${module.naming.prefix}-platform"
  location = local.location
  tags     = var.tags
}

module "state" {
  source               = "../../../../modules/azure/state-backend"
  resource_group_name  = "rg-${module.naming.prefix}-tfstate"
  storage_account_name = local.state_account
  key_vault_name       = substr("kv-${replace(module.naming.prefix, "-", "")}", 0, 24)
  location             = local.location
  tenant_id            = module.config.tenant_id
  tags                 = var.tags
}

resource "azurerm_role_assignment" "deploy_state" {
  scope                = module.state.container_id
  role_definition_name = "Storage Blob Data Contributor"
  principal_id         = data.azurerm_user_assigned_identity.deploy.principal_id
  principal_type       = "ServicePrincipal"
}

data "azurerm_user_assigned_identity" "deploy" {
  name                = "id-${module.naming.account}-deploy"
  resource_group_name = "rg-${module.naming.account}-deploy"
}

module "backup" {
  source              = "../../../../modules/azure/backup-vault"
  name                = module.naming.prefix
  resource_group_name = azurerm_resource_group.platform.name
  location            = local.location
  tiers               = yamldecode(file("${path.module}/../../../../policies/backup/tiers.yaml")).tiers
  subscription_id     = var.subscription_id
  tags                = var.tags
}

module "repo" {
  source          = "../../../../modules/shared/team-repo"
  name            = module.naming.repo
  create          = var.owns_repo
  team_slug       = var.team_slug
  environment     = var.environment
  cloud           = "azure"
  template_values = var.template_values
  variables       = local.repo_variables
}
