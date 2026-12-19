# DNS Private Resolver in a small VNet per region: inbound for on-premises and other clouds, outbound for forwarding.
resource "azurerm_virtual_network" "dns" {
  name                = "vnet-lz-dns-${var.code}"
  resource_group_name = azurerm_resource_group.hub.name
  location            = var.location
  address_space       = [var.dns_prefix]
  tags                = var.tags
}

resource "azurerm_subnet" "inbound" {
  name                 = "snet-dns-inbound"
  resource_group_name  = azurerm_resource_group.hub.name
  virtual_network_name = azurerm_virtual_network.dns.name
  address_prefixes     = [cidrsubnet(var.dns_prefix, 4, 0)]
  delegation {
    name = "dnsresolvers"
    service_delegation {
      name    = "Microsoft.Network/dnsResolvers"
      actions = ["Microsoft.Network/virtualNetworks/subnets/join/action"]
    }
  }
}

resource "azurerm_subnet" "outbound" {
  name                 = "snet-dns-outbound"
  resource_group_name  = azurerm_resource_group.hub.name
  virtual_network_name = azurerm_virtual_network.dns.name
  address_prefixes     = [cidrsubnet(var.dns_prefix, 4, 1)]
  delegation {
    name = "dnsresolvers"
    service_delegation {
      name    = "Microsoft.Network/dnsResolvers"
      actions = ["Microsoft.Network/virtualNetworks/subnets/join/action"]
    }
  }
}

resource "azurerm_private_dns_resolver" "this" {
  name                = "dnspr-lz-${var.code}"
  resource_group_name = azurerm_resource_group.hub.name
  location            = var.location
  virtual_network_id  = azurerm_virtual_network.dns.id
  tags                = var.tags
}

resource "azurerm_private_dns_resolver_inbound_endpoint" "this" {
  name                    = "in-lz-${var.code}"
  private_dns_resolver_id = azurerm_private_dns_resolver.this.id
  location                = var.location
  tags                    = var.tags
  ip_configurations {
    subnet_id                    = azurerm_subnet.inbound.id
    private_ip_allocation_method = "Static"
    private_ip_address           = cidrhost(cidrsubnet(var.dns_prefix, 4, 0), 4)
  }
}

resource "azurerm_private_dns_resolver_outbound_endpoint" "this" {
  name                    = "out-lz-${var.code}"
  private_dns_resolver_id = azurerm_private_dns_resolver.this.id
  location                = var.location
  subnet_id               = azurerm_subnet.outbound.id
  tags                    = var.tags
}

resource "azurerm_private_dns_resolver_dns_forwarding_ruleset" "this" {
  name                                       = "dnsrs-lz-${var.code}"
  resource_group_name                        = azurerm_resource_group.hub.name
  location                                   = var.location
  private_dns_resolver_outbound_endpoint_ids = [azurerm_private_dns_resolver_outbound_endpoint.this.id]
  tags                                       = var.tags
}

resource "azurerm_private_dns_resolver_forwarding_rule" "this" {
  for_each                  = var.dns_forwarders
  name                      = replace(trimsuffix(each.key, "."), ".", "-")
  dns_forwarding_ruleset_id = azurerm_private_dns_resolver_dns_forwarding_ruleset.this.id
  domain_name               = endswith(each.key, ".") ? each.key : "${each.key}."
  enabled                   = true
  dynamic "target_dns_servers" {
    for_each = each.value
    content {
      ip_address = target_dns_servers.value
      port       = 53
    }
  }
}

resource "azurerm_private_dns_resolver_virtual_network_link" "dns" {
  name                      = "link-dns-${var.code}"
  dns_forwarding_ruleset_id = azurerm_private_dns_resolver_dns_forwarding_ruleset.this.id
  virtual_network_id        = azurerm_virtual_network.dns.id
}

resource "azurerm_private_dns_zone_virtual_network_link" "dns" {
  for_each            = var.private_dns_zone_ids
  name                = "link-dns-${var.code}"
  private_dns_zone_id = each.value
  virtual_network_id  = azurerm_virtual_network.dns.id
  tags                = var.tags
}

resource "azurerm_virtual_hub_connection" "dns" {
  name                      = "conn-dns"
  virtual_hub_id            = azurerm_virtual_hub.this.id
  remote_virtual_network_id = azurerm_virtual_network.dns.id
  internet_security_enabled = true
}
