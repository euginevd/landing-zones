# Group controls (docs/spec/azure.md section 13): key custody, forensics evidence and tenant subscription policy.
# Approved services are GR-11 in guardrails.tf; retention is the archive (30-logging) and locked vaults (backup.tf).

locals {
  # The one list of companies in the group, kept in the request schema (decision 0068).
  companies = jsondecode(file("${path.module}/../../../requests/schemas/request.v1.json")).properties.spec.properties.company.enum
}

# Restricted data keys: Managed HSM in sec-security-tooling, keys imported from the group's Thales HSMs (BYOK).
resource "azurerm_resource_group" "keys" {
  provider = azurerm.security
  name     = "rg-lz-keys-syd"
  location = var.location
  tags     = module.tags.tags
}

resource "azurerm_management_lock" "keys" {
  provider   = azurerm.security
  name       = "platform"
  scope      = azurerm_resource_group.keys.id
  lock_level = "CanNotDelete"
  notes      = "Holds restricted-data keys. Change through the landing-zones repo."
}

resource "azurerm_key_vault_managed_hardware_security_module" "restricted" {
  provider                      = azurerm.security
  name                          = "hsm-lz-restricted-syd"
  resource_group_name           = azurerm_resource_group.keys.name
  location                      = var.location
  sku_name                      = "Standard_B1"
  tenant_id                     = module.config.tenant_id
  admin_object_ids              = var.hsm_admin_object_ids
  purge_protection_enabled      = true
  soft_delete_retention_days    = 90
  public_network_access_enabled = false
  network_acls {
    default_action = "Deny"
    bypass         = "AzureServices"
  }
  tags = merge(module.tags.tags, { "data-classification" = "restricted" })
}

# One key exchange key per company for Thales BYOK, so each company imports and revokes its own keys (decision 0069).
# Created only after the security domain ceremony activates the HSM (runbook).
resource "azurerm_key_vault_managed_hardware_security_module_key" "thales_kek" {
  for_each       = toset(var.hsm_activated ? local.companies : [])
  name           = "kek-${each.key}"
  managed_hsm_id = azurerm_key_vault_managed_hardware_security_module.restricted.id
  key_type       = "RSA-HSM"
  key_size       = 4096
  key_opts       = ["import"]
}

# Evidence store in sec-forensics: write-once for seven years, the SOC copies to it, nobody deletes.
resource "azurerm_resource_group" "forensics" {
  provider = azurerm.forensics
  name     = "rg-lz-forensics-syd"
  location = var.location
  tags     = module.tags.tags
}

module "forensics_key" {
  source              = "../../../modules/azure/storage-key"
  providers           = { azurerm = azurerm.forensics }
  name                = "forensics"
  resource_group_name = azurerm_resource_group.forensics.name
  location            = var.location
  tenant_id           = module.config.tenant_id
  setup_ips           = var.setup_ips
  tags                = merge(module.tags.tags, { "data-classification" = "restricted" })
}

resource "azurerm_storage_account" "forensics" {
  provider                        = azurerm.forensics
  name                            = "reeflzforensicssyd"
  resource_group_name             = azurerm_resource_group.forensics.name
  location                        = var.location
  account_tier                    = "Standard"
  account_replication_type        = "RAGZRS"
  min_tls_version                 = "TLS1_2"
  shared_access_key_enabled       = false
  allow_nested_items_to_be_public = false
  public_network_access           = "Disabled"
  identity {
    type         = "UserAssigned"
    identity_ids = [module.forensics_key.identity_id]
  }
  customer_managed_key {
    key_vault_key_id          = module.forensics_key.key_id
    user_assigned_identity_id = module.forensics_key.identity_id
  }
  network_rules {
    default_action = "Deny"
    bypass         = ["AzureServices"]
  }
  blob_properties {
    versioning_enabled = true
    delete_retention_policy {
      days = 365
    }
  }
  immutability_policy {
    allow_protected_append_writes = false
    state                         = "Locked"
    period_since_creation_in_days = 2557
  }
  tags = merge(module.tags.tags, { "data-classification" = "restricted" })
}

resource "azurerm_role_assignment" "forensics_soc" {
  provider             = azurerm.forensics
  scope                = azurerm_storage_account.forensics.id
  role_definition_name = "Storage Blob Data Contributor"
  principal_id         = var.soc_group_id
  principal_type       = "Group"
}

resource "azurerm_management_lock" "forensics" {
  provider   = azurerm.forensics
  name       = "evidence"
  scope      = azurerm_resource_group.forensics.id
  lock_level = "CanNotDelete"
  notes      = "Incident evidence: docs/runbooks/incident-response.md."
}

# Tenant subscription policy: no subscriptions moved in or out of the tenant, except by the vending identity.
resource "azapi_resource_action" "subscription_policy" {
  type        = "Microsoft.Subscription@2021-10-01"
  resource_id = "/providers/Microsoft.Subscription"
  action      = "policies/default"
  method      = "PUT"
  body = {
    blockSubscriptionsIntoTenant    = true
    blockSubscriptionsLeavingTenant = true
    exemptedPrincipals              = var.subscription_policy_exempt_ids
  }
}

output "reef_controls" {
  description = "Key custody, evidence store and tenant subscription policy."
  value = {
    hsm_public        = azurerm_key_vault_managed_hardware_security_module.restricted.public_network_access_enabled
    byok_keks         = { for c, k in azurerm_key_vault_managed_hardware_security_module_key.thales_kek : c => k.name }
    forensics_lock    = azurerm_storage_account.forensics.immutability_policy[0].state
    forensics_cmk     = length(azurerm_storage_account.forensics.customer_managed_key) == 1
    forensics_days    = azurerm_storage_account.forensics.immutability_policy[0].period_since_creation_in_days
    block_moves_in    = azapi_resource_action.subscription_policy.body.blockSubscriptionsIntoTenant
    block_moves_out   = azapi_resource_action.subscription_policy.body.blockSubscriptionsLeavingTenant
    exempt_principals = azapi_resource_action.subscription_policy.body.exemptedPrincipals
  }
}
