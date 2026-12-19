variable "region" {
  description = "AWS region these Firewall Manager policies cover."
  type        = string
}

variable "region_code" {
  description = "Short region code used in names."
  type        = string
}

variable "root_id" {
  description = "Organisation root ID; policies scope to the root so later accounts are covered too."
  type        = string
}

variable "include_cloudfront" {
  description = "Also create the CloudFront (global, us-east-1) WAF and Shield policies. Set once, in the home region."
  type        = bool
  default     = false
}

variable "waf_managed_rule_groups" {
  description = "AWS managed rule groups in every web ACL, in order."
  type        = list(string)
  default = [
    "AWSManagedRulesAmazonIpReputationList",
    "AWSManagedRulesCommonRuleSet",
    "AWSManagedRulesKnownBadInputsRuleSet",
    "AWSManagedRulesSQLiRuleSet",
  ]
}

variable "blocked_domains" {
  description = "Domains blocked by DNS Firewall in every VPC, on top of DNS Firewall Advanced protections."
  type        = list(string)
  default     = ["*.onion", "*.ngrok.io", "*.ngrok-free.app", "*.trycloudflare.com"]
}

variable "critical_tag" {
  description = "Tag that puts an internet-facing resource under Shield Advanced."
  type        = map(string)
  default     = { criticality = "critical" }
}
