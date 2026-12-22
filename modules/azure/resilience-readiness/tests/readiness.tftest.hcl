mock_provider "azapi" {
  source = "../../../tests/modules/mocks/azapi"
}
mock_provider "azurerm" {
  source = "../../../tests/modules/mocks/azurerm"
}

variables {
  name            = "frda-prod"
  tier            = "tier-critical"
  subscription_id = "00000000-0000-0000-0000-000000000201"
  tenant_id       = "00000000-0000-0000-0000-00000000a7e0"
  location        = "australiaeast"
}

run "critical_joins_a_service_group_with_a_zonal_goal" {
  command = apply
  assert {
    condition     = output.service_group.member == "/subscriptions/00000000-0000-0000-0000-000000000201" && output.service_group.member_of == "/providers/Microsoft.Management/serviceGroups/sg-frda-prod"
    error_message = "The workload's subscription joins its own service group."
  }
  assert {
    condition     = output.service_group.parent == "/providers/Microsoft.Management/serviceGroups/00000000-0000-0000-0000-00000000a7e0"
    error_message = "The service group sits under the tenant's root service group."
  }
  assert {
    condition     = output.service_group.goal_parent == output.service_group.id && output.service_group.zonal_goal && endswith(output.service_group.goal_api, "@2026-10-01")
    error_message = "The service group gets a zonal resiliency goal on the GA API."
  }
}

run "critical_zone_resilience_audited" {
  command = apply
  assert {
    condition     = endswith(output.zone_resilience_audit.policy, "/policySetDefinitions/130fb88f-0fc9-4678-bfe1-31022d71c7d5") && output.zone_resilience_audit.scope == "/subscriptions/00000000-0000-0000-0000-000000000201"
    error_message = "The subscription audits zone resilience with the built-in initiative."
  }
}

run "important_is_checked_too" {
  command = apply
  variables {
    tier = "tier-important"
  }
  assert {
    condition     = output.enabled && output.service_group.zonal_goal && output.zone_resilience_audit != null
    error_message = "Important workloads get the same readiness goal and audit."
  }
}

run "standard_registers_nothing" {
  command = apply
  variables {
    tier = "tier-standard"
  }
  assert {
    condition     = !output.enabled && output.service_group == null && output.zone_resilience_audit == null
    error_message = "Standard workloads get no readiness registration or checks."
  }
}

run "unknown_tier_fails" {
  command = plan
  variables {
    tier = "tier-gold"
  }
  expect_failures = [var.tier]
}
