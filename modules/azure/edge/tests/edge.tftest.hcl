mock_provider "azurerm" {
  source = "../../../tests/modules/mocks/azurerm"
}

variables {
  resource_group_name        = "rg-lz-edge-syd"
  location                   = "australiaeast"
  reef_mg_id                 = "/providers/Microsoft.Management/managementGroups/reef"
  online_mg_id               = "/providers/Microsoft.Management/managementGroups/reef-online"
  log_analytics_workspace_id = "/subscriptions/00000000-0000-0000-0000-000000000101/resourceGroups/rg-lz-management-syd/providers/Microsoft.OperationalInsights/workspaces/law-lz-ops-syd"
}

run "edge" {
  command = apply
  assert {
    condition     = output.waf.mode == "Prevention" && output.waf.sku == "Premium_AzureFrontDoor"
    error_message = "Front Door Premium with WAF blocking."
  }
  assert {
    condition     = contains(output.waf.rule_sets, "Microsoft_DefaultRuleSet/2.1")
    error_message = "Default managed rule set must be on."
  }
  assert {
    condition     = contains(output.edge_policies.set, "appgw-waf") && contains(output.edge_policies.set, "ddos-critical")
    error_message = "WAF on Application Gateway is forced, and unprotected critical public IPs are flagged."
  }
  assert {
    condition     = endswith(output.edge_policies.online, "reef-online")
    error_message = "Online public IPs are limited to Application Gateway."
  }
}
