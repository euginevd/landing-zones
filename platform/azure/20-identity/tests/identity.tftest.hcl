mock_provider "azurerm" {
  source = "../../../tests/modules/mocks/azurerm"
}
mock_provider "azuread" {
  source = "../../../tests/modules/mocks/azuread"
}
mock_provider "msgraph" {
  source = "../../../tests/modules/mocks/msgraph"
}

# Distinct object IDs, so the group test sees both accounts.
override_resource {
  target = azuread_user.break_glass["bg-02"]
  values = { object_id = "00000000-0000-0000-0000-000000000022" }
}

run "identity" {
  command = apply

  # Platform groups hold roles only through PIM; nobody but admins can write, and only for a few hours.
  assert {
    condition     = alltrue([for k, r in output.platform_roles : !contains(["Owner", "User Access Administrator"], r.role)])
    error_message = "The pipeline never grants Owner or User Access Administrator; the admin Owner grant is in 00-bootstrap (#220)."
  }
  assert {
    condition     = alltrue([for k, r in output.platform_roles : r.role == "Reader" || r.role == "Security Reader" if r.group == "cld-auditors"])
    error_message = "Auditors are read-only."
  }

  # Break-glass: two cloud-only accounts, left out of every conditional access policy.
  assert {
    condition     = length(output.break_glass_upns) == 2 && alltrue([for u in output.break_glass_upns : endswith(u, ".onmicrosoft.com")])
    error_message = "Two cloud-only break-glass accounts are required."
  }
  assert {
    condition     = alltrue([for p in output.conditional_access : length(p.excluded_users) == 2 && p.state == "enabled"])
    error_message = "Every CA policy is on and excludes both break-glass accounts."
  }

  # Break-glass signs in with a hardware passkey from the safe, so nothing comes out of the PAM vault (#221).
  assert {
    condition     = length(output.break_glass_group.members) == 2 && output.break_glass_group.role_assignable
    error_message = "The role-assignable cld-break-glass group holds both break-glass accounts."
  }
  assert {
    condition     = output.passkey_policy.state == "enabled" && length(output.passkey_policy.excluded) == 0
    error_message = "Passkeys are on and nobody, break-glass included, is excluded from them."
  }
  assert {
    condition     = contains(keys(output.passkey_policy.targets), "00000000-0000-0000-0000-000000000001") && contains(keys(output.passkey_policy.targets), "all_users")
    error_message = "The passkey policy targets the break-glass group as well as all users."
  }
  assert {
    condition = length(output.passkey_policy.targets["00000000-0000-0000-0000-000000000001"]) == 1 && alltrue([for p in output.passkey_policy.targets["00000000-0000-0000-0000-000000000001"] :
    output.passkey_policy.profiles[p].types == "deviceBound" && output.passkey_policy.profiles[p].attestation == "registrationOnly"])
    error_message = "Break-glass passkeys are attested, device-bound hardware keys."
  }

  # Domain services: hardened, trusting on-premises AD, in Azure's shared range.
  assert {
    condition     = !output.domain_services.ntlm_v1 && !output.domain_services.tls_v1 && !output.domain_services.rc4
    error_message = "Domain services must have NTLMv1, TLS 1.0 and RC4 off."
  }
  assert {
    condition     = output.domain_services.trust == "corp.reef.example.com" && output.domain_services.range == "10.100.3.0/24"
    error_message = "Domain services must trust on-premises AD and use the identity range."
  }
}

run "no_domain_services" {
  command = plan
  variables {
    domain_services = { enabled = false, domain_name = "x", onprem_fqdn = "x", onprem_dns_ips = [], trust_vault_id = "x", trust_secret = "x" }
  }
  assert {
    condition     = output.domain_services == null
    error_message = "Domain services must be optional."
  }
}
