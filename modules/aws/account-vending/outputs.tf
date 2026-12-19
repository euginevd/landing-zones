output "account_id" {
  description = "New account ID."
  value       = aws_organizations_account.this.id
}

output "account_name" {
  description = "Account name."
  value       = aws_organizations_account.this.name
}

output "execution_role_arn" {
  description = "Role the pipeline assumes for the account's first baseline."
  value       = "arn:aws:iam::${aws_organizations_account.this.id}:role/AWSControlTowerExecution"
}

output "parent_id" {
  description = "OU the account sits in."
  value       = aws_organizations_account.this.parent_id
}
