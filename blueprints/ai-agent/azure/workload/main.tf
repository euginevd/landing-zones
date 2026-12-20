# AI agent blueprint, workload part: the shared base plus Foundry Agent Service (ai.tf).

module "config" {
  source = "../../../../modules/azure/platform-config"
}

module "naming" {
  source      = "../../../../modules/shared/naming"
  app         = var.app
  environment = var.environment
  region      = var.region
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
}

locals {
  location           = module.base.location
  recovery_locations = module.base.dr.recovery_locations
  platform_rg        = module.base.resource_group
}

moved {
  from = azurerm_resource_group.platform
  to   = module.base.azurerm_resource_group.platform
}

moved {
  from = module.state
  to   = module.base.module.state
}

moved {
  from = azurerm_role_assignment.deploy_state
  to   = module.base.azurerm_role_assignment.deploy_state
}

moved {
  from = module.backup
  to   = module.base.module.backup
}

moved {
  from = module.repo
  to   = module.base.module.repo
}

moved {
  from = terraform_data.dr_guard
  to   = module.base.terraform_data.dr_guard
}
