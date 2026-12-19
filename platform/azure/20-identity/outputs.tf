output "platform_roles" {
  description = "Role, scope and group for each platform role assignment."
  value       = { for k, r in azurerm_role_assignment.platform : k => { role = r.role_definition_name, scope = r.scope, group = local.platform_roles[k].group } }
}

output "break_glass_object_ids" {
  description = "Break-glass account object IDs, for the Sentinel sign-in alert in 30-logging."
  value       = [for u in azuread_user.break_glass : u.object_id]
}

output "break_glass_upns" {
  description = "Break-glass sign-in names."
  value       = [for u in azuread_user.break_glass : u.user_principal_name]
}

output "conditional_access" {
  description = "Conditional access policies and who they leave out."
  value = {
    for p in [azuread_conditional_access_policy.phishing_resistant_mfa, azuread_conditional_access_policy.block_legacy_auth] :
    p.display_name => { state = p.state, excluded_users = p.conditions[0].users[0].excluded_users }
  }
}

output "domain_services" {
  description = "Entra Domain Services settings, or null when disabled."
  value = var.domain_services.enabled ? {
    id      = azurerm_active_directory_domain_service.this[0].id
    vnet_id = azurerm_virtual_network.identity[0].id
    trust   = azurerm_active_directory_domain_service_trust.onprem[0].trusted_domain_fqdn
    ntlm_v1 = azurerm_active_directory_domain_service.this[0].security[0].ntlm_v1_enabled
    tls_v1  = azurerm_active_directory_domain_service.this[0].security[0].tls_v1_enabled
    rc4     = azurerm_active_directory_domain_service.this[0].security[0].kerberos_rc4_encryption_enabled
    range   = local.ds_range
  } : null
}
