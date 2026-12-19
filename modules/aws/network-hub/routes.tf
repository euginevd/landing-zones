# Cloud WAN -> attach -> firewall -> NAT/IGW, with return traffic through the firewall in the same AZ.

locals {
  route_tables = merge(
    { for i in range(2) : "attach-${i}" => { vpc = "inspection", subnet = "attach-${i}" } },
    { for i in range(2) : "firewall-${i}" => { vpc = "inspection", subnet = "firewall-${i}" } },
    { for i in range(2) : "public-${i}" => { vpc = "inspection", subnet = "public-${i}" } },
    { for t in ["endpoint", "resolver", "ep_att"] : t => { vpc = "endpoints", subnets = ["${t}-0", "${t}-1"] } },
  )
}

resource "aws_route_table" "this" {
  for_each = local.route_tables
  region   = var.region
  vpc_id   = aws_vpc.this[each.value.vpc].id
  tags     = { Name = "${local.name}-${each.key}" }
}

resource "aws_route_table_association" "this" {
  for_each = merge([
    for k, rt in local.route_tables : {
      for s in try(rt.subnets, [rt.subnet]) : s => k
    }
  ]...)
  region         = var.region
  subnet_id      = aws_subnet.this[each.key].id
  route_table_id = aws_route_table.this[each.value].id
}

# attach -> firewall (everything).
resource "aws_route" "attach_default" {
  count                  = 2
  region                 = var.region
  route_table_id         = aws_route_table.this["attach-${count.index}"].id
  destination_cidr_block = "0.0.0.0/0"
  vpc_endpoint_id        = lookup(local.firewall_endpoints, var.azs[count.index], null)
}

# firewall -> NAT for the internet, -> Cloud WAN for private ranges.
resource "aws_route" "firewall_default" {
  count                  = 2
  region                 = var.region
  route_table_id         = aws_route_table.this["firewall-${count.index}"].id
  destination_cidr_block = "0.0.0.0/0"
  nat_gateway_id         = aws_nat_gateway.this[count.index].id
}

resource "aws_route" "firewall_internal" {
  for_each               = { for p in setproduct(range(2), var.internal_cidrs) : "${p[0]}-${p[1]}" => { az = p[0], cidr = p[1] } }
  region                 = var.region
  route_table_id         = aws_route_table.this["firewall-${each.value.az}"].id
  destination_cidr_block = each.value.cidr
  core_network_arn       = var.core_network_arn
  depends_on             = [aws_networkmanager_vpc_attachment.inspection]
}

# public -> IGW for the internet, -> firewall for the return path.
resource "aws_route" "public_default" {
  count                  = 2
  region                 = var.region
  route_table_id         = aws_route_table.this["public-${count.index}"].id
  destination_cidr_block = "0.0.0.0/0"
  gateway_id             = aws_internet_gateway.this.id
}

resource "aws_route" "public_return" {
  for_each               = { for p in setproduct(range(2), var.internal_cidrs) : "${p[0]}-${p[1]}" => { az = p[0], cidr = p[1] } }
  region                 = var.region
  route_table_id         = aws_route_table.this["public-${each.value.az}"].id
  destination_cidr_block = each.value.cidr
  vpc_endpoint_id        = lookup(local.firewall_endpoints, var.azs[each.value.az], null)
}

# Endpoints VPC: everything private goes back over Cloud WAN.
resource "aws_route" "endpoints_internal" {
  for_each               = { for p in setproduct(["endpoint", "resolver"], var.internal_cidrs) : "${p[0]}-${p[1]}" => { rt = p[0], cidr = p[1] } }
  region                 = var.region
  route_table_id         = aws_route_table.this[each.value.rt].id
  destination_cidr_block = each.value.cidr
  core_network_arn       = var.core_network_arn
  depends_on             = [aws_networkmanager_vpc_attachment.endpoints]
}
