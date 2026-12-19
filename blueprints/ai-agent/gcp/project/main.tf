# AI agent blueprint, project part: Entra group and the vended project (docs/spec/gcp.md section 9).

module "config" {
  source = "../../../../modules/gcp/platform-config"
}

module "naming" {
  source      = "../../../../modules/shared/naming"
  team        = var.team
  app         = var.app
  environment = var.environment
  max_length  = 25
}

module "tags" {
  source      = "../../../../modules/shared/tags"
  app         = var.app
  owner       = var.team
  cost_centre = var.cost_centre
  environment = var.environment
  data_class  = var.data_class
  criticality = var.criticality
  repo        = module.naming.repo
  commit      = var.commit
}

data "terraform_remote_state" "bootstrap" {
  backend = "gcs"
  config  = { bucket = module.config.state.bucket, prefix = "${module.config.state.prefix}/00-bootstrap" }
}

data "terraform_remote_state" "org" {
  backend = "gcs"
  config  = { bucket = module.config.state.bucket, prefix = "${module.config.state.prefix}/10-org" }
}

data "terraform_remote_state" "network" {
  count   = var.environment == "sbx" ? 0 : 1
  backend = "gcs"
  config  = { bucket = module.config.state.bucket, prefix = "${module.config.state.prefix}/50-network/sydney" }
}

locals {
  env     = module.config.environments[var.environment]
  folders = data.terraform_remote_state.org.outputs.folders
  vpc_key = { prod = "prod", test = "nonprod", dev = "dev" }[var.environment]
  core    = var.environment == "sbx" ? null : data.terraform_remote_state.network[0].outputs.core
}

module "groups" {
  source       = "../../../../modules/shared/entra-groups"
  group_prefix = module.naming.group_prefix
  roles        = ["readonly"]
  description  = "Vended from ${var.ticket}"
}

module "project" {
  source          = "../../../../modules/gcp/project-vending"
  name            = module.naming.account
  prefix          = module.config.prefix
  org_id          = module.config.org_id
  billing_account = module.config.billing_account
  folders         = { environment = local.folders[local.env.folder], decommissioned = local.folders.decommissioned }
  network = local.core == null ? null : {
    host_project  = module.config.project_ids[local.env.host]
    vpc           = local.core.networks[local.vpc_key].id
    region        = module.config.regions[var.region].location
    parent_range  = local.core.internal_ranges["${var.region}/${local.vpc_key}"].id
    prefix_length = var.subnet_prefix_length
  }
  github       = { owner = var.github_owner, repository = module.naming.repo, environment = var.environment, pool = data.terraform_remote_state.bootstrap.outputs.pool_name }
  team_group   = "${module.groups.groups["readonly"].display_name}@${module.config.domain}"
  budget       = { amount = var.monthly_budget, contacts = var.budget_emails }
  decommission = var.decommission
  labels       = merge(module.tags.tags, { "backup-tier" = "tier-${var.criticality}" })
}
