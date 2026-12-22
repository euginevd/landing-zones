mock_provider "azurerm" {
  source = "../../../tests/modules/mocks/azurerm"
}
mock_provider "azuread" {
  source = "../../../tests/modules/mocks/azuread"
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
