mock_provider "azuread" {
  source = "../../../tests/modules/mocks/azuread"
}

run "platform_groups_are_just_in_time" {
  command = apply
  assert {
    condition     = toset(keys(output.platform_groups)) == toset(["cld-platform-admin", "cld-sre", "cld-cloudops", "cld-security", "cld-auditors"])
    error_message = "The five fixed platform groups must exist."
  }
  # Admin access expires on its own: activation is capped at four hours, with MFA.
  assert {
    condition     = alltrue([for p in azuread_group_role_management_policy.this : p.activation_rules[0].maximum_duration == "PT4H" && p.activation_rules[0].require_multifactor_authentication])
    error_message = "Admin activation must be time-boxed with MFA."
  }
  assert {
    condition     = azuread_group_role_management_policy.this["cld-platform-admin"].activation_rules[0].require_approval
    error_message = "Platform admin activation must be approved."
  }
  assert {
    condition     = alltrue([for p in azuread_group_role_management_policy.this : p.active_assignment_rules[0].expiration_required])
    error_message = "No permanent active assignments."
  }
}

run "pipeline_app_can_only_create_groups" {
  command = apply
  assert {
    condition     = length(azuread_application.groups.required_resource_access) == 1 && length(one(azuread_application.groups.required_resource_access).resource_access) == 1
    error_message = "The group-management app may hold one permission only."
  }
  assert {
    condition     = azuread_app_role_assignment.group_create.app_role_id == "bf7b1a76-6e77-406b-b258-bf5c7720e98f"
    error_message = "The one permission must be Group.Create."
  }
  assert {
    condition     = azuread_application_federated_identity_credential.main.subject == "repo:euginevd/landing-zones:ref:refs/heads/main"
    error_message = "The app must trust only this repo's main branch, with no secret."
  }
}
