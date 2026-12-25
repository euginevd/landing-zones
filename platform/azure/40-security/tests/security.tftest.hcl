mock_provider "alz" {}
mock_provider "azapi" {
  source = "../../../tests/modules/mocks/azapi"
}
mock_provider "azurerm" {
  source = "../../../tests/modules/mocks/azurerm"
}
mock_provider "azurerm" {
  alias  = "security"
  source = "../../../tests/modules/mocks/azurerm"
}
mock_provider "azurerm" {
  alias  = "forensics"
  source = "../../../tests/modules/mocks/azurerm"
}
mock_provider "azurerm" {
  alias  = "recovery"
  source = "../../../tests/modules/mocks/azurerm"
}
mock_provider "azuread" {
  source = "../../../tests/modules/mocks/azuread"
}
mock_provider "msgraph" {
  source = "../../../tests/modules/mocks/msgraph"
}
mock_provider "time" {}
mock_provider "random" {}

# The alz provider needs Azure to resolve built-in policies, so the ALZ modules are stubbed.
override_module {
  target  = module.alz
  outputs = { policy_assignment_resource_ids = { "reef/Deploy-MDFC-Reef" = "/providers/Microsoft.Management/managementGroups/reef/providers/Microsoft.Authorization/policyAssignments/Deploy-MDFC-Reef" } }
}
override_module {
  target  = module.amba
  outputs = { policy_assignment_resource_ids = { "reef/Deploy-AMBA-Res-SvcHlth" = "/providers/Microsoft.Management/managementGroups/reef/providers/Microsoft.Authorization/policyAssignments/Deploy-AMBA-Res-SvcHlth" } }
}
override_module {
  target  = module.alz_canary
  outputs = { policy_assignment_resource_ids = {} }
}

