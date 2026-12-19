resource "azurerm_resource_group" "hub" {
  name     = "rg-lz-hub-${var.code}"
  location = var.location
  tags     = var.tags
}

resource "azurerm_virtual_hub" "this" {
  name                   = "vhub-lz-${var.code}"
  resource_group_name    = azurerm_resource_group.hub.name
  location               = var.location
  virtual_wan_id         = var.virtual_wan_id
  address_prefix         = var.hub_prefix
  sku                    = "Standard"
  hub_routing_preference = "ExpressRoute"
  tags                   = var.tags
}

# Routing intent: private and internet traffic both go through the hub firewall.
resource "azurerm_virtual_hub_routing_intent" "this" {
  name           = "ri-lz-${var.code}"
  virtual_hub_id = azurerm_virtual_hub.this.id

  routing_policy {
    name         = "PrivateTraffic"
    destinations = ["PrivateTraffic"]
    next_hop     = local.firewall_id
  }
  routing_policy {
    name         = "InternetTraffic"
    destinations = ["Internet"]
    next_hop     = local.firewall_id
  }
}

resource "azurerm_virtual_hub_connection" "extra" {
  for_each                  = var.extra_vnet_ids
  name                      = "conn-${each.key}"
  virtual_hub_id            = azurerm_virtual_hub.this.id
  remote_virtual_network_id = each.value
  internet_security_enabled = true
}

# Security admin rules apply in this region once deployed.
resource "azurerm_network_manager_deployment" "security_admin" {
  network_manager_id = var.network_manager_id
  location           = var.location
  scope_access       = "SecurityAdmin"
  configuration_ids  = [var.security_admin_configuration_id]
}
