# Private way in to the platform's own stores: endpoints for state, logs, evidence and vaults, and a subnet for the
# pipeline's runners, so none of them needs a public address (GR-03).

locals {
  zones = {
    blob  = "privatelink.blob.core.windows.net"
    vault = "privatelink.vaultcore.azure.net"
  }
  subnets = { pe = 0, runners = 1 }
}

resource "azurerm_resource_group" "this" {
  name     = "rg-lz-management-net-${var.code}"
  location = var.location
  tags     = var.tags
}

resource "azurerm_virtual_network" "this" {
  name                = "vnet-lz-management-${var.code}"
  resource_group_name = azurerm_resource_group.this.name
  location            = var.location
  address_space       = [var.vnet_prefix]
  dns_servers         = var.dns_servers
  tags                = var.tags
}

# Network policies on, so the security group below applies to the endpoints too.
resource "azurerm_subnet" "this" {
  for_each                          = local.subnets
  name                              = "snet-${each.key}"
  resource_group_name               = azurerm_resource_group.this.name
  virtual_network_name              = azurerm_virtual_network.this.name
  address_prefixes                  = [cidrsubnet(var.vnet_prefix, 2, each.value)]
  private_endpoint_network_policies = "Enabled"
}

# Endpoints take HTTPS from the group's network. Nothing connects in to a runner.
resource "azurerm_network_security_group" "this" {
  for_each            = local.subnets
  name                = "nsg-lz-management-${each.key}-${var.code}"
  resource_group_name = azurerm_resource_group.this.name
  location            = var.location
  tags                = var.tags

  dynamic "security_rule" {
    for_each = each.key == "pe" ? [1] : []
    content {
      name                       = "allow-https-in"
      priority                   = 100
      direction                  = "Inbound"
      access                     = "Allow"
      protocol                   = "Tcp"
      source_port_range          = "*"
      source_address_prefix      = var.reef_range
      destination_port_range     = "443"
      destination_address_prefix = cidrsubnet(var.vnet_prefix, 2, each.value)
    }
  }
  security_rule {
    name                       = "deny-in"
    priority                   = 4096
    direction                  = "Inbound"
    access                     = "Deny"
    protocol                   = "*"
    source_port_range          = "*"
    source_address_prefix      = "*"
    destination_port_range     = "*"
    destination_address_prefix = "*"
  }
}

resource "azurerm_subnet_network_security_group_association" "this" {
  for_each                  = local.subnets
  subnet_id                 = azurerm_subnet.this[each.key].id
  network_security_group_id = azurerm_network_security_group.this[each.key].id
}

resource "azurerm_private_endpoint" "this" {
  for_each            = var.targets
  name                = "pe-lz-${each.key}-${var.code}"
  resource_group_name = azurerm_resource_group.this.name
  location            = var.location
  subnet_id           = azurerm_subnet.this["pe"].id
  private_service_connection {
    name                           = each.key
    is_manual_connection           = false
    private_connection_resource_id = each.value.id
    subresource_names              = [each.value.subresource]
  }
  private_dns_zone_group {
    name                 = "default"
    private_dns_zone_ids = [var.private_dns_zone_ids[local.zones[each.value.subresource]]]
  }
  tags = var.tags
}
