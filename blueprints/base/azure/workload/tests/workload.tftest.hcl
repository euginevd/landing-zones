mock_provider "azurerm" {
  source = "../../../../tests/modules/mocks/azurerm"
}
mock_provider "github" {}
mock_provider "azapi" {
  source = "../../../../tests/modules/mocks/azapi"
}

variables {
  app              = "frda"
  environment      = "prod"
  region           = "sydney"
  subscription_id  = "00000000-0000-0000-0000-000000000201"
  deploy_client_id = "00000000-0000-0000-0000-0000000002c1"
  tags             = { app = "frda", owner = "frda", "backup-tier" = "tier-critical" }
  owns_repo        = true
  team_slug        = "frda"
  environments     = ["dev", "prod"]
  regions          = ["sydney", "melbourne"]
  template_values = {
    repo  = "frda", app = "frda", ticket = "RITM0012345"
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
  assert {
    condition     = output.readiness.service_group.member == "/subscriptions/00000000-0000-0000-0000-000000000201" && output.readiness.service_group.zonal_goal && output.readiness.zone_resilience_audit != null
    error_message = "A critical workload's subscription is registered in Resiliency in Azure and audited for zone resilience."
  }
}

run "standard_workload_has_no_readiness" {
  command = plan
  variables {
    tags    = { app = "frda", owner = "frda", "backup-tier" = "tier-standard" }
    regions = ["sydney"]
  }
  assert {
    condition     = !output.readiness.enabled && output.readiness.service_group == null
    error_message = "Only critical and important workloads are registered for readiness checks."
  }
}

run "secondary_region_registers_once" {
  command = plan
  variables {
    region = "melbourne"
  }
  assert {
    condition     = output.readiness == null
    error_message = "The subscription is registered once, from the primary region folder."
  }
}

run "critical_single_region_refused" {
  command = plan
  variables {
    regions = ["sydney"]
  }
  expect_failures = [terraform_data.dr_guard]
}
