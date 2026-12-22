# Two cloud-only emergency accounts (docs/spec/identity.md section 5): not federated, signing in with hardware passkeys from the safes.
locals {
  break_glass = toset(["bg-01", "bg-02"])
  # Built-in Global Administrator role template.
  global_admin_role = "62e90394-69f5-4237-9190-012177145e10"
  # Built-in phishing-resistant MFA authentication strength.
  phishing_resistant = "/policies/authenticationStrengthPolicies/00000000-0000-0000-0000-000000000004"
  # Passkey profiles: Microsoft's default for everyone, and attested hardware keys for break-glass.
  default_passkey_profile     = "00000000-0000-0000-0000-000000000001"
  break_glass_passkey_profile = "00000000-0000-0000-0000-0000000000b9"
}

resource "azuread_user" "break_glass" {
  for_each                    = local.break_glass
  user_principal_name         = "${each.key}@${var.initial_domain}"
  display_name                = "Break-glass ${each.key}"
  account_enabled             = true
  disable_password_expiration = true
  show_in_address_list        = false
  lifecycle {
    ignore_changes = [password]
  }
}

resource "azuread_directory_role_assignment" "break_glass" {
  for_each            = local.break_glass
  role_id             = local.global_admin_role
  principal_object_id = azuread_user.break_glass[each.key].object_id
}

# Microsoft's dedicated emergency access group; role-assignable, so only privileged admins change its members.
resource "azuread_group" "break_glass" {
  display_name            = "cld-break-glass"
  description             = "The two emergency access accounts. Passkey target; see docs/runbooks/break-glass.md."
  security_enabled        = true
  assignable_to_role      = true
  prevent_duplicate_names = true
  members                 = [for u in azuread_user.break_glass : u.object_id]
}

# Passkey (FIDO2) method policy, tenant-wide (decision 0077). The keys themselves are registered by hand.
resource "msgraph_update_resource" "passkey_policy" {
  url = "policies/authenticationMethodsPolicy/authenticationMethodConfigurations/fido2"
  body = {
    "@odata.type"                    = "#microsoft.graph.fido2AuthenticationMethodConfiguration"
    state                            = "enabled"
    isSelfServiceRegistrationAllowed = true
    includeTargets = [
      { targetType = "group", id = "all_users", isRegistrationRequired = false, allowedPasskeyProfiles = [local.default_passkey_profile] },
      { targetType = "group", id = azuread_group.break_glass.object_id, isRegistrationRequired = false, allowedPasskeyProfiles = [local.break_glass_passkey_profile] },
    ]
    excludeTargets = []
    passkeyProfiles = [
      {
        id                     = local.default_passkey_profile
        name                   = "Default passkey profile"
        passkeyTypes           = "deviceBound,synced"
        attestationEnforcement = "disabled"
        keyRestrictions        = { isEnforced = false, enforcementType = "allow", aaGuids = [] }
      },
      {
        id                     = local.break_glass_passkey_profile
        name                   = "Break-glass hardware keys"
        passkeyTypes           = "deviceBound"
        attestationEnforcement = "registrationOnly"
        keyRestrictions        = { isEnforced = false, enforcementType = "allow", aaGuids = [] }
      },
    ]
  }
}

resource "azuread_conditional_access_policy" "phishing_resistant_mfa" {
  display_name = "CA001 Require phishing-resistant MFA"
  state        = var.ca_state
  conditions {
    client_app_types = ["all"]
    applications {
      included_applications = ["All"]
    }
    users {
      included_users = ["All"]
      excluded_users = [for u in azuread_user.break_glass : u.object_id]
    }
  }
  grant_controls {
    operator                          = "OR"
    authentication_strength_policy_id = local.phishing_resistant
  }
}

resource "azuread_conditional_access_policy" "block_legacy_auth" {
  display_name = "CA002 Block legacy authentication"
  state        = var.ca_state
  conditions {
    client_app_types = ["exchangeActiveSync", "other"]
    applications {
      included_applications = ["All"]
    }
    users {
      included_users = ["All"]
      excluded_users = [for u in azuread_user.break_glass : u.object_id]
    }
  }
  grant_controls {
    operator          = "OR"
    built_in_controls = ["block"]
  }
}
