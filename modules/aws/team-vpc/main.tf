# A team's private VPC: no internet gateway or NAT. Everything outside it is reached over Cloud WAN through the hub.

locals {
  azs = [for z in slice(["a", "b", "c"], 0, var.az_count) : "${var.region}${z}"]
}

resource "aws_vpc" "this" {
  region               = var.region
  ipv4_ipam_pool_id    = var.ipam_pool_id
  ipv4_netmask_length  = var.netmask_length
  enable_dns_hostnames = true
  enable_dns_support   = true
  tags                 = merge(var.tags, { Name = var.name, segment = var.segment }) # the IPAM pool requires the segment tag
}

# Nothing uses the default security group, so it allows nothing.
resource "aws_default_security_group" "this" {
  region = var.region
  vpc_id = aws_vpc.this.id
  tags   = merge(var.tags, { Name = "${var.name}-default" })
}

# A quarter of the VPC each, so a three-zone VPC keeps one quarter spare.
resource "aws_subnet" "private" {
  count             = var.az_count
  region            = var.region
  vpc_id            = aws_vpc.this.id
  cidr_block        = cidrsubnet(aws_vpc.this.cidr_block, 2, count.index)
  availability_zone = local.azs[count.index]
  tags              = merge(var.tags, { Name = "${var.name}-private-${count.index}", tier = "private" })
}

resource "aws_route_table" "private" {
  region = var.region
  vpc_id = aws_vpc.this.id
  tags   = merge(var.tags, { Name = "${var.name}-private" })
}

resource "aws_route_table_association" "private" {
  count          = var.az_count
  region         = var.region
  subnet_id      = aws_subnet.private[count.index].id
  route_table_id = aws_route_table.private.id
}

# Gateway endpoints are free and keep S3 and DynamoDB traffic in the VPC.
resource "aws_vpc_endpoint" "gateway" {
  for_each          = toset(["s3", "dynamodb"])
  region            = var.region
  vpc_id            = aws_vpc.this.id
  service_name      = "com.amazonaws.${var.region}.${each.value}"
  vpc_endpoint_type = "Gateway"
  route_table_ids   = [aws_route_table.private.id]
  tags              = merge(var.tags, { Name = "${var.name}-${each.value}" })
}

# Joins the segment named in its tag. The prod segment waits for the network team to accept it.
resource "aws_networkmanager_vpc_attachment" "this" {
  count           = var.attached ? 1 : 0
  core_network_id = var.core_network_id
  vpc_arn         = aws_vpc.this.arn
  subnet_arns     = aws_subnet.private[*].arn
  tags            = merge(var.tags, { Name = var.name, segment = var.segment })
}

# Named ranges only. The one default route is below.
resource "aws_route" "core" {
  for_each               = var.attached ? toset(var.route_cidrs) : toset([])
  region                 = var.region
  route_table_id         = aws_route_table.private.id
  destination_cidr_block = each.value
  core_network_arn       = var.core_network_arn
  depends_on             = [aws_networkmanager_vpc_attachment.this]
}

# Internet-bound traffic goes to the hub firewall, which drops all but the app's approved destinations (decision aws/0033).
resource "aws_route" "approved_egress" {
  count                  = var.attached && var.approved_egress ? 1 : 0
  region                 = var.region
  route_table_id         = aws_route_table.private.id
  destination_cidr_block = "0.0.0.0/0"
  core_network_arn       = var.core_network_arn
  depends_on             = [aws_networkmanager_vpc_attachment.this]
}

# The hub's Route 53 Profile carries the private hosted zones for the shared interface endpoints, and the forwarding rules.
resource "aws_route53profiles_association" "this" {
  count       = var.attached ? 1 : 0
  region      = var.region
  name        = var.name
  profile_id  = var.dns_profile_id
  resource_id = aws_vpc.this.id
  tags        = merge(var.tags, { Name = var.name })
}

resource "aws_flow_log" "this" {
  region               = var.region
  vpc_id               = aws_vpc.this.id
  traffic_type         = "ALL"
  log_destination_type = "s3"
  log_destination      = var.flow_log_bucket_arn
  tags                 = merge(var.tags, { Name = var.name })
}

moved {
  from = aws_networkmanager_vpc_attachment.this
  to   = aws_networkmanager_vpc_attachment.this[0]
}

moved {
  from = aws_route53profiles_association.this
  to   = aws_route53profiles_association.this[0]
}
