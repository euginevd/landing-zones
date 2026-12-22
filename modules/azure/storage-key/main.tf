# The group's own key for one platform storage account (GR-04): a private premium vault, an HSM-backed key that
# rotates yearly, and the identity the account uses to reach it.

resource "azurerm_user_assigned_identity" "this" {
  name                = "id-lz-${var.name}-cmk"
  resource_group_name = var.resource_group_name
  location            = var.location
  tags                = var.tags
}

resource "azurerm_key_vault" "this" {
  name                          = "kv-lz-${var.name}-${var.region_code}"
  resource_group_name           = var.resource_group_name
  location                      = var.location
  tenant_id                     = var.tenant_id
  sku_name                      = "premium"
  rbac_authorization_enabled    = true
  purge_protection_enabled      = true
  soft_delete_retention_days    = 90
  public_network_access_enabled = length(var.setup_ips) > 0
  network_acls {
    default_action = "Deny"
    bypass         = "AzureServices"
    ip_rules       = var.setup_ips
  }
  tags = var.tags
}

resource "azurerm_role_assignment" "this" {
  scope                = azurerm_key_vault.this.id
  role_definition_name = "Key Vault Crypto Service Encryption User"
  principal_id         = azurerm_user_assigned_identity.this.principal_id
  principal_type       = "ServicePrincipal"
}

# nosemgrep: terraform.azure.security.azure-key-no-expiration-date.azure-key-no-expiration-date, terraform.azure.security.keyvault.keyvault-ensure-key-expires.keyvault-ensure-key-expires -- rotation_policy expires and rotates it; a fixed date would fight rotation
resource "azurerm_key_vault_key" "this" {
  name         = "cmk-${var.name}"
  key_vault_id = azurerm_key_vault.this.id
  key_type     = "RSA-HSM"
  key_size     = 4096
  key_opts     = ["wrapKey", "unwrapKey"]
  rotation_policy {
    expire_after         = "P2Y"
    notify_before_expiry = "P30D"
    automatic {
      time_after_creation = "P1Y"
    }
  }
}
