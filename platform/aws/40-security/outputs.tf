output "policy_ids" {
  description = "Organisation policy IDs by name. Vending attaches lz-scp-data-residency to restricted accounts."
  value       = { for k, p in aws_organizations_policy.this : k => p.id }
}

output "budget_action_role_arn" {
  description = "Role AWS Budgets uses to put the AI kill switch on an account that has spent its budget."
  value       = aws_iam_role.budget_action.arn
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

output "bedrock_guardrail" {
  description = "Org-wide Bedrock guardrail and the version the Bedrock policy enforces."
  value = {
    arn     = aws_bedrock_guardrail.default.guardrail_arn
    version = aws_bedrock_guardrail_version.default.version
  }
}

output "agent_registry_arn" {
  description = "Agent Registry in infra-ai-platform: the fleet view of every agent."
  value       = aws_agentregistry_registry.agents.registry_arn
}

output "airgap_vault" {
  description = "Air-gapped vault in Melbourne for tier-critical copies."
  value       = { name = local.airgap_vault, region = local.airgap_region, mpa = var.mpa_approval_team_arn != null }
}

output "evidence_custody" {
  description = "Chain of custody: the signing key, the read trail and the queue Sentinel's AWS S3 connector reads."
  value = {
    signing_key_arn   = aws_kms_key.custody.arn
    signing_key_alias = aws_kms_alias.custody.name
    read_trail        = aws_cloudtrail.evidence_reads.name
    read_queue_url    = aws_sqs_queue.evidence_reads.id
  }
}
