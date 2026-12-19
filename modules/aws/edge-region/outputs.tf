output "policy_ids" {
  description = "Firewall Manager policy name => ID."
  value = merge(
    { for p in [aws_fms_policy.waf, aws_fms_policy.shield, aws_fms_policy.sg_audit, aws_fms_policy.sg_common, aws_fms_policy.dns_firewall] : p.name => p.id },
    { for p in concat(aws_fms_policy.waf_cloudfront, aws_fms_policy.shield_cloudfront) : p.name => p.id },
  )
}

output "dns_firewall_rule_group_id" {
  description = "DNS Firewall rule group applied to every VPC."
  value       = aws_route53_resolver_firewall_rule_group.this.id
}
