# Entra Domain Services in infra-identity, only for servers that must join a domain (docs/spec/identity.md section 6).
locals {
  ds       = var.domain_services
  ds_range = module.config.shared_networks.sydney.identity
  location = module.config.regions.sydney.location
}

resource "azurerm_resource_group" "identity" {
  count    = local.ds.enabled ? 1 : 0
  name     = "rg-lz-identity-syd"
  location = local.location
  tags     = module.tags.tags
}

resource "azurerm_virtual_network" "identity" {
  count               = local.ds.enabled ? 1 : 0
  name                = "vnet-lz-identity-syd"
  resource_group_name = azurerm_resource_group.identity[0].name
  location            = local.location
  address_space       = [local.ds_range]
  dns_servers         = local.ds.onprem_dns_ips
  tags                = module.tags.tags
}

resource "azurerm_subnet" "domain_services" {
  count                = local.ds.enabled ? 1 : 0
  name                 = "snet-aadds"
  resource_group_name  = azurerm_resource_group.identity[0].name
  virtual_network_name = azurerm_virtual_network.identity[0].name
  address_prefixes     = [cidrsubnet(local.ds_range, 3, 0)]
}

resource "azurerm_network_security_group" "domain_services" {
  count               = local.ds.enabled ? 1 : 0
  name                = "nsg-aadds-syd"
  resource_group_name = azurerm_resource_group.identity[0].name
  location            = local.location
  tags                = module.tags.tags

  security_rule {
    name                       = "AllowPSRemotingFromAADDS"
    priority                   = 301
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "5986"
    source_address_prefix      = "AzureActiveDirectoryDomainServices"
    destination_address_prefix = "*"
  }
  security_rule {
    name                       = "AllowLdapsFromOnPrem"
    priority                   = 310
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "636"
    source_address_prefixes    = module.config.onprem_ranges
    destination_address_prefix = "*"
  }
}

resource "azurerm_subnet_network_security_group_association" "domain_services" {
  count                     = local.ds.enabled ? 1 : 0
  subnet_id                 = azurerm_subnet.domain_services[0].id
  network_security_group_id = azurerm_network_security_group.domain_services[0].id
}

resource "azurerm_active_directory_domain_service" "this" {
  count                     = local.ds.enabled ? 1 : 0
  name                      = "aadds-lz-syd"
  resource_group_name       = azurerm_resource_group.identity[0].name
  location                  = local.location
  domain_name               = local.ds.domain_name
  sku                       = "Enterprise"
  domain_configuration_type = "ResourceTrusting"
  filtered_sync_enabled     = true

  initial_replica_set {
    subnet_id = azurerm_subnet.domain_services[0].id
  }
  notifications {
    notify_dc_admins     = true
    notify_global_admins = false
  }
  security {
    kerberos_armoring_enabled       = true
    kerberos_rc4_encryption_enabled = false
    ntlm_v1_enabled                 = false
    tls_v1_enabled                  = false
    sync_ntlm_passwords             = false
    sync_on_prem_passwords          = false
    sync_kerberos_passwords         = true
  }
  tags       = module.tags.tags
  depends_on = [azurerm_subnet_network_security_group_association.domain_services]
}

# Trust password is set by the AD team in Key Vault; it reaches state, which is CMK-encrypted and Entra-only.
data "azurerm_key_vault_secret" "trust" {
  count        = local.ds.enabled ? 1 : 0
  key_vault_id = local.ds.trust_vault_id
  name         = local.ds.trust_secret
}

resource "azurerm_active_directory_domain_service_trust" "onprem" {
  count                  = local.ds.enabled ? 1 : 0
  name                   = "onprem-forest"
  domain_service_id      = azurerm_active_directory_domain_service.this[0].id
  trusted_domain_fqdn    = local.ds.onprem_fqdn
  trusted_domain_dns_ips = local.ds.onprem_dns_ips
  password               = data.azurerm_key_vault_secret.trust[0].value
}
