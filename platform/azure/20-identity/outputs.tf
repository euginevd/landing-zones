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

output "break_glass_group" {
  description = "Emergency access group: its members and whether it is role-assignable."
  value       = { name = azuread_group.break_glass.display_name, members = azuread_group.break_glass.members, role_assignable = azuread_group.break_glass.assignable_to_role }
}

output "passkey_policy" {
  description = "Passkey (FIDO2) method policy: state, targets with their profiles, exclusions and profiles."
  value = {
    state    = msgraph_update_resource.passkey_policy.body.state
    targets  = { for t in msgraph_update_resource.passkey_policy.body.includeTargets : t.id => t.allowedPasskeyProfiles }
    excluded = [for t in msgraph_update_resource.passkey_policy.body.excludeTargets : t.id]
    profiles = { for p in msgraph_update_resource.passkey_policy.body.passkeyProfiles : p.id => { types = p.passkeyTypes, attestation = p.attestationEnforcement } }
  }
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
