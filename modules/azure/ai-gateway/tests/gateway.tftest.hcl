mock_provider "azurerm" {
  source = "../../../tests/modules/mocks/azurerm"
}

variables {
  code        = "syd"
  location    = "australiaeast"
  tenant_id   = "00000000-0000-0000-0000-00000000a7e0"
  vnet_prefix = "10.100.128.0/23"
  dns_servers = ["10.100.2.4"]
  private_dns_zone_ids = { for z in ["privatelink.vaultcore.azure.net", "privatelink.cognitiveservices.azure.com", "privatelink.openai.azure.com", "privatelink.services.ai.azure.com"] :
  z => "/subscriptions/00000000-0000-0000-0000-000000000102/resourceGroups/rg-lz-dns-syd/providers/Microsoft.Network/privateDnsZones/${z}" }
  models = {
    "gpt-5.6-sol"            = { model = "gpt-5.6-sol", version = "2026-07-09", capacity = 100 }
    "text-embedding-3-large" = { model = "text-embedding-3-large", version = "1", capacity = 50 }
  }
  teams = {
    "aml-agents" = { client_ids = ["00000000-0000-0000-0000-0000000a6e01"], deployments = ["gpt-5.6-sol"], tokens_per_minute = 20000 }
  }
  log_analytics_workspace_id = "/subscriptions/00000000-0000-0000-0000-000000000101/resourceGroups/rg-lz-management-syd/providers/Microsoft.OperationalInsights/workspaces/law-lz-ops-syd"
  tags                       = { app = "landing-zone" }
}

run "gateway" {
  command = apply
  assert {
    condition     = alltrue([for a in values(output.accounts) : !a.local_auth && !a.public_access && a.cmk])
    error_message = "Model accounts take no keys, have no public access and use customer-managed keys."
  }
  assert {
    condition     = toset([for a in values(output.accounts) : a.location]) == toset(["australiaeast", "australiasoutheast"])
    error_message = "Models are hosted in Australia East and Southeast."
  }
  assert {
    condition     = alltrue([for d in values(output.deployments) : d.sku == "Standard" && d.rai_policy == "lz-default"]) && length(output.deployments) == 4
    error_message = "Every deployment is regional and behind the Content Safety policy."
  }
  assert {
    condition     = length([for f in output.content_filters : f if f.name == "Jailbreak"]) == 1 && length(output.content_filters) == 12
    error_message = "Harm categories both ways, prompt shields and protected material are filtered."
  }
  assert {
    condition     = strcontains(output.policy_xml, "llm-token-limit counter-key=\"aml-agents\" tokens-per-minute=\"20000\"") && strcontains(output.policy_xml, "<application-id>00000000-0000-0000-0000-0000000a6e01</application-id>")
    error_message = "The gateway admits the team's agents by Entra ID and caps their tokens."
  }
  assert {
    condition     = azurerm_api_management.this.virtual_network_type == "Internal" && strcontains(output.policy_xml, "authentication-managed-identity")
    error_message = "The gateway is private and calls models with its managed identity."
  }
}

# Step 11 done when (part): a global deployment is refused.
run "global_refused" {
  command = plan
  variables {
    models = { "gpt-5" = { model = "gpt-5", version = "2025-08-07", sku = "GlobalStandard", capacity = 100 } }
  }
  expect_failures = [var.models]
}

run "unapproved_model_for_team" {
  command = plan
  variables {
    teams = { "aml-agents" = { client_ids = ["00000000-0000-0000-0000-0000000a6e01"], deployments = ["gpt-5"], tokens_per_minute = 20000 } }
  }
  expect_failures = [azurerm_api_management_api_policy.openai]
}

run "offshore_refused" {
  command = plan
  variables {
    model_locations = { syd = "australiaeast", sin = "southeastasia" }
  }
  expect_failures = [var.model_locations]
}

run "suspended_team_is_cut_off" {
  command = plan
  variables {
    teams = {
      "aml-agents"   = { client_ids = ["00000000-0000-0000-0000-0000000a6e01"], deployments = ["gpt-5.6-sol"], tokens_per_minute = 20000, suspended = true }
      "fraud-agents" = { client_ids = ["00000000-0000-0000-0000-0000000f4a01"], deployments = ["gpt-5.6-sol"], tokens_per_minute = 20000 }
    }
  }
  assert {
    condition     = !strcontains(azurerm_api_management_api_policy.openai.xml_content, "0000000a6e01") && strcontains(azurerm_api_management_api_policy.openai.xml_content, "0000000f4a01")
    error_message = "A suspended team's agents must drop out of the gateway's token check."
  }
  assert {
    condition     = join(",", output.suspended_teams) == "aml-agents"
    error_message = "Suspended teams must be reported."
  }
}
