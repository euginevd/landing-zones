output "deploy_role_arn" {
  description = "Deploy role, trusted only by the team's repo and environment."
  value       = module.pipeline_roles.deploy_role_arn
}

output "plan_role_arn" {
  description = "Read-only plan role for pull requests."
  value       = module.pipeline_roles.plan_role_arn
}

output "kms_key_arn" {
  description = "Workload KMS key in the primary region."
  value       = aws_kms_key.this.arn
}

output "state_bucket" {
  description = "The team's own Terraform state bucket."
  value       = module.state.bucket
}
