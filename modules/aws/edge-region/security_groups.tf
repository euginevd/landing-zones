# Reference security groups live in an empty VPC in the admin account; Firewall Manager copies or audits against them.

resource "aws_vpc" "reference" {
  region     = var.region
  cidr_block = "192.168.255.0/28"
  tags       = { Name = "lz-${var.region_code}-fms-reference" }
}

resource "aws_default_security_group" "reference" {
  region = var.region
  vpc_id = aws_vpc.reference.id
}

# Any in-scope rule that falls inside this group's rules is flagged.
resource "aws_security_group" "audit_open" {
  region      = var.region
  name        = "lz-${var.region_code}-audit-open"
  description = "Rules no security group may have: anything open to the internet"
  vpc_id      = aws_vpc.reference.id
}

resource "aws_vpc_security_group_ingress_rule" "audit_open" {
  for_each          = { ipv4 = "0.0.0.0/0", ipv6 = "::/0" }
  region            = var.region
  security_group_id = aws_security_group.audit_open.id
  cidr_ipv4         = each.key == "ipv4" ? each.value : null
  cidr_ipv6         = each.key == "ipv6" ? each.value : null
  ip_protocol       = "-1"
}

resource "aws_security_group" "baseline" {
  region      = var.region
  name        = "lz-${var.region_code}-baseline"
  description = "Common baseline: HTTPS to private ranges, including shared endpoints"
  vpc_id      = aws_vpc.reference.id
}

resource "aws_vpc_security_group_egress_rule" "baseline" {
  region            = var.region
  security_group_id = aws_security_group.baseline.id
  cidr_ipv4         = "10.0.0.0/8"
  ip_protocol       = "tcp"
  from_port         = 443
  to_port           = 443
}

resource "aws_fms_policy" "sg_audit" {
  region                = var.region
  name                  = "lz-${var.region_code}-sg-audit"
  description           = "Flag security group rules open to the internet"
  resource_type_list    = ["AWS::EC2::SecurityGroup"]
  exclude_resource_tags = false
  remediation_enabled   = false
  include_map {
    orgunit = [var.root_id]
  }
  security_service_policy_data {
    type = "SECURITY_GROUPS_CONTENT_AUDIT"
    managed_service_data = jsonencode({
      type                = "SECURITY_GROUPS_CONTENT_AUDIT"
      securityGroups      = [{ id = aws_security_group.audit_open.id }]
      securityGroupAction = { type = "DENY" }
    })
  }
}

resource "aws_fms_policy" "sg_common" {
  region                = var.region
  name                  = "lz-${var.region_code}-sg-common"
  description           = "Attach the baseline security group to instances"
  resource_type_list    = ["AWS::EC2::Instance", "AWS::EC2::NetworkInterface"]
  exclude_resource_tags = false
  remediation_enabled   = true
  include_map {
    orgunit = [var.root_id]
  }
  security_service_policy_data {
    type = "SECURITY_GROUPS_COMMON"
    managed_service_data = jsonencode({
      type                                     = "SECURITY_GROUPS_COMMON"
      securityGroups                           = [{ id = aws_security_group.baseline.id }]
      revertManualSecurityGroupChanges         = true
      exclusiveResourceSecurityGroupManagement = false
      applyToAllEC2InstanceENIs                = false
      includeSharedVPC                         = true
    })
  }
}
