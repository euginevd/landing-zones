mock_provider "azurerm" {
  source = "../../../../tests/modules/mocks/azurerm"
}
mock_provider "github" {}
mock_provider "azapi" {
  source = "../../../../tests/modules/mocks/azapi"
}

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
  regions          = ["sydney", "melbourne"]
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

# Step 11 done when (part): the AML agents call an approved model privately in Australia.
run "aml_agents" {
  command = apply
  variables {
    team   = "fincrime"
    app    = "aml-agents"
    agents = { runtime_identity_id = "/subscriptions/00000000-0000-0000-0000-000000000201/resourceGroups/rg-fincrime-aml-agents-prod-deploy/providers/Microsoft.ManagedIdentity/userAssignedIdentities/id-fincrime-aml-agents-prod-agents", gateway_client_id = "00000000-0000-0000-0000-0000000a6e01" }
  }
  override_data {
    target = data.azurerm_virtual_network.team[0]
    values = { name = "vnet-fincrime-aml-agents-prod", address_space = ["10.96.4.0/22"] }
  }
  override_data {
    target = data.terraform_remote_state.network[0]
    values = { outputs = {
      core = { private_dns_zone_ids = { for z in ["privatelink.cognitiveservices.azure.com", "privatelink.openai.azure.com", "privatelink.services.ai.azure.com", "privatelink.blob.core.windows.net", "privatelink.search.windows.net", "privatelink.documents.azure.com", "privatelink.vaultcore.azure.net"] :
      z => "/subscriptions/00000000-0000-0000-0000-000000000102/resourceGroups/rg-lz-dns-syd/providers/Microsoft.Network/privateDnsZones/${z}" } }
      ai_gateway = { url = "https://apim-lz-ai-syd.azure-api.net/openai" }
    } }
  }
  assert {
    condition     = !output.agents.local_auth && !output.agents.public_access && output.agents.injected == "agent"
    error_message = "Agents run in the team's VNet, with no keys and no public endpoint."
  }
  assert {
    condition     = toset(output.agents.endpoints) == toset(["foundry", "storage", "search", "cosmos", "vault"])
    error_message = "The account and every standard-setup store sit behind private endpoints."
  }
  assert {
    condition     = output.agents.gateway == "https://apim-lz-ai-syd.azure-api.net/openai" && azapi_resource.gateway[0].body.properties.authType == "AAD"
    error_message = "Models come through the private platform gateway in Australia, with no key."
  }
  assert {
    condition     = one(output.agents.stores.threadStorageConnections) == "cosmos"
    error_message = "Threads, files and vectors stay in the team's own stores."
  }
}

# Step 13 done when (part): a DR test for one critical workload passes.
run "critical_workload_dr" {
  command = plan
  assert {
    condition     = output.dr.pattern == "active-active" && join(",", output.dr.regions) == "sydney,melbourne" && one(output.dr.recovery_locations) == "australiasoutheast"
    error_message = "A critical prod workload runs active-active across Sydney and Melbourne."
  }
  assert {
    condition     = output.dr.rpo == "5m" && output.backup.protection.cross_region
    error_message = "Critical RPO is five minutes, and backups can be restored in Melbourne."
  }
}

run "critical_single_region_refused" {
  command = plan
  variables {
    regions = ["sydney"]
  }
  expect_failures = [terraform_data.dr_guard]
}
