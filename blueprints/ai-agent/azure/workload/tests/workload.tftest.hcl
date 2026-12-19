mock_provider "azurerm" {
  source = "../../../../tests/modules/mocks/azurerm"
}
mock_provider "github" {}

variables {
  team             = "payments"
  app              = "fraud-agents"
  environment      = "prod"
  region           = "sydney"
  subscription_id  = "00000000-0000-0000-0000-000000000201"
  deploy_client_id = "00000000-0000-0000-0000-0000000002c1"
  tags             = { app = "fraud-agents", owner = "payments", "backup-tier" = "tier-critical" }
  owns_repo        = true
  team_slug        = "payments"
  environments     = ["dev", "prod"]
  template_values = {
    repo  = "payments-fraud-agents", app = "fraud-agents", team = "payments", ticket = "RITM0012345"
    cloud = "azure", environments = "dev, prod", cost_centre = "cc-4610", data_class = "restricted"
  }
}

run "workload" {
  command = apply
  assert {
    condition     = output.repo.variables.AZURE_CLIENT_ID == "00000000-0000-0000-0000-0000000002c1" && output.repo.variables.AZURE_SUBSCRIPTION_ID == "00000000-0000-0000-0000-000000000201"
    error_message = "The team repo gets what it needs to deploy with OIDC, and no secret."
  }
  assert {
    condition     = contains(output.repo.files, ".github/workflows/deploy.yml") && contains(output.repo.files, "infra/providers.tf") && !contains(output.repo.files, "clouds/aws/infra/main.tf")
    error_message = "The repo gets the Azure starter and workflow only."
  }
  assert {
    condition     = output.state_backend.use_oidc && output.backup.protection.rsv_immutability == "Locked"
    error_message = "The team gets its own state and a locked backup vault."
  }
  assert {
    condition     = length(output.backup.tag_policies) == 3
    error_message = "Tagged resources are enrolled in backup by tier."
  }
}
