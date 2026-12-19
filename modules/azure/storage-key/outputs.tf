output "key_id" {
  description = "Versionless key ID, so the account follows each rotation."
  value       = azurerm_key_vault_key.this.versionless_id
  depends_on  = [azurerm_role_assignment.this]
}

output "identity_id" {
  description = "Identity the storage account uses to reach the key."
  value       = azurerm_user_assigned_identity.this.id
}

output "key_vault_id" {
  description = "Vault holding the key, for its private endpoint."
  value       = azurerm_key_vault.this.id
}
