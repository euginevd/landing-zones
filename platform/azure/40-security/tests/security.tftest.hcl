mock_provider "alz" {}
mock_provider "azapi" {
  source = "../../../tests/modules/mocks/azapi"
}
mock_provider "azurerm" {
  source = "../../../tests/modules/mocks/azurerm"
}
mock_provider "msgraph" {
  source = "../../../tests/modules/mocks/msgraph"
}
mock_provider "time" {}
mock_provider "random" {}

# The alz provider needs Azure to resolve built-in policies, so the ALZ modules are stubbed.
override_module {
  target  = module.alz
  outputs = { policy_assignment_resource_ids = { "bank/Deploy-MDFC-Config-H224" = "/providers/Microsoft.Management/managementGroups/bank/providers/Microsoft.Authorization/policyAssignments/Deploy-MDFC-Config-H224" } }
}
override_module {
  target  = module.alz_canary
  outputs = { policy_assignment_resource_ids = {} }
}

override_data {
  target = data.terraform_remote_state.logging
  values = {
    outputs = {
      ops_workspace_id = "/subscriptions/00000000-0000-0000-0000-000000000101/resourceGroups/rg-lz-management-syd/providers/Microsoft.OperationalInsights/workspaces/law-lz-ops-syd"
      ama_identity_id  = "/subscriptions/00000000-0000-0000-0000-000000000101/resourceGroups/rg-lz-management-syd/providers/Microsoft.ManagedIdentity/userAssignedIdentities/id-lz-ama-syd"
      data_collection_rule_ids = {
        vm_insights     = "/subscriptions/00000000-0000-0000-0000-000000000101/resourceGroups/rg-lz-management-syd/providers/Microsoft.Insights/dataCollectionRules/dcr-lz-vminsights-syd"
        change_tracking = "/subscriptions/00000000-0000-0000-0000-000000000101/resourceGroups/rg-lz-management-syd/providers/Microsoft.Insights/dataCollectionRules/dcr-lz-changetracking-syd"
        defender_sql    = "/subscriptions/00000000-0000-0000-0000-000000000101/resourceGroups/rg-lz-management-syd/providers/Microsoft.Insights/dataCollectionRules/dcr-lz-defendersql-syd"
      }
    }
  }
}

run "guardrails" {
  command = apply

  # Every custom policy carries its GR ID, and every day-one GR with a policy is enforced on the live hierarchy.
  assert {
    condition     = alltrue([for k, gr in output.custom_definitions : startswith(k, gr)])
    error_message = "Each custom policy's metadata.grId must match its file name."
  }
  assert {
    condition = alltrue([for gr in ["GR-01", "GR-02", "GR-03", "GR-04", "GR-06", "GR-07", "GR-08"] :
    try(output.guardrail_assignments["live/${gr}"].enforce, false)])
    error_message = "Day-one guardrails must be enforced live."
  }
  assert {
    condition     = output.guardrail_assignments["live/GR-02"].scope == "/providers/Microsoft.Management/managementGroups/bank-corp"
    error_message = "No public IPs applies to Corp."
  }
  assert {
    condition     = length(output.guardrail_sets["GR-07"]) == 9
    error_message = "GR-07 requires the eight tags on resource groups and inherits each one."
  }

  assert {
    condition     = contains(azurerm_management_group_policy_assignment.guardrail["live/GR-01"].not_scopes, "/providers/Microsoft.Management/managementGroups/bank-transitional")
    error_message = "Transitional is left out of the enforced root guardrails."
  }

  # Staged rollout: GR-10 is on the canary only, and every GR is on the canary.
  assert {
    condition     = !contains(keys(output.guardrail_assignments), "live/GR-10") && output.guardrail_assignments["canary/GR-10"].enforce
    error_message = "GR-10 must be enforced on the canary only until promoted."
  }
  assert {
    condition     = alltrue([for k, a in output.guardrail_assignments : strcontains(a.scope, "bank-canary") if startswith(k, "canary/")])
    error_message = "Canary assignments must sit on bank-canary."
  }

  # ALZ defaults come from the logging layer; Defender for Endpoint stays off for Cortex XDR.
  assert {
    condition     = endswith(output.alz_settings.workspace, "law-lz-ops-syd")
    error_message = "ALZ logging policies must point at the operations workspace."
  }
  assert {
    condition = (!output.alz_settings.modify.root.policy_assignments["Deploy-MDEndpoints"].creation_enabled
    && !output.alz_settings.modify.root.policy_assignments["Deploy-MDEndpointsAMA"].creation_enabled)
    error_message = "Defender for Endpoint auto-deploy must stay off."
  }
  assert {
    condition     = jsondecode(output.alz_settings.modify.root.policy_assignments["Deploy-MDFC-Config-H224"].parameters.enableAscForContainers).value == "DeployIfNotExists"
    error_message = "Defender plans must be switched on by policy."
  }

  # GR-14: the central vault is locked and keeps critical backups seven years.
  assert {
    condition     = output.central_backup.rsv_immutability == "Locked" && output.central_backup.retention_days["tier-critical"] == 2557
    error_message = "Central backup vault must be locked with seven-year critical retention."
  }

  # GR-09: no new client secrets.
  assert {
    condition     = contains(output.app_secrets_banned, "passwordAddition")
    error_message = "Client secrets must be refused on new apps."
  }
}

run "audit_first" {
  command = plan
  variables { guardrail_stages = { "GR-01" = "live", "GR-02" = "live", "GR-03" = "live", "GR-04" = "live", "GR-06" = "live", "GR-07" = "live", "GR-08" = "canary-audit", "GR-10" = "canary", "GR-14" = "canary" } }
  assert {
    condition     = !azurerm_management_group_policy_assignment.guardrail["canary/GR-08"].enforce && !contains(keys(azurerm_management_group_policy_assignment.guardrail), "live/GR-08")
    error_message = "A new guardrail starts in DoNotEnforce on the canary only."
  }
}
