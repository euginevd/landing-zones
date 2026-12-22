mock_provider "azapi" {
  source = "../../../../tests/modules/mocks/azapi"
}
mock_provider "azuread" {
  source = "../../../../tests/modules/mocks/azuread"
}
mock_provider "msgraph" {
  source = "../../../../tests/modules/mocks/msgraph"
}

override_resource {
  target = azapi_resource.agent_runtime
  values = {
    id     = "/subscriptions/00000000-0000-0000-0000-000000000201/resourceGroups/rg-amla-prod-deploy/providers/Microsoft.ManagedIdentity/userAssignedIdentities/id-amla-prod-agents"
    output = { principal_id = "00000000-0000-0000-0000-0000000a6e11", client_id = "00000000-0000-0000-0000-0000000a6e01" }
  }
}

override_module {
  target = module.subscription.module.sub
  outputs = {
    subscription_id              = "00000000-0000-0000-0000-000000000201"
    umi_client_ids               = { deploy = "00000000-0000-0000-0000-0000000002c1" }
    umi_principal_ids            = { deploy = "00000000-0000-0000-0000-0000000002e1" }
    virtual_network_resource_ids = { main = "/subscriptions/00000000-0000-0000-0000-000000000201/resourceGroups/rg-network/providers/Microsoft.Network/virtualNetworks/vnet-main" }
  }
}

override_data {
  target = data.terraform_remote_state.network
  values = { outputs = { hub = { id = "/subscriptions/00000000-0000-0000-0000-000000000102/resourceGroups/rg-lz-hub-syd/providers/Microsoft.Network/virtualHubs/vhub-lz-syd", dns_resolver = "10.100.2.4" } } }
}

override_data {
  target = data.terraform_remote_state.sydney
  values = { outputs = { core = { ipam_pools = {
    "sydney-prod"    = "/subscriptions/00000000-0000-0000-0000-000000000102/resourceGroups/rg-lz-connectivity-syd/providers/Microsoft.Network/networkManagers/avnm-lz/ipamPools/pool-sydney-prod"
    "sydney-nonprod" = "/subscriptions/00000000-0000-0000-0000-000000000102/resourceGroups/rg-lz-connectivity-syd/providers/Microsoft.Network/networkManagers/avnm-lz/ipamPools/pool-sydney-nonprod"
  } } } }
}

variables {
  app            = "frda"
  environment    = "prod"
  region         = "sydney"
  company        = "bank"
  cost_centre    = "cc-4610"
  data_class     = "restricted"
  criticality    = "critical"
  ticket         = "RITM0012345"
  monthly_budget = 8000
  budget_emails  = ["frda@reef.example.com"]
  contacts       = { security = "frda@reef.example.com", billing = "frda@reef.example.com", operations = "frda@reef.example.com", phone = "+61 2 5550 1234" }
}

run "vend" {
  command = apply
  assert {
    condition     = output.management_group == "reef-corp" && output.lifecycle.hub_connected
    error_message = "One request gives a Corp subscription connected to the hub."
  }
  assert {
    condition     = one(output.deploy_identity.subjects) == "repo:reef/frda:environment:prod"
    error_message = "The deploy identity trusts only the team's repo."
  }
  assert {
    condition     = output.readonly_group.display_name == "cld-frda-prod-readonly"
    error_message = "The team's read-only group follows the naming standard."
  }
}

run "aml_agents" {
  command = apply
  variables {
    app         = "amla"
    company     = "bank"
    cost_centre = "cc-4521"
    agents      = ["triage", "smr-drafter"]
  }
  assert {
    condition     = toset(keys(output.agents.agent_ids)) == toset(["triage", "smr-drafter"])
    error_message = "Each AML agent gets its own Entra Agent ID."
  }
  assert {
    condition     = output.agents.gateway_client_id == "00000000-0000-0000-0000-0000000a6e01"
    error_message = "The agents call the AI gateway as their runtime identity, which the platform admits."
  }
}
