# Hub VPCs: inspection (service insertion and central egress) and endpoints (shared endpoints and Resolver).

locals {
  name = "lz-${var.region_code}"

  vpcs = {
    inspection = cidrsubnet(var.shared_cidr, 5, 0) # /20
    endpoints  = cidrsubnet(var.shared_cidr, 5, 1) # /20
  }

  # tier => VPC and the /24 index of its first AZ subnet.
  tiers = {
    public   = { vpc = "inspection", index = 0 }
    firewall = { vpc = "inspection", index = 2 }
    attach   = { vpc = "inspection", index = 4 }
    endpoint = { vpc = "endpoints", index = 0 }
    resolver = { vpc = "endpoints", index = 2 }
    ep_att   = { vpc = "endpoints", index = 4 }
  }

  subnets = merge([
    for t, c in local.tiers : {
      for i, az in var.azs : "${t}-${i}" => {
        tier = t
        vpc  = c.vpc
        az   = az
        cidr = cidrsubnet(local.vpcs[c.vpc], 4, c.index + i)
      }
    }
  ]...)
}

resource "aws_vpc" "this" {
  for_each             = local.vpcs
  region               = var.region
  cidr_block           = each.value
  enable_dns_hostnames = true
  enable_dns_support   = true
  tags                 = { Name = "${local.name}-${each.key}" }
}

# Nothing uses the default security groups, so they allow nothing.
resource "aws_default_security_group" "this" {
  for_each = aws_vpc.this
  region   = var.region
  vpc_id   = each.value.id
}

resource "aws_subnet" "this" {
  for_each          = local.subnets
  region            = var.region
  vpc_id            = aws_vpc.this[each.value.vpc].id
  cidr_block        = each.value.cidr
  availability_zone = each.value.az
  tags              = { Name = "${local.name}-${each.key}", tier = each.value.tier }
}

# The only internet gateway outside Sandbox. The network SCP allows it because of this tag.
resource "aws_internet_gateway" "this" {
  region = var.region
  vpc_id = aws_vpc.this["inspection"].id
  tags   = { Name = "${local.name}-igw", "lz-network-hub" = "true" }
}

resource "aws_eip" "nat" {
  count  = 2
  region = var.region
  domain = "vpc"
  tags   = { Name = "${local.name}-nat-${count.index}", "lz-network-hub" = "true" }
}

resource "aws_nat_gateway" "this" {
  count         = 2
  region        = var.region
  allocation_id = aws_eip.nat[count.index].id
  subnet_id     = aws_subnet.this["public-${count.index}"].id
  tags          = { Name = "${local.name}-nat-${count.index}", "lz-network-hub" = "true" }
}

# Gateway endpoints are free and keep S3 and DynamoDB off NAT.
resource "aws_vpc_endpoint" "gateway" {
  for_each          = { for p in setproduct(keys(local.vpcs), ["s3", "dynamodb"]) : "${p[0]}-${p[1]}" => { vpc = p[0], svc = p[1] } }
  region            = var.region
  vpc_id            = aws_vpc.this[each.value.vpc].id
  service_name      = "com.amazonaws.${var.region}.${each.value.svc}"
  vpc_endpoint_type = "Gateway"
  route_table_ids   = [for k, rt in aws_route_table.this : rt.id if local.route_tables[k].vpc == each.value.vpc]
}

# ---- Cloud WAN attachments -----------------------------------------------------------------

resource "aws_networkmanager_vpc_attachment" "inspection" {
  core_network_id = var.core_network_id
  vpc_arn         = aws_vpc.this["inspection"].arn
  subnet_arns     = [for i in range(2) : aws_subnet.this["attach-${i}"].arn]
  options {
    appliance_mode_support = true
  }
  tags = { Name = "${local.name}-inspection", "lz-function" = "inspection" }
}

resource "aws_networkmanager_vpc_attachment" "endpoints" {
  core_network_id = var.core_network_id
  vpc_arn         = aws_vpc.this["endpoints"].arn
  subnet_arns     = [for i in range(2) : aws_subnet.this["ep_att-${i}"].arn]
  tags            = { Name = "${local.name}-endpoints", segment = "shared" }
}