override_data {
  target = data.terraform_remote_state.logging
  values = {
    outputs = {
      ops_workspace_id      = "/subscriptions/00000000-0000-0000-0000-000000000101/resourceGroups/rg-lz-management-syd/providers/Microsoft.OperationalInsights/workspaces/law-lz-ops-syd"
      sentinel_workspace_id = "/subscriptions/00000000-0000-0000-0000-000000000102/resourceGroups/rg-lz-sentinel-syd/providers/Microsoft.OperationalInsights/workspaces/law-lz-sentinel-syd"
      ama_identity_id       = "/subscriptions/00000000-0000-0000-0000-000000000101/resourceGroups/rg-lz-management-syd/providers/Microsoft.ManagedIdentity/userAssignedIdentities/id-lz-ama-syd"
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
    condition     = output.guardrail_assignments["live/GR-02"].scope == "/providers/Microsoft.Management/managementGroups/reef-corp"
    error_message = "No public IPs applies to Corp."
  }
  assert {
    condition     = length(output.guardrail_sets["GR-07"]) == 8
    error_message = "GR-07 requires the seven tags on resource groups and inherits each one; the app-code check is off by default."
  }

  assert {
    condition     = contains(azurerm_management_group_policy_assignment.guardrail["live/GR-01"].not_scopes, "/providers/Microsoft.Management/managementGroups/reef-transitional")
    error_message = "Transitional is left out of the enforced root guardrails."
  }

  # Day one: GR-10, GR-11 and GR-14 are on the group in DoNotEnforce and enforced on the canary until promoted.
  assert {
    condition = alltrue([for gr in ["GR-10", "GR-11", "GR-14"] : !output.guardrail_assignments["live/${gr}"].enforce && output.guardrail_assignments["canary/${gr}"].enforce
    && !strcontains(output.guardrail_assignments["live/${gr}"].scope, "reef-canary")])
    error_message = "GR-10, GR-11 and GR-14 must cover the group from day one in audit, and be enforced on the canary."
  }
  assert {
    condition     = alltrue([for k, a in output.guardrail_assignments : strcontains(a.scope, "reef-canary") if startswith(k, "canary/")])
    error_message = "Canary assignments must sit on reef-canary."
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
    condition     = jsondecode(output.alz_settings.modify.root.policy_assignments["Deploy-MDFC-Reef"].parameters.enableAscForContainers).value == "DeployIfNotExists"
    error_message = "Defender plans must be switched on by policy."
  }
  assert {
    condition     = jsondecode(output.alz_settings.modify.root.policy_assignments["Deploy-AzActivity-Log"].parameters.logAnalytics).value == "/subscriptions/00000000-0000-0000-0000-000000000102/resourceGroups/rg-lz-sentinel-syd/providers/Microsoft.OperationalInsights/workspaces/law-lz-sentinel-syd"
    error_message = "Every subscription's activity log must go to the Sentinel workspace."
  }
  assert {
    condition     = !contains(keys(output.alz_settings.modify.root.policy_assignments["Deploy-MDFC-Reef"].parameters), "enableAscForCspm") && output.cspm_subscriptions.security == "Standard" && !contains(keys(output.cspm_subscriptions), "billing_scope")
    error_message = "CSPM is set in code on every platform subscription, not by the Owner-needing policy (#220)."
  }

  # GR-14: the central vault is locked and keeps critical backups seven years.
  assert {
    condition     = output.central_backup.rsv_immutability == "Locked" && output.central_backup.retention_days["tier-critical"] == 2557
    error_message = "Central backup vault must be locked with seven-year critical retention."
  }
  assert {
    condition     = output.central_backup.resource_guard && azurerm_data_protection_resource_guard.central.resource_group_name == "rg-lz-resource-guard-syd"
    error_message = "The central vaults need the Resource Guard in the security subscription (multi-user authorisation)."
  }

  # GR-12: Corp keeps ALZ's archetype, which refuses public endpoints on PaaS, and nothing here switches it off.
  assert {
    condition = (contains(output.alz_settings.corp, "corp") && !contains(keys(output.alz_settings.modify), "corp")
    && !output.reef_controls.hsm_public)
    error_message = "GR-12: services in Corp must be reached through private endpoints only."
  }

  # GR-09: no new client secrets, and no keys on AI services.
  assert {
    condition     = contains(output.app_secrets_banned, "passwordAddition") && output.guardrail_assignments["live/GR-09"].enforce
    error_message = "Client secrets and AI service keys must be refused."
  }

  # Step 11 done when (part): a global model deployment is refused everywhere.
  assert {
    condition = (output.guardrail_assignments["live/GR-13"].enforce && output.guardrail_assignments["live/GR-13"].scope == "/providers/Microsoft.Management/managementGroups/reef"
      && !contains(jsondecode(azurerm_policy_definition.custom["GR-13-approved-ai-models"].parameters).allowedSkus.defaultValue, "GlobalStandard")
    && !contains(jsondecode(azurerm_policy_definition.custom["GR-13-approved-ai-models"].parameters).allowedSkus.defaultValue, "DataZoneStandard"))
    error_message = "GR-13 must refuse Global and Data Zone deployments across the group."
  }
  assert {
    condition     = jsondecode(output.alz_settings.modify.root.policy_assignments["Deploy-MDFC-Reef"].parameters.enableAscForAI).value == "DeployIfNotExists"
    error_message = "Defender for AI services must be on for every subscription that uses Foundry."
  }

  # Step 13 done when (part): an unapproved service is refused, on the canary first.
  assert {
    condition = (output.guardrail_assignments["canary/GR-11"].enforce && output.guardrail_assignments["canary/GR-11"].scope == "/providers/Microsoft.Management/managementGroups/reef-canary-landingzones"
    && !contains(output.approved_resource_types, "Microsoft.Databricks/workspaces") && contains(output.approved_resource_types, "Microsoft.CognitiveServices/accounts"))
    error_message = "Only risk-assessed resource types can be created in landing zones."
  }
}

run "audit_first" {
  command = plan
  variables { guardrail_stages = { "GR-01" = "live", "GR-02" = "live", "GR-03" = "live", "GR-04" = "live", "GR-06" = "live", "GR-07" = "live", "GR-08" = "canary-audit", "GR-09" = "live", "GR-10" = "canary", "GR-11" = "canary", "GR-13" = "live", "GR-14" = "canary" } }
  assert {
    condition     = !azurerm_management_group_policy_assignment.guardrail["canary/GR-08"].enforce && !contains(keys(azurerm_management_group_policy_assignment.guardrail), "live/GR-08")
    error_message = "A new guardrail starts in DoNotEnforce on the canary only."
  }
}

# Step 12 done when: patch status shows for every server, and a platform fault raises an alert.
run "operations" {
  command = apply
  assert {
    condition     = join(",", output.operations.patch_rings) == "ring0,ring1,ring2" && alltrue([for s in values(output.operations.patch_scopes) : s == "/providers/Microsoft.Management/managementGroups/reef"])
    error_message = "Every Azure VM and Arc server across the group is on a patch ring."
  }
  assert {
    condition     = !contains(keys(output.alz_settings.modify.root.policy_assignments), "Enable-AUM-CheckUpdates")
    error_message = "ALZ's update assessment must stay as shipped, so patch status shows for every server."
  }
  assert {
    condition     = output.operations.amba_architecture == "reef-amba" && contains(keys(output.operations.amba_assignments), "reef/Deploy-AMBA-Res-SvcHlth")
    error_message = "AMBA service and resource health alerts must cover the group."
  }
  assert {
    condition     = one(output.operations.amba_action_groups) == azurerm_monitor_action_group.platform.id && one(azurerm_monitor_action_group.platform.event_hub_receiver).event_hub_name == "alerts"
    error_message = "Platform alerts go to the ops mailbox and to Datadog."
  }
  assert {
    condition     = contains(azurerm_monitor_activity_log_alert.service_health.criteria[0].service_health[0].events, "Incident")
    error_message = "A service incident in the group's regions raises an alert."
  }
  assert {
    condition     = one(azurerm_consumption_budget_management_group.cost_centre["cc-4521"].filter[0].tag).name == "cost-centre"
    error_message = "Budgets are split by the cost-centre tag."
  }
}

# Step 13: key custody, evidence and the tenant boundary. Approved services are asserted in "guardrails".
run "reef_controls" {
  command = apply
  assert {
    condition     = !output.reef_controls.hsm_public && length(output.reef_controls.byok_keks) == 0
    error_message = "The Managed HSM is private, and the Thales KEK waits for the security domain ceremony."
  }
  assert {
    condition     = output.reef_controls.forensics_lock == "Locked" && output.reef_controls.forensics_days == 2557
    error_message = "Evidence is kept write-once for seven years."
  }
  assert {
    condition     = output.reef_controls.custody_key.type == "EC-HSM" && output.reef_controls.custody_key.curve == "P-256" && jsonencode(sort(output.reef_controls.custody_key.opts)) == jsonencode(["sign", "verify"])
    error_message = "Evidence manifests are signed with an HSM-backed P-256 key that can only sign and verify."
  }
  assert {
    condition     = output.reef_controls.custody_signers == ["00000000-0000-0000-0000-0000000000b4"]
    error_message = "Only the SOC group is given the signing key."
  }
  assert {
    condition = (contains(output.reef_controls.evidence_logs.reads, "StorageRead") && output.reef_controls.evidence_logs.signing == ["AuditEvent"]
    && output.reef_controls.evidence_logs.workspace == "/subscriptions/00000000-0000-0000-0000-000000000102/resourceGroups/rg-lz-sentinel-syd/providers/Microsoft.OperationalInsights/workspaces/law-lz-sentinel-syd")
    error_message = "Every evidence read and every signature goes to Sentinel."
  }
  assert {
    condition     = output.reef_controls.block_moves_in && output.reef_controls.block_moves_out && length(output.reef_controls.exempt_principals) == 1
    error_message = "Subscriptions can't be moved into or out of the tenant except by vending."
  }
}

# Each company has its own key exchange key, so revoking one company leaves the others working.
run "keys_split_by_company" {
  command = apply
  variables {
    hsm_activated = true
  }
  assert {
    condition     = output.reef_controls.byok_keks == { bank = "kek-bank", travel = "kek-travel", health = "kek-health", group = "kek-group" }
    error_message = "Every company needs its own key exchange key."
  }
}

# Step 15 done when (part): every required capability is connected through an identity in this repo.
run "tool_connectors" {
  command = plan
  assert {
    condition     = length(output.tool_connectors) == 10 && contains(output.tool_connectors["wiz"], "Reader")
    error_message = "Every tool connects through its own app with read roles at the root (Venafi is in operations.tf)."
  }
}

# Clean recovery: an empty Melbourne landing spot with no network path, reached only through PIM.
run "clean_recovery_isolated" {
  command = apply
  assert {
    condition     = azurerm_resource_group.recovery.location == "australiasoutheast" && azurerm_subscription_policy_assignment.recovery_isolation.enforce
    error_message = "Restores land in Melbourne, in a subscription that refuses network links."
  }
  assert {
    condition = alltrue([for t in [
      "Microsoft.Network/virtualNetworks/virtualNetworkPeerings", "Microsoft.Network/virtualNetworkGateways", "Microsoft.Network/connections",
      "Microsoft.Network/expressRouteCircuits", "Microsoft.Network/vpnGateways", "Microsoft.Network/virtualHubs", "Microsoft.Network/privateEndpoints",
      "Microsoft.Network/publicIPAddresses", "Microsoft.Network/natGateways",
    ] : contains(jsondecode(azurerm_policy_definition.recovery_isolation.policy_rule).if.in, t)])
    error_message = "sec-recovery can't peer, add gateways, link privately to other networks or reach the internet."
  }
  assert {
    condition     = jsondecode(azurerm_policy_definition.recovery_isolation.policy_rule).then.effect == "deny" && azurerm_subscription_policy_assignment.recovery_isolation.subscription_id == "/subscriptions/00000000-0000-0000-0000-000000000108"
    error_message = "The isolation policy denies, and it's assigned on sec-recovery."
  }
  assert {
    condition     = endswith(azurerm_subscription_policy_assignment.recovery_private_subnets.policy_definition_id, "7bca8353-aa3b-429b-904a-9229c4385837") && jsondecode(azurerm_subscription_policy_assignment.recovery_private_subnets.parameters).effect.value == "Deny" && azurerm_subscription_policy_assignment.recovery_private_subnets.enforce
    error_message = "Subnets in sec-recovery must be private, so restored VMs get no default outbound internet access."
  }
  assert {
    condition = (alltrue([for a in azurerm_pim_eligible_role_assignment.recovery : a.principal_id == var.recovery_group_id])
      && endswith(azurerm_pim_eligible_role_assignment.recovery["restore_from"].role_definition_id, "00c29273-979b-4161-815c-10b084fb9324")
      && azurerm_pim_eligible_role_assignment.recovery["restore_from"].scope == module.central_backup.recovery_vault_id
    && azurerm_pim_eligible_role_assignment.recovery["restore_into"].scope == azurerm_resource_group.recovery.id)
    error_message = "Only the recovery group, through PIM, can restore from the central vault into sec-recovery."
  }
}

run "defender_alerts_and_recommendations_reach_sentinel" {
  command = plan
  assert {
    condition     = length(output.defender_export) == 8 && !contains(keys(output.defender_export), "billing_scope")
    error_message = "Every platform subscription exports Defender for Cloud data."
  }
  assert {
    condition     = alltrue([for e in values(output.defender_export) : e.workspace == "/subscriptions/00000000-0000-0000-0000-000000000102/resourceGroups/rg-lz-sentinel-syd/providers/Microsoft.OperationalInsights/workspaces/law-lz-sentinel-syd" && e.type == "Workspace"])
    error_message = "Defender for Cloud exports to the Sentinel workspace."
  }
  assert {
    condition     = alltrue([for k, e in output.defender_export : toset(e.sources) == toset(["Alerts", "Assessments"]) && e.scope == "/subscriptions/${module.config.subscriptions[k]}"])
    error_message = "Each export covers alerts and recommendations for its own whole subscription."
  }
}
