mock_provider "aws" {
  source = "../../../tests/modules/mocks/aws"
}

variables {
  region             = "ap-southeast-2"
  region_code        = "syd"
  root_id            = "r-abcd"
  include_cloudfront = true
}

# Done when: a new load balancer gets a WAF automatically...
run "new_load_balancer_gets_waf" {
  command = plan

  assert {
    condition     = contains(aws_fms_policy.waf.resource_type_list, "AWS::ElasticLoadBalancingV2::LoadBalancer")
    error_message = "The WAF policy must cover Application Load Balancers."
  }
  assert {
    condition     = aws_fms_policy.waf.remediation_enabled
    error_message = "WAF must be applied automatically, not just reported."
  }
  assert {
    condition     = one(aws_fms_policy.waf.include_map).orgunit == toset(["r-abcd"])
    error_message = "Scoping to the root covers accounts vended later."
  }
  assert {
    condition     = length(jsondecode(aws_fms_policy.waf.security_service_policy_data[0].managed_service_data).preProcessRuleGroups) == 4
    error_message = "The web ACL must carry the AWS managed rule groups."
  }
  assert {
    condition     = aws_fms_policy.waf_cloudfront[0].region == "us-east-1"
    error_message = "CloudFront policies live in us-east-1."
  }
}

# ...and an open security group gets flagged.
run "open_security_group_flagged" {
  command = apply

  assert {
    condition     = aws_fms_policy.sg_audit.security_service_policy_data[0].type == "SECURITY_GROUPS_CONTENT_AUDIT" && jsondecode(aws_fms_policy.sg_audit.security_service_policy_data[0].managed_service_data).securityGroupAction.type == "DENY"
    error_message = "The audit policy must flag rules matching the open reference group."
  }
  assert {
    condition     = aws_vpc_security_group_ingress_rule.audit_open["ipv4"].cidr_ipv4 == "0.0.0.0/0" && aws_vpc_security_group_ingress_rule.audit_open["ipv4"].ip_protocol == "-1"
    error_message = "The reference group must describe 'open to the internet'."
  }
}

run "shield_and_dns" {
  command = plan

  assert {
    condition     = aws_fms_policy.shield.resource_tags["criticality"] == "critical"
    error_message = "Shield Advanced covers the critical tier."
  }
  assert {
    condition     = aws_fms_policy.dns_firewall.resource_type == "AWS::EC2::VPC" && aws_fms_policy.dns_firewall.remediation_enabled
    error_message = "DNS Firewall must be on every VPC."
  }
}

run "regional_only" {
  command = plan
  variables {
    include_cloudfront = false
  }
  assert {
    condition     = length(aws_fms_policy.waf_cloudfront) == 0
    error_message = "Only the home region creates CloudFront policies."
  }
}
