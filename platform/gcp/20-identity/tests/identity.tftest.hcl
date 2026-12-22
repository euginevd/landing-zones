mock_provider "google" {
  source = "../../../tests/modules/mocks/google"
}

# Step 3 done when: each group signs in with exactly its access, and admin roles expire on their own.
run "identity" {
  command = apply
  variables {
    managed_ad = { enabled = true }
  }
  override_data {
    target = data.google_secret_manager_secret_version.trust[0]
    values = { secret_data = "mock-not-a-secret" }
  }
  assert {
    condition     = output.sso_profile == "https://sts.windows.net/00000000-0000-0000-0000-00000000a7e0/"
    error_message = "Sign-in goes through the group's Entra tenant."
  }
  assert {
    condition = alltrue(flatten([for g, roles in output.standing_roles : [for r in roles :
    !contains(["roles/owner", "roles/editor", "roles/resourcemanager.organizationAdmin"], r)]]))
    error_message = "No group holds a standing admin role."
  }
  assert {
    condition     = alltrue([for e in values(output.entitlements) : tonumber(trimsuffix(e.duration, "s")) <= 14400])
    error_message = "Admin grants expire within four hours."
  }
  assert {
    condition     = output.managed_ad.trust == "BIDIRECTIONAL" && google_active_directory_domain_trust.onprem[0].selective_authentication
    error_message = "Managed AD trusts on-premises with selective authentication."
  }
}
