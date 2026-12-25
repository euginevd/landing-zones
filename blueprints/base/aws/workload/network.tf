# The team's private VPC, only when the request asks for one (decision aws/0020).

data "terraform_remote_state" "network" {
  count   = var.network.vpc ? 1 : 0
  backend = "s3"
  config = {
    bucket       = var.state_bucket
    key          = "platform/aws/50-network/${var.region}.tfstate"
    region       = var.home_region
    use_lockfile = true
  }
}

module "ip_plan" {
  source = "../../../../modules/shared/ip-plan"
}

locals {
  segment = var.environment == "prod" ? "prod" : "nonprod"

  # The AWS block reaches the shared endpoints and other apps in the segment; on-premises only when asked for.
  network_routes = concat([module.ip_plan.cloud_blocks["aws"]], var.network.on_prem ? module.ip_plan.onprem_ranges : [])
}

module "vpc" {
  count               = var.network.vpc && !local.closing ? 1 : 0
  source              = "../../../../modules/aws/team-vpc"
  name                = "${var.account_name}-${local.region_codes[var.region]}-vpc"
  region              = local.aws_region
  segment             = local.segment
  az_count            = var.backup_tier == "tier-critical" ? 3 : 2
  ipam_pool_id        = data.terraform_remote_state.network[0].outputs.core.env_pool_ids["${var.region}-${local.segment}"]
  core_network_id     = data.terraform_remote_state.network[0].outputs.core.core_network_id
  core_network_arn    = data.terraform_remote_state.network[0].outputs.core.core_network_arn
  dns_profile_id      = data.terraform_remote_state.network[0].outputs.hub.dns_profile_id
  flow_log_bucket_arn = "arn:aws:s3:::${local.log_bucket}"
  route_cidrs         = local.network_routes
  approved_egress     = var.network.internet == "approved"
  attached            = !local.retiring
  tags                = var.tags
}
