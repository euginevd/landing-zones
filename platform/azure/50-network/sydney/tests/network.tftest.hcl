mock_provider "azurerm" {
  source = "../../../../tests/modules/mocks/azurerm"
}
mock_provider "azurerm" {
  alias  = "ai_platform"
  source = "../../../../tests/modules/mocks/azurerm"
}

override_data {
  target = data.terraform_remote_state.logging
  values = { outputs = {
    ops_workspace_id         = "/subscriptions/00000000-0000-0000-0000-000000000101/resourceGroups/rg-lz-management-syd/providers/Microsoft.OperationalInsights/workspaces/law-lz-ops-syd"
    private_endpoint_targets = { st-logarch = { id = "/subscriptions/00000000-0000-0000-0000-000000000101/resourceGroups/rg-mock/providers/Microsoft.Storage/storageAccounts/banklzlogarchsyd", subresource = "blob" }, kv-logarch = { id = "/subscriptions/00000000-0000-0000-0000-000000000101/resourceGroups/rg-mock/providers/Microsoft.KeyVault/vaults/kv-lz-logarch-syd", subresource = "vault" } }
  } }
}

override_data {
  target = data.terraform_remote_state.identity[0]
  values = { outputs = { domain_services = { vnet_id = "/subscriptions/00000000-0000-0000-0000-000000000103/resourceGroups/rg-lz-identity-syd/providers/Microsoft.Network/virtualNetworks/vnet-lz-identity-syd" } } }
}

override_data {
  target = data.terraform_remote_state.bootstrap[0]
  values = { outputs = { private_endpoint_targets = { st-state = { id = "/subscriptions/00000000-0000-0000-0000-000000000101/resourceGroups/rg-mock/providers/Microsoft.Storage/storageAccounts/banklztfstatesyd", subresource = "blob" }, kv-state = { id = "/subscriptions/00000000-0000-0000-0000-000000000101/resourceGroups/rg-mock/providers/Microsoft.KeyVault/vaults/kv-lz-tfstate-syd", subresource = "vault" } } } }
}

override_data {
  target = data.terraform_remote_state.security[0]
  values = { outputs = { private_endpoint_targets = { st-forensics = { id = "/subscriptions/00000000-0000-0000-0000-000000000101/resourceGroups/rg-mock/providers/Microsoft.Storage/storageAccounts/banklzforensicssyd", subresource = "blob" }, kv-forensics = { id = "/subscriptions/00000000-0000-0000-0000-000000000101/resourceGroups/rg-mock/providers/Microsoft.KeyVault/vaults/kv-lz-forensics-syd", subresource = "vault" }, st-cost = { id = "/subscriptions/00000000-0000-0000-0000-000000000101/resourceGroups/rg-mock/providers/Microsoft.Storage/storageAccounts/banklzcostsyd", subresource = "blob" }, kv-cost = { id = "/subscriptions/00000000-0000-0000-0000-000000000101/resourceGroups/rg-mock/providers/Microsoft.KeyVault/vaults/kv-lz-cost-syd", subresource = "vault" }, kv-certs = { id = "/subscriptions/00000000-0000-0000-0000-000000000101/resourceGroups/rg-mock/providers/Microsoft.KeyVault/vaults/kv-lz-certs-syd", subresource = "vault" } } } }
}

run "sydney" {
  command = apply

  assert {
    condition     = output.hub.firewall.type == "azure" && output.hub.routing_intent.InternetTraffic.next_hop == output.hub.firewall.id
    error_message = "Spoke and internet traffic must be inspected by the hub firewall."
  }
  assert {
    condition     = output.core.ipam_ranges["sydney-prod"] == "10.96.0.0/15" && output.core.ipam_ranges["singapore"] == "10.112.0.0/13"
    error_message = "IPAM pools must match the IP plan."
  }
  assert {
    condition     = output.hub.expressroute != null && output.hub.vpn_sites.onprem.protocol == "IKEv2"
    error_message = "Sydney has ExpressRoute Direct with VPN backup."
  }
  assert {
    condition     = output.hub.dns_resolver == "10.100.2.4"
    error_message = "Sydney's resolver IP must match what AWS and GCP forward to."
  }
  assert {
    condition     = output.edge.waf.mode == "Prevention"
    error_message = "Front Door with WAF is created from Sydney."
  }
}

# State, logs, evidence, cost data and the vaults are reached over private endpoints, connected to the hub.
run "platform_stores_are_private" {
  command = plan
  assert {
    condition     = length(output.management.endpoints) == 10 && contains(output.management.endpoints, "st-state")
    error_message = "Every platform store and vault needs a private endpoint."
  }
  assert {
    condition     = contains(keys(module.hub.connections), "management")
    error_message = "The management VNet is connected to the hub."
  }
  assert {
    condition     = !azurerm_key_vault.links.public_network_access_enabled
    error_message = "The link secrets vault is private once the first build is done."
  }
}

run "palo_alto" {
  command = plan
  variables {
    firewall = { type = "paloalto", panorama_config_secret_id = "/subscriptions/00000000-0000-0000-0000-000000000102/resourceGroups/rg-lz-netsecrets-syd/providers/Microsoft.KeyVault/vaults/kv-lz-conn-syd/secrets/panorama" }
  }
  assert {
    condition     = module.hub.firewall.type == "paloalto"
    error_message = "Either firewall can run in the hub."
  }
}

# Step 11 done when (part): agents reach an approved model privately in Australia, through the gateway.
run "ai_gateway" {
  command = apply
  assert {
    condition     = alltrue([for a in values(output.ai_gateway.accounts) : !a.public_access && !a.local_auth])
    error_message = "Model accounts are private and keyless."
  }
  assert {
    condition     = contains(output.ai_gateway.teams, "aml-agents") && alltrue([for d in values(output.ai_gateway.deployments) : d.sku == "Standard"])
    error_message = "The AML agents get regional deployments only."
  }
  assert {
    condition     = contains(keys(module.hub.connections), "ai_platform")
    error_message = "The AI platform VNet is connected to the Sydney hub."
  }
}

run "model_not_on_gr13" {
  command = plan
  variables {
    ai_models = { "o3" = { model = "o3", version = "2025-04-16", capacity = 10 } }
    ai_teams  = { "aml-agents" = { client_ids = ["00000000-0000-0000-0000-0000000a6e01"], deployments = ["o3"], tokens_per_minute = 1000 } }
  }
  expect_failures = [terraform_data.ai_models_guard]
}
