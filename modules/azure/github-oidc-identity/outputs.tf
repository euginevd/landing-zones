output "id" {
  description = "Managed identity resource ID."
  value       = azurerm_user_assigned_identity.this.id
}

output "client_id" {
  description = "Client ID the pipeline signs in with (ARM_CLIENT_ID)."
  value       = azurerm_user_assigned_identity.this.client_id
}

output "principal_id" {
  description = "Object ID for role assignments."
  value       = azurerm_user_assigned_identity.this.principal_id
}

output "subjects" {
  description = "Full OIDC subjects trusted."
  value       = [for c in azurerm_federated_identity_credential.github : c.subject]
}

output "roles" {
  description = "Role name by scope key."
  value       = { for k, r in azurerm_role_assignment.this : k => r.role_definition_name }
}

output "role_assignment_conditions" {
  description = "ABAC condition by role key, null where none."
  value       = { for k, r in azurerm_role_assignment.this : k => r.condition }
}
