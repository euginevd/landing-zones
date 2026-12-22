# Shared blueprint base, project part: Entra group and the vended project (docs/spec/gcp.md section 9).

module "config" {
  source = "../../../../modules/gcp/platform-config"
}

module "naming" {
  source      = "../../../../modules/shared/naming"
  app         = var.app
  environment = var.environment
  max_length  = 25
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
  github            = { owner = var.github_owner, repository = module.naming.repo, environment = var.environment, pool = data.terraform_remote_state.bootstrap.outputs.pool_name }
  team_group        = "${module.groups.groups["readonly"].display_name}@${module.config.domain}"
  budget            = { amount = var.monthly_budget, contacts = var.budget_emails }
  contacts          = var.contacts
  decommission      = var.decommission
  approved_services = local.approved_services
  apis              = distinct(concat(local.base_apis, var.extra_apis))
  labels            = merge(module.tags.tags, { "backup-tier" = "tier-${var.criticality}" })
}

data "terraform_remote_state" "security" {
  count   = local.in_perimeter ? 1 : 0
  backend = "gcs"
  config  = { bucket = module.config.state.bucket, prefix = "${module.config.state.prefix}/40-security" }
}

locals {
  approved_services = one([for p in yamldecode(file("${path.module}/../../../../policies/guardrails/gcp/org-policies.yaml")).guardrails["GR-11"].policies : p.allow if p.constraint == "gcp.restrictServiceUsage"])
  base_apis         = ["compute.googleapis.com", "run.googleapis.com", "storage.googleapis.com", "secretmanager.googleapis.com", "cloudkms.googleapis.com", "logging.googleapis.com", "monitoring.googleapis.com", "iam.googleapis.com", "iamcredentials.googleapis.com", "backupdr.googleapis.com", "osconfig.googleapis.com", "aiplatform.googleapis.com", "modelarmor.googleapis.com", "artifactregistry.googleapis.com"]
  # Confidential and restricted data sit inside the customer data perimeter (decision gcp/0010).
  in_perimeter = contains(["confidential", "restricted"], var.data_class) && var.environment != "sbx" && var.decommission == null
}

resource "google_access_context_manager_service_perimeter_resource" "customer_data" {
  count          = local.in_perimeter ? 1 : 0
  perimeter_name = data.terraform_remote_state.security[0].outputs.perimeter.name
  resource       = "projects/${module.project.project_number}"
}
