mock_provider "azurerm" {
  source = "../../../tests/modules/mocks/azurerm"
}

override_data {
  target = data.terraform_remote_state.security
  values = {
    outputs = {
      guardrail_set_ids = {
        "GR-01" = { id = "/providers/Microsoft.Management/managementGroups/00000000-0000-0000-0000-00000000a7e0/providers/Microsoft.Authorization/policySetDefinitions/gr-01", stage = "live", scope = "root" }
        "GR-02" = { id = "/providers/Microsoft.Management/managementGroups/00000000-0000-0000-0000-00000000a7e0/providers/Microsoft.Authorization/policySetDefinitions/gr-02", stage = "live", scope = "corp" }
        "GR-10" = { id = "/providers/Microsoft.Management/managementGroups/00000000-0000-0000-0000-00000000a7e0/providers/Microsoft.Authorization/policySetDefinitions/gr-10", stage = "canary", scope = "root" }
      }
    }
  }
}

# Done when: a sample existing subscription moves from Transitional to Corp with no policy failures.
run "ready_subscription_moves_to_corp" {
  command = apply
  assert {
    condition     = output.placement["legacy-trading-prod"] == "/providers/Microsoft.Management/managementGroups/reef-corp"
    error_message = "A ready subscription moves to Corp."
  }
  assert {
    condition     = output.placement["legacy-loans-dev"] == "/providers/Microsoft.Management/managementGroups/reef-transitional"
    error_message = "A subscription still remediating stays in Transitional."
  }
  assert {
    condition     = alltrue([for k, e in output.transitional_audits : e == false]) && contains(keys(output.transitional_audits), "GR-01") && contains(keys(output.transitional_audits), "GR-02")
    error_message = "Live guardrails watch Transitional in DoNotEnforce."
  }
  assert {
    condition     = length(output.blockers["legacy-trading-prod"]) == 0 && length(output.blockers["legacy-loans-dev"]) == 4
    error_message = "Blockers are listed per subscription."
  }
}

run "unready_subscription_cannot_move" {
  command = plan
  variables { migrations_dir = "tests/fixtures/premature" }
  expect_failures = [azurerm_management_group_subscription_association.brownfield]
}

run "exposed_or_overlapping_subscription_cannot_move" {
  command = plan
  variables { migrations_dir = "tests/fixtures/exposed" }
  expect_failures = [azurerm_management_group_subscription_association.brownfield]
}
