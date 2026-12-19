# Layer 50, one region: network (docs/spec/gcp.md section 6) and edge (section 7).

module "config" {
  source = "../../../../modules/gcp/platform-config"
}

module "labels" {
  source      = "../../../../modules/shared/tags"
  app         = "landing-zone"
  owner       = "platform"
  cost_centre = "cc-1000"
  environment = "prod"
  data_class  = "internal"
  criticality = "critical"
  commit      = var.commit
}

module "ip_plan" {
  source = "../../../../modules/shared/ip-plan"
}

data "terraform_remote_state" "org" {
  backend = "gcs"
  config  = { bucket = module.config.state.bucket, prefix = "${module.config.state.prefix}/10-org" }
}

data "terraform_remote_state" "sydney" {
  count   = local.create_global ? 0 : 1
  backend = "gcs"
  config  = { bucket = module.config.state.bucket, prefix = "${module.config.state.prefix}/50-network/sydney" }
}

locals {
  r    = module.config.regions[local.region]
  pids = module.config.project_ids
  core = local.create_global ? {
    networks = module.core[0].networks
    hub_id   = module.core[0].hub_id
  } : data.terraform_remote_state.sydney[0].outputs.core
}

resource "terraform_data" "ip_plan_guard" {
  lifecycle {
    precondition {
      condition     = length(module.ip_plan.overlaps) == 0
      error_message = "IP plan has overlapping ranges: ${jsonencode(module.ip_plan.overlaps)}"
    }
  }
}

module "core" {
  count          = local.create_global ? 1 : 0
  source         = "../../../../modules/gcp/network-core"
  org_id         = module.config.org_id
  projects       = { network = local.pids.network, prod = local.pids.vpc_prod, nonprod = local.pids.vpc_nonprod, dev = local.pids.vpc_dev }
  regions        = { for k, v in module.config.regions : k => { location = v.location, ranges = module.config.networks[k] } }
  sandbox_folder = data.terraform_remote_state.org.outputs.folders.sandbox
  dns_forwarders = var.dns_forwarders
  firewall       = var.firewall
  labels         = module.labels.tags
  depends_on     = [terraform_data.ip_plan_guard]
}

module "region" {
  source       = "../../../../modules/gcp/network-region"
  region       = local.region
  location     = local.r.location
  code         = local.r.code
  org_id       = module.config.org_id
  networks     = local.core.networks
  ranges       = module.config.networks[local.region]
  hub_id       = local.core.hub_id
  firewall     = var.firewall
  interconnect = local.interconnect
  vpn_sites    = local.vpn_sites
  labels       = module.labels.tags
}
