# DNS Firewall on every VPC: a custom block list plus DNS Firewall Advanced (DGA and tunnelling).

resource "aws_route53_resolver_firewall_domain_list" "blocked" {
  region  = var.region
  name    = "lz-${var.region_code}-blocked"
  domains = var.blocked_domains
}

resource "aws_route53_resolver_firewall_rule_group" "this" {
  region = var.region
  name   = "lz-${var.region_code}-dns-firewall"
}

resource "aws_route53_resolver_firewall_rule" "blocked" {
  region                  = var.region
  name                    = "block-listed"
  firewall_rule_group_id  = aws_route53_resolver_firewall_rule_group.this.id
  firewall_domain_list_id = aws_route53_resolver_firewall_domain_list.blocked.id
  priority                = 100
  action                  = "BLOCK"
  block_response          = "NXDOMAIN"
}

resource "aws_route53_resolver_firewall_rule" "advanced" {
  for_each               = { DGA = 200, DNS_TUNNELING = 210 }
  region                 = var.region
  name                   = "block-${lower(each.key)}"
  firewall_rule_group_id = aws_route53_resolver_firewall_rule_group.this.id
  dns_threat_protection  = each.key
  confidence_threshold   = "HIGH"
  priority               = each.value
  action                 = "BLOCK"
  block_response         = "NXDOMAIN"
}

resource "aws_fms_policy" "dns_firewall" {
  region                = var.region
  name                  = "lz-${var.region_code}-dns-firewall"
  description           = "DNS Firewall rule group on every VPC"
  resource_type         = "AWS::EC2::VPC"
  exclude_resource_tags = false
  remediation_enabled   = true
  include_map {
    orgunit = [var.root_id]
  }
  security_service_policy_data {
    type = "DNS_FIREWALL"
    managed_service_data = jsonencode({
      type                  = "DNS_FIREWALL"
      preProcessRuleGroups  = [{ ruleGroupId = aws_route53_resolver_firewall_rule_group.this.id, priority = 10 }]
      postProcessRuleGroups = []
    })
  }
}
