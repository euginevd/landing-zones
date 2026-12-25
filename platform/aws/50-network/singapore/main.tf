# Layer 50, one region: network (docs/spec/aws.md section 6) and edge (section 7).

module "tags" {
  source      = "../../../../modules/shared/tags"
  app         = "plat"
  owner       = "plat-owners"
  cost_centre = "cc-1000"
  environment = "prod"
  data_class  = "internal"
  criticality = "critical"
  commit      = var.commit
}

data "terraform_remote_state" "bootstrap" {
  backend = "s3"
  config = {
    bucket       = var.state_bucket
    key          = "platform/aws/00-bootstrap.tfstate"
    region       = var.home_region
    use_lockfile = true
  }
}

data "terraform_remote_state" "org" {
  backend = "s3"
  config = {
    bucket       = var.state_bucket
    key          = "platform/aws/10-org.tfstate"
    region       = var.home_region
    use_lockfile = true
  }
}

data "terraform_remote_state" "sydney" {
  count   = local.create_global ? 0 : 1
  backend = "s3"
  config = {
    bucket       = var.state_bucket
    key          = "platform/aws/50-network/sydney.tfstate"
    region       = var.home_region
    use_lockfile = true
  }
}

data "aws_organizations_organization" "this" {}

module "ip_plan" {
  source = "../../../../modules/shared/ip-plan"
}

locals {
  account_ids      = data.terraform_remote_state.org.outputs.account_ids
  ou_arns          = data.terraform_remote_state.org.outputs.ou_arns
  network_account  = local.account_ids["infra-network"]
  security_account = local.account_ids["sec-security-tooling"]
  region_name      = { "ap-southeast-2" = "sydney", "ap-southeast-4" = "melbourne", "ap-southeast-1" = "singapore" }[local.region]
  core             = local.create_global ? module.core[0] : data.terraform_remote_state.sydney[0].outputs.core
}

resource "terraform_data" "ip_plan_guard" {
  lifecycle {
    precondition {
      condition     = length(module.ip_plan.overlaps) == 0
      error_message = "IP plan ranges overlap: ${jsonencode(module.ip_plan.overlaps)}"
    }
  }
}

resource "aws_vpc_ipam_organization_admin_account" "this" {
  count                      = local.create_global ? 1 : 0
  delegated_admin_account_id = local.network_account
}

resource "aws_fms_admin_account" "this" {
  count      = local.create_global ? 1 : 0
  account_id = local.security_account
}

module "core" {
  count  = local.create_global ? 1 : 0
  source = "../../../../modules/aws/network-core"
  providers = {
    aws = aws.network
  }
  network_account_id = local.network_account
  aws_block          = module.ip_plan.cloud_blocks["aws"]
  ip_plan            = module.ip_plan.plan["aws"]
  environment_ou_arns = {
    prod    = local.ou_arns["workloads_prod"]
    nonprod = local.ou_arns["workloads_nonprod"]
    shared  = local.ou_arns["infrastructure"]
    sandbox = local.ou_arns["sandbox"]
  }
  depends_on = [aws_vpc_ipam_organization_admin_account.this]
}

module "hub" {
  source = "../../../../modules/aws/network-hub"
  providers = {
    aws = aws.network
  }
  region                     = local.region
  region_code                = local.region_code
  azs                        = local.azs
  shared_cidr                = module.ip_plan.plan["aws"][local.region_name].environments["shared"]
  team_cidrs                 = [for e in ["prod", "nonprod"] : module.ip_plan.plan["aws"][local.region_name].environments[e]]
  onprem_cidrs               = module.ip_plan.onprem_ranges
  core_network_id            = local.core.core_network_id
  core_network_arn           = local.core.core_network_arn
  dx_gateway_id              = local.core.dx_gateway_id
  org_arn                    = data.aws_organizations_organization.this.arn
  firewall_vendor            = var.firewall_vendor
  ngfw_endpoint_service_name = var.ngfw_endpoint_service_name
  dns_forwarders             = var.dns_forwarders
  direct_connect             = local.direct_connect
  log_retention_days         = local.firewall_log_days
  cloud_vpn_peers            = local.cloud_vpn_peers
}

module "edge" {
  source = "../../../../modules/aws/edge-region"
  providers = {
    aws = aws.security
  }
  region             = local.region
  region_code        = local.region_code
  root_id            = data.terraform_remote_state.bootstrap.outputs.root_id
  include_cloudfront = local.create_global
  depends_on         = [aws_fms_admin_account.this]
}
