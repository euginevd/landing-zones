# Shared blueprint base, subscription part: Entra group and the vended subscription (docs/spec/azure.md section 9).

module "config" {
  source = "../../../../modules/azure/platform-config"
}

module "naming" {
  source      = "../../../../modules/shared/naming"
  app         = var.app
  environment = var.environment
}

module "tags" {
  source      = "../../../../modules/shared/tags"
  app         = var.app
  owner       = coalesce(var.owner, "${var.app}-owners")
  company     = var.company
  cost_centre = var.cost_centre
  environment = var.environment
  data_class  = var.data_class
  criticality = var.criticality
  repo        = module.naming.repo
  commit      = var.commit
}

data "terraform_remote_state" "network" {
  backend = "azurerm"
  config  = merge(module.config.state, { key = "${module.config.state_key}/50-network/${var.region}.tfstate" })
}

data "terraform_remote_state" "sydney" {
  backend = "azurerm"
  config  = merge(module.config.state, { key = "${module.config.state_key}/50-network/sydney.tfstate" })
}

locals {
  pool_env = { prod = "prod", test = "nonprod", dev = "nonprod", sbx = "sandbox" }[var.environment]
  hub      = data.terraform_remote_state.network.outputs.hub
  mgs      = module.config.management_groups
}

module "groups" {
  source       = "../../../../modules/shared/entra-groups"
  group_prefix = module.naming.group_prefix
  roles        = length(var.agents) > 0 ? ["readonly", "operator"] : ["readonly"]
  description  = "Vended from ${var.ticket}"
}

module "subscription" {
  source            = "../../../../modules/azure/subscription-vending"
  name              = module.naming.account
  billing_scope     = module.config.subscriptions.billing_scope
  workload          = var.environment == "prod" ? "Production" : "DevTest"
  management_groups = { corp = local.mgs.corp, online = local.mgs.online, decommissioned = local.mgs.decommissioned }
  internet_facing   = var.internet_facing
  location          = module.config.regions[var.region].location
  network = {
    ipam_pool_id  = data.terraform_remote_state.sydney.outputs.core.ipam_pools["${var.region}-${local.pool_env}"]
    prefix_length = var.vnet_prefix_length
    hub_id        = local.hub.id
    dns_servers   = [local.hub.dns_resolver]
  }
  team_group_object_id = module.groups.groups["readonly"].object_id
  github               = { owner = var.github_owner, repository = module.naming.repo, environments = [var.environment] }
  budget               = { amount = var.monthly_budget, contacts = var.budget_emails }
  contacts             = var.contacts
  decommission         = var.decommission
  tags                 = merge(module.tags.tags, { "backup-tier" = "tier-${var.criticality}" })
}
