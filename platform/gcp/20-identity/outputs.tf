output "sso_profile" {
  description = "The Entra SAML profile."
  value       = google_cloud_identity_inbound_saml_sso_profile.entra.idp_config[0].entity_id
}

output "standing_roles" {
  description = "Group => standing org roles."
  value       = local.standing
}

output "entitlements" {
  description = "Just-in-time entitlements: group, roles and maximum duration."
  value       = { for k, e in google_privileged_access_manager_entitlement.this : k => { group = one(e.eligible_users).principals, duration = e.max_request_duration, roles = local.entitlements[k].roles } }
}

output "break_glass_accounts" {
  description = "Break-glass super admins, whose sign-ins alert (30-logging)."
  value       = var.break_glass_accounts
}

output "break_glass_passkeys" {
  description = "Passkey setting on the break-glass OU: where it applies and which passkeys count."
  value = {
    org_unit = one(google_cloud_identity_policy.break_glass_passkeys.policy_query).org_unit
    setting  = one(google_cloud_identity_policy.break_glass_passkeys.setting).type
    allowed  = jsondecode(one(google_cloud_identity_policy.break_glass_passkeys.setting).value_json).allowed_passkeys_type
  }
}

output "managed_ad" {
  description = "Managed AD domain, if enabled."
  value       = var.managed_ad.enabled ? { domain = google_active_directory_domain.this[0].domain_name, trust = google_active_directory_domain_trust.onprem[0].trust_direction } : null
}
