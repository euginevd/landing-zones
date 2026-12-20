output "account_id" {
  description = "New account ID."
  value       = terraform_data.account_id.output
}

output "account_name" {
  description = "Account name."
  value       = var.name
}

output "execution_role_arn" {
  description = "Role the pipeline assumes for the account's first baseline."
  value       = terraform_data.account_id.output == null ? null : "arn:aws:iam::${terraform_data.account_id.output}:role/AWSControlTowerExecution"
}

output "parent_id" {
  description = "OU the account sits in."
  value       = one(aws_organizations_account.this[*].parent_id)
}
