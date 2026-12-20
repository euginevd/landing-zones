# Interface endpoints, Resolver endpoints and forwarding rules, handed to every VPC through a Route 53 Profile.

locals {
  # Most services resolve at <service>.<region>.amazonaws.com. These don't, or have a name in front (record "*").
  endpoint_dns = { for s in var.interface_endpoints : s => lookup({
    "ecr.api"                   = { zone = "api.ecr", record = "" }
    "ecr.dkr"                   = { zone = "dkr.ecr", record = "*" }
    "bedrock-agentcore.gateway" = { zone = "gateway.bedrock-agentcore", record = "*" }
    "execute-api"               = { zone = "execute-api", record = "*" }
  }, s, { zone = s, record = "" }) }

  endpoint_subnets = [for i in range(2) : aws_subnet.this["endpoint-${i}"].id]
  resolver_subnets = [for i in range(2) : aws_subnet.this["resolver-${i}"].id]
}

resource "aws_security_group" "endpoints" {
  region      = var.region
  name        = "${local.name}-endpoints"
  description = "HTTPS to shared interface endpoints from private ranges"
  vpc_id      = aws_vpc.this["endpoints"].id
}

resource "aws_vpc_security_group_ingress_rule" "endpoints" {
  for_each          = toset(var.internal_cidrs)
  region            = var.region
  security_group_id = aws_security_group.endpoints.id
  cidr_ipv4         = each.value
  ip_protocol       = "tcp"
  from_port         = 443
  to_port           = 443
}

resource "aws_vpc_endpoint" "interface" {
  for_each            = toset(var.interface_endpoints)
  region              = var.region
  vpc_id              = aws_vpc.this["endpoints"].id
  service_name        = "com.amazonaws.${var.region}.${each.value}"
  vpc_endpoint_type   = "Interface"
  subnet_ids          = local.endpoint_subnets
  security_group_ids  = [aws_security_group.endpoints.id]
  private_dns_enabled = false
  tags                = { Name = "${local.name}-${each.value}" }
}

resource "aws_route53_zone" "endpoint" {
  for_each = toset(var.interface_endpoints)
  name     = "${local.endpoint_dns[each.value].zone}.${var.region}.amazonaws.com"
  comment  = "Shared interface endpoint for ${each.value}"
  vpc {
    vpc_id     = aws_vpc.this["endpoints"].id
    vpc_region = var.region
  }
}

resource "aws_route53_record" "endpoint" {
  for_each = toset(var.interface_endpoints)
  zone_id  = aws_route53_zone.endpoint[each.value].zone_id
  name     = local.endpoint_dns[each.value].record
  type     = "A"
  alias {
    name                   = try(aws_vpc_endpoint.interface[each.value].dns_entry[0].dns_name, "")
    zone_id                = try(aws_vpc_endpoint.interface[each.value].dns_entry[0].hosted_zone_id, "")
    evaluate_target_health = false
  }
}

resource "aws_security_group" "resolver" {
  region      = var.region
  name        = "${local.name}-resolver"
  description = "DNS to and from Route 53 Resolver endpoints"
  vpc_id      = aws_vpc.this["endpoints"].id
}

resource "aws_vpc_security_group_ingress_rule" "resolver" {
  for_each          = { for p in setproduct(var.internal_cidrs, ["tcp", "udp"]) : "${p[0]}-${p[1]}" => { cidr = p[0], proto = p[1] } }
  region            = var.region
  security_group_id = aws_security_group.resolver.id
  cidr_ipv4         = each.value.cidr
  ip_protocol       = each.value.proto
  from_port         = 53
  to_port           = 53
}

resource "aws_vpc_security_group_egress_rule" "resolver" {
  for_each          = { for p in setproduct(var.internal_cidrs, ["tcp", "udp"]) : "${p[0]}-${p[1]}" => { cidr = p[0], proto = p[1] } }
  region            = var.region
  security_group_id = aws_security_group.resolver.id
  cidr_ipv4         = each.value.cidr
  ip_protocol       = each.value.proto
  from_port         = 53
  to_port           = 53
}

resource "aws_route53_resolver_endpoint" "this" {
  for_each               = toset(["INBOUND", "OUTBOUND"])
  region                 = var.region
  name                   = "${local.name}-${lower(each.value)}"
  direction              = each.value
  resolver_endpoint_type = "IPV4"
  security_group_ids     = [aws_security_group.resolver.id]
  dynamic "ip_address" {
    for_each = local.resolver_subnets
    content {
      subnet_id = ip_address.value
    }
  }
}

resource "aws_route53_resolver_rule" "forward" {
  for_each             = var.dns_forwarders
  region               = var.region
  name                 = "${local.name}-${replace(each.key, ".", "-")}"
  domain_name          = each.key
  rule_type            = "FORWARD"
  resolver_endpoint_id = aws_route53_resolver_endpoint.this["OUTBOUND"].id
  dynamic "target_ip" {
    for_each = each.value
    content {
      ip = target_ip.value
    }
  }
}

resource "aws_route53profiles_profile" "this" {
  region = var.region
  name   = "${local.name}-dns"
}

resource "aws_route53profiles_resource_association" "zones" {
  for_each     = aws_route53_zone.endpoint
  region       = var.region
  name         = "zone-${replace(each.key, ".", "-")}"
  profile_id   = aws_route53profiles_profile.this.id
  resource_arn = each.value.arn
}

resource "aws_route53profiles_resource_association" "rules" {
  for_each     = aws_route53_resolver_rule.forward
  region       = var.region
  name         = "rule-${replace(each.key, ".", "-")}"
  profile_id   = aws_route53profiles_profile.this.id
  resource_arn = each.value.arn
}

resource "aws_ram_resource_share" "dns" {
  region                    = var.region
  name                      = "${local.name}-dns-profile"
  allow_external_principals = false
}

resource "aws_ram_resource_association" "dns" {
  region             = var.region
  resource_share_arn = aws_ram_resource_share.dns.arn
  resource_arn       = aws_route53profiles_profile.this.arn
}

resource "aws_ram_principal_association" "dns" {
  region             = var.region
  resource_share_arn = aws_ram_resource_share.dns.arn
  principal          = var.org_arn
}
