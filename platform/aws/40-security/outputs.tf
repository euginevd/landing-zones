output "policy_ids" {
  description = "Organisation policy IDs by name. Vending attaches lz-scp-data-residency to restricted accounts."
  value       = { for k, p in aws_organizations_policy.this : k => p.id }
}

output "central_vault_arns" {
  description = "Central backup vault ARNs by region."
  value       = { for r, v in aws_backup_vault.central : r => v.arn }
}

output "backup_key_arns" {
  description = "Multi-Region backup key ARNs by region."
  value       = local.backup_key_arn
}

output "guardduty_detector_ids" {
  description = "GuardDuty detector IDs in sec-security-tooling by region."
  value       = { for r, d in aws_guardduty_detector.this : r => d.id }
}
