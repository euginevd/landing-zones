output "organization_id" {
  description = "AWS Organizations ID."
  value       = aws_organizations_organization.this.id
}

output "root_id" {
  description = "Organization root ID."
  value       = aws_organizations_organization.this.roots[0].id
}

output "security_ou_id" {
  description = "Security OU, created here for Control Tower."
  value       = aws_organizations_organizational_unit.security.id
}

output "core_account_ids" {
  description = "Account IDs of the Control Tower shared accounts and backup accounts."
  value       = { for k, a in aws_organizations_account.core : k => a.id }
}

output "landing_zone_arn" {
  description = "Control Tower landing zone ARN."
  value       = aws_controltower_landing_zone.this.arn
}

output "state_backend" {
  description = "Backend settings for every other folder."
  value       = module.state.backend_config
}

output "plan_role_arn" {
  description = "Read-only plan role for pull requests."
  value       = module.pipeline.plan_role_arn
}

output "deploy_role_arn" {
  description = "Deploy role for main."
  value       = module.pipeline.deploy_role_arn
}

output "oidc_provider_arn" {
  description = "GitHub OIDC provider in the management account."
  value       = module.pipeline.oidc_provider_arn
}
