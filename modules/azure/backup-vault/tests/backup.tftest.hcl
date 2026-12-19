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
