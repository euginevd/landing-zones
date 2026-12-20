mock_provider "azurerm" {
  source = "../../../tests/modules/mocks/azurerm"
}

variables {
  name                = "lz-central-syd"
  resource_group_name = "rg-lz-backup-syd"
  location            = "australiaeast"
  tiers               = yamldecode(file("../../../policies/backup/tiers.yaml")).tiers
}

run "team_vault" {
  command = apply
  assert {
    condition = (output.protection.rsv_immutability == "Locked" && output.protection.bvault_immutability == "Locked"
    && output.protection.soft_delete == "AlwaysOn" && output.protection.cross_region)
    error_message = "Vaults must be locked immutable, always soft-deleted and restorable in the paired region."
  }
  assert {
    condition     = output.protection.frequency["tier-critical"] == "Hourly" && output.protection.retention_days["tier-standard"] == 14
    error_message = "Tiers must follow policies/backup/tiers.yaml."
  }
}

run "tag_policies" {
  command = apply
  variables { subscription_id = "00000000-0000-0000-0000-000000000201" }
  assert {
    condition     = length(output.tag_policies) == 3 && output.tag_policies["tier-critical"] == ["tier-critical"]
    error_message = "Each tier enrols VMs by their backup-tier tag."
  }
}

run "central_vault" {
  command = apply
  variables { central = true }
  assert {
    condition     = output.protection.retention_days["tier-critical"] == 2557
    error_message = "The central vault keeps critical backups for seven years."
  }
}

run "central_vault_guarded" {
  command = apply
  variables {
    central           = true
    resource_guard_id = "/subscriptions/00000000-0000-0000-0000-000000000102/resourceGroups/rg-lz-resource-guard-syd/providers/Microsoft.DataProtection/resourceGuards/rg-lz-central-syd"
  }
  assert {
    condition     = output.protection.resource_guard
    error_message = "Both central vaults are tied to the Resource Guard, so weakening them needs a second person."
  }
  assert {
    condition     = azurerm_recovery_services_vault_resource_guard_association.this[0].resource_guard_id == var.resource_guard_id
    error_message = "The Recovery Services vault uses the guard from the other subscription."
  }
}

run "team_vault_unguarded" {
  command = apply
  assert {
    condition     = !output.protection.resource_guard
    error_message = "Team vaults take no guard unless one is passed."
  }
}

run "guard_id_checked" {
  command = plan
  variables { resource_guard_id = "/subscriptions/x/resourceGroups/rg/providers/Microsoft.Storage/storageAccounts/sa" }
  expect_failures = [var.resource_guard_id]
}
