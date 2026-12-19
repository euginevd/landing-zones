# Two cloud-only emergency accounts (docs/spec/identity.md section 5): not federated, passkeys in a safe, password in BeyondTrust.
locals {
  break_glass = toset(["bg-01", "bg-02"])
  # Built-in Global Administrator role template.
  global_admin_role = "62e90394-69f5-4237-9190-012177145e10"
  # Built-in phishing-resistant MFA authentication strength.
  phishing_resistant = "/policies/authenticationStrengthPolicies/00000000-0000-0000-0000-000000000004"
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
