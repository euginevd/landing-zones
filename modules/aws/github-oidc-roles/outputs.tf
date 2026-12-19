output "plan_role_arn" {
  description = "Read-only plan role ARN."
  value       = aws_iam_role.plan.arn
}

output "deploy_role_arn" {
  description = "Deploy role ARN."
  value       = aws_iam_role.deploy.arn
}

output "plan_role_name" {
  description = "Read-only plan role name."
  value       = aws_iam_role.plan.name
}

output "deploy_role_name" {
  description = "Deploy role name."
  value       = aws_iam_role.deploy.name
}

output "oidc_provider_arn" {
  description = "GitHub OIDC provider ARN."
  value       = local.provider_arn
}
