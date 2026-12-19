mock_provider "azurerm" {
  source = "../../../tests/modules/mocks/azurerm"
}

variables {
  resource_group_name  = "rg-lz-tfstate-syd"
  storage_account_name = "arcvaultlztfstatesyd"
  key_vault_name       = "kv-lz-tfstate-syd"
  location             = "australiaeast"
  tenant_id            = "00000000-0000-0000-0000-00000000a7e0"
}

run "locked_down_state" {
  command = apply
  assert {
    condition = (output.protection.versioning && output.protection.soft_delete >= 30 && !output.protection.shared_key
    && output.protection.cmk && output.protection.min_tls == "TLS1_2" && output.protection.purge_protect && output.protection.delete_locked)
    error_message = "State must be versioned, soft-deleted, CMK-encrypted, key-less and locked."
  }
  assert {
    condition     = output.protection.public_network == "Disabled"
    error_message = "With no runner subnets, state must be private only."
  }
  assert {
    condition     = output.backend_config.use_azuread_auth && output.backend_config.use_oidc
    error_message = "Backend must use Entra auth through OIDC."
  }
}

run "bad_name" {
  command = plan
  variables { storage_account_name = "Not_Valid" }
  expect_failures = [var.storage_account_name]
}
