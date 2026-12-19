# Firewall Manager policies for one region, run from sec-security-tooling (docs/spec/aws.md section 7).

locals {
  scope = { orgunit = [var.root_id] }

  waf_data = {
    type = "WAFV2"
    preProcessRuleGroups = [for i, g in var.waf_managed_rule_groups : {
      ruleGroupType              = "ManagedRuleGroup"
      managedRuleGroupIdentifier = { vendorName = "AWS", managedRuleGroupName = g, version = null }
      overrideAction             = { type = "NONE" }
      excludeRules               = []
      ruleGroupArn               = null
      sampledRequestsEnabled     = true
    }]
    postProcessRuleGroups                   = []
    defaultAction                           = { type = "ALLOW" }
    overrideCustomerWebACLAssociation       = true
    sampledRequestsEnabledForDefaultActions = true
    optimizeUnassociatedWebACL              = true
  }
}

resource "aws_fms_policy" "waf" {
  region                             = var.region
  name                               = "lz-${var.region_code}-waf"
  description                        = "WAF with AWS managed rules on every ALB and API Gateway stage"
  resource_type_list                 = ["AWS::ElasticLoadBalancingV2::LoadBalancer", "AWS::ApiGateway::Stage"]
  exclude_resource_tags              = false
  remediation_enabled                = true
  delete_unused_fm_managed_resources = true
  include_map {
    orgunit = local.scope.orgunit
  }
  security_service_policy_data {
    type                 = "WAFV2"
    managed_service_data = jsonencode(local.waf_data)
  }
}

resource "aws_fms_policy" "shield" {
  region                = var.region
  name                  = "lz-${var.region_code}-shield"
  description           = "Shield Advanced on critical internet-facing resources"
  resource_type_list    = ["AWS::ElasticLoadBalancingV2::LoadBalancer", "AWS::ElasticLoadBalancing::LoadBalancer", "AWS::EC2::EIP"]
  resource_tags         = var.critical_tag
  exclude_resource_tags = false
  remediation_enabled   = true
  include_map {
    orgunit = local.scope.orgunit
  }
  security_service_policy_data {
    type                 = "SHIELD_ADVANCED"
    managed_service_data = jsonencode({ type = "SHIELD_ADVANCED" })
  }
}

resource "aws_fms_policy" "waf_cloudfront" {
  count                              = var.include_cloudfront ? 1 : 0
  region                             = "us-east-1"
  name                               = "lz-global-waf-cloudfront"
  description                        = "WAF with AWS managed rules on every CloudFront distribution"
  resource_type                      = "AWS::CloudFront::Distribution"
  exclude_resource_tags              = false
  remediation_enabled                = true
  delete_unused_fm_managed_resources = true
  include_map {
    orgunit = local.scope.orgunit
  }
  security_service_policy_data {
    type                 = "WAFV2"
    managed_service_data = jsonencode(local.waf_data)
  }
}

resource "aws_fms_policy" "shield_cloudfront" {
  count                 = var.include_cloudfront ? 1 : 0
  region                = "us-east-1"
  name                  = "lz-global-shield-cloudfront"
  description           = "Shield Advanced with automatic L7 mitigation on critical CloudFront distributions"
  resource_type         = "AWS::CloudFront::Distribution"
  resource_tags         = var.critical_tag
  exclude_resource_tags = false
  remediation_enabled   = true
  include_map {
    orgunit = local.scope.orgunit
  }
  security_service_policy_data {
    type = "SHIELD_ADVANCED"
    managed_service_data = jsonencode({
      type                           = "SHIELD_ADVANCED"
      automaticResponseConfiguration = { automaticResponseStatus = "ENABLED", automaticResponseAction = "COUNT" }
      overrideCustomerWebaclClassic  = false
    })
  }
}
