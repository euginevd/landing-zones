mock_provider "azurerm" {
  source = "../../../tests/modules/mocks/azurerm"
}

variables {
  name                = "forensics"
  resource_group_name = "rg-lz-forensics-syd"
  location            = "australiaeast"
  tenant_id           = "00000000-0000-0000-0000-00000000a7e0"
  tags                = { app = "landing-zone" }
}

run "key" {
  command = apply
  assert {
    condition     = !azurerm_key_vault.this.public_network_access_enabled && azurerm_key_vault.this.purge_protection_enabled
    error_message = "The vault is private and can't be purged."
  }
  assert {
    condition     = azurerm_key_vault_key.this.key_type == "RSA-HSM" && azurerm_key_vault_key.this.rotation_policy[0].automatic[0].time_after_creation == "P1Y"
    error_message = "The key is HSM-backed and rotates yearly."
  }
  assert {
    condition     = length(azurerm_key_vault.this.name) <= 24
    error_message = "Key Vault names fit in 24 characters."
  }
}
