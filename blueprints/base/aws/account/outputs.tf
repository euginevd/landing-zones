output "account_id" {
  description = "The vended account."
  value       = module.account.account_id
}

output "account_name" {
  description = "Account name."
  value       = module.account.account_name
}

output "execution_role_arn" {
  description = "Role used to baseline the new account."
  value       = module.account.execution_role_arn
}

output "readonly_group" {
  description = "Entra group with read-only console access."
  value       = local.readonly_grp
}

output "tags" {
  description = "Mandatory tags for the account's resources."
  value       = module.tags.tags
}

output "parent_id" {
  description = "OU the account sits in; a registered OU means Control Tower enrols it."
  value       = module.account.parent_id
}
