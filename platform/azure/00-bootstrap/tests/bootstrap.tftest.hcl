mock_provider "azurerm" {
  source = "../../../tests/modules/mocks/azurerm"
}

run "bootstrap" {
  command = apply

  assert {
    condition     = output.state_backend.storage_account_name == "arcvaultlztfstatesyd" && output.state_backend.use_oidc
    error_message = "State backend must be the shared account, signed in with OIDC."
  }
  assert {
    condition     = output.state_protection.versioning && output.state_protection.cmk && !output.state_protection.shared_key
    error_message = "State must be versioned, CMK-encrypted and Entra-only."
  }

  # Both identities trust this repo only, with no secrets; plan is read-only.
  assert {
    condition = alltrue([for s in concat(output.plan_identity.subjects, output.deploy_identity.subjects) :
    startswith(s, "repo:euginevd/landing-zones:")])
    error_message = "Pipeline identities must trust this repo only."
  }
  assert {
    condition     = output.plan_identity.roles.tenant == "Reader" && output.deploy_identity.roles.tenant == "Owner"
    error_message = "Plan must be Reader and deploy Owner at the tenant root."
  }
  assert {
    condition     = output.deploy_identity.subjects == ["repo:euginevd/landing-zones:environment:azure-prod"]
    error_message = "Deploy must trust only the azure-prod environment."
  }
}
