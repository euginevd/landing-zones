# Global network in infra-network, created once from Sydney: IPAM, Cloud WAN core network and policy, DX gateway.

locals {
  segments = ["prod", "nonprod", "shared", "hybrid"]

  # Every path between accounts goes via inspection, inside a segment too, so one company can't reach another
  # unchecked (decision aws/0027). prod and nonprod never reach each other.
  inspected_paths = {
    prod    = ["prod", "shared", "hybrid"]
    nonprod = ["nonprod", "shared", "hybrid"]
  }

  # Segments that send internet-bound traffic to inspection (egress through NAT in the hub).
  egress_segments = ["prod", "nonprod", "shared"]

  env_pools = merge([
    for r, p in var.ip_plan : {
      for env, cidr in p.environments : "${r}-${env}" => { region = r, env = env, cidr = cidr }
    }
  ]...)

  policy = {
    version = "2021.12"
    core-network-configuration = {
      vpn-ecmp-support = true
      asn-ranges       = [var.asn_range]
      edge-locations   = [for r in values(var.regions) : { location = r }]
    }
    segments = [for s in local.segments : {
      name                          = s
      description                   = "${s} segment"
      require-attachment-acceptance = contains(["prod", "hybrid"], s)
      isolate-attachments           = contains(keys(local.inspected_paths), s) # no direct route between two team VPCs
    }]
    network-function-groups = [{
      name                          = "inspection"
      description                   = "Inspection VPC in each region"
      require-attachment-acceptance = false
    }]
    segment-actions = concat(
      [for s, targets in local.inspected_paths : {
        action       = "send-via"
        segment      = s
        mode         = "single-hop"
        when-sent-to = { segments = targets }
        via          = { network-function-groups = ["inspection"] }
      }],
      [for s in local.egress_segments : {
        action  = "send-to"
        segment = s
        via     = { network-function-groups = ["inspection"] }
      }]
    )
    attachment-policies = [
      {
        rule-number     = 100
        description     = "Inspection VPCs join the inspection function group"
        condition-logic = "or"
        conditions      = [{ type = "tag-value", operator = "equals", key = "lz-function", value = "inspection" }]
        action          = { add-to-network-function-group = "inspection" }
      },
      {
        rule-number     = 200
        description     = "Everything else joins the segment named in its segment tag"
        condition-logic = "or"
        conditions      = [{ type = "tag-exists", key = "segment" }]
        action          = { association-method = "tag", tag-value-of-key = "segment" }
      },
    ]
  }
}

# ---- IPAM ----------------------------------------------------------------------------------

resource "aws_vpc_ipam" "this" {
  description = "Landing zone IPAM"
  tier        = "advanced"
  dynamic "operating_regions" {
    for_each = var.regions
    content {
      region_name = operating_regions.value
    }
  }
}

resource "aws_vpc_ipam_pool" "top" {
  address_family = "ipv4"
  ipam_scope_id  = aws_vpc_ipam.this.private_default_scope_id
  description    = "AWS block of the IP plan"
}

resource "aws_vpc_ipam_pool_cidr" "top" {
  ipam_pool_id = aws_vpc_ipam_pool.top.id
  cidr         = var.aws_block
}

resource "aws_vpc_ipam_pool" "region" {
  for_each            = var.ip_plan
  address_family      = "ipv4"
  ipam_scope_id       = aws_vpc_ipam.this.private_default_scope_id
  source_ipam_pool_id = aws_vpc_ipam_pool.top.id
  locale              = var.regions[each.key]
  description         = "${each.key} block"
}

resource "aws_vpc_ipam_pool_cidr" "region" {
  for_each     = var.ip_plan
  ipam_pool_id = aws_vpc_ipam_pool.region[each.key].id
  cidr         = each.value.block
  depends_on   = [aws_vpc_ipam_pool_cidr.top]
}

resource "aws_vpc_ipam_pool" "env" {
  for_each                          = local.env_pools
  address_family                    = "ipv4"
  ipam_scope_id                     = aws_vpc_ipam.this.private_default_scope_id
  source_ipam_pool_id               = aws_vpc_ipam_pool.region[each.value.region].id
  locale                            = var.regions[each.value.region]
  description                       = "${each.value.region} ${each.value.env}"
  auto_import                       = true
  allocation_default_netmask_length = 22
  allocation_min_netmask_length     = 18
  allocation_max_netmask_length     = 26
  allocation_resource_tags          = { segment = each.value.env } # team VPCs tag environment as dev, test or prod
  tags                              = { environment = each.value.env, region = each.value.region }
}

resource "aws_vpc_ipam_pool_cidr" "env" {
  for_each     = local.env_pools
  ipam_pool_id = aws_vpc_ipam_pool.env[each.key].id
  cidr         = each.value.cidr
  depends_on   = [aws_vpc_ipam_pool_cidr.region]
}

# Each environment's pools go to that environment's OU, so a team can only draw from its own.
resource "aws_ram_resource_share" "pools" {
  for_each                  = var.environment_ou_arns
  name                      = "lz-ipam-${each.key}"
  allow_external_principals = false
}

resource "aws_ram_resource_association" "pools" {
  for_each           = local.env_pools
  resource_share_arn = aws_ram_resource_share.pools[each.value.env].arn
  resource_arn       = aws_vpc_ipam_pool.env[each.key].arn
}

resource "aws_ram_principal_association" "pools" {
  for_each           = var.environment_ou_arns
  resource_share_arn = aws_ram_resource_share.pools[each.key].arn
  principal          = each.value
}

# ---- Cloud WAN -----------------------------------------------------------------------------

resource "aws_networkmanager_global_network" "this" {
  description = "Landing zone global network"
}

resource "aws_networkmanager_core_network" "this" {
  global_network_id   = aws_networkmanager_global_network.this.id
  description         = "Core network: Sydney, Melbourne, Singapore"
  create_base_policy  = true
  base_policy_regions = values(var.regions)
}

resource "aws_networkmanager_core_network_policy_attachment" "this" {
  core_network_id = aws_networkmanager_core_network.this.id
  policy_document = jsonencode(local.policy)
}

# Team accounts attach their own VPCs, so the core network is shared with the workload OUs. AWS only
# allows that share from us-east-1. Sharing lets them ask; prod attachments still need acceptance.
resource "aws_ram_resource_share" "core_network" {
  region                    = "us-east-1"
  name                      = "lz-core-network"
  allow_external_principals = false
}

resource "aws_ram_resource_association" "core_network" {
  region             = "us-east-1"
  resource_share_arn = aws_ram_resource_share.core_network.arn
  resource_arn       = aws_networkmanager_core_network.this.arn
}

resource "aws_ram_principal_association" "core_network" {
  for_each           = { for env, arn in var.environment_ou_arns : env => arn if contains(["prod", "nonprod"], env) }
  region             = "us-east-1"
  resource_share_arn = aws_ram_resource_share.core_network.arn
  principal          = each.value
}

# ---- Hybrid --------------------------------------------------------------------------------

resource "aws_dx_gateway" "this" {
  name            = "lz-dxgw"
  amazon_side_asn = var.dx_gateway_asn
}

# Direct Connect and AWS Interconnect - multicloud land in the hybrid segment.
resource "aws_networkmanager_dx_gateway_attachment" "this" {
  core_network_id            = aws_networkmanager_core_network_policy_attachment.this.core_network_id
  direct_connect_gateway_arn = "arn:aws:directconnect::${var.network_account_id}:dx-gateway/${aws_dx_gateway.this.id}"
  edge_locations             = [for r in var.dx_regions : var.regions[r]]
  tags                       = { segment = "hybrid" }
}
