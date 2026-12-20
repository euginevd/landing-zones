output "state_backend" {
  description = "Backend settings for every other Azure folder."
  value       = module.state.backend_config
}

output "state_protection" {
  description = "State storage protections."
  value       = module.state.protection
}

output "plan_identity" {
  description = "Plan identity: client ID and trusted subjects. Set as AZURE_PLAN_CLIENT_ID."
  value       = { client_id = module.plan.client_id, principal_id = module.plan.principal_id, subjects = module.plan.subjects, roles = module.plan.roles }
}

output "deploy_identity" {
  description = "Deploy identity: client ID and trusted subjects. Set as AZURE_DEPLOY_CLIENT_ID."
  value       = { client_id = module.deploy.client_id, principal_id = module.deploy.principal_id, subjects = module.deploy.subjects, roles = module.deploy.roles }
}

output "private_endpoint_targets" {
  description = "Stores and vaults that 50-network gives a private endpoint: name => resource ID and subresource."
  value = {
    st-state = { id = module.state.storage_account_id, subresource = "blob" }
    kv-state = { id = module.state.key_vault_id, subresource = "vault" }
  }
}

output "deploy_grantable_roles" {
  description = "Roles the deploy identity's RBAC admin condition lets it grant, by name."
  value       = local.deploy_grantable_roles
}
