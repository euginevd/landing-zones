resource "azurerm_resource_group" "connectivity" {
  name     = var.resource_group_name
  location = var.location
  tags     = var.tags
}

resource "azurerm_resource_group" "dns" {
  name     = var.dns_resource_group_name
  location = var.location
  tags     = var.tags
}

resource "azurerm_virtual_wan" "this" {
  name                           = "vwan-lz"
  resource_group_name            = azurerm_resource_group.connectivity.name
  location                       = var.location
  type                           = "Standard"
  allow_branch_to_branch_traffic = true
  tags                           = var.tags
}

resource "azurerm_network_ddos_protection_plan" "this" {
  name                = var.ddos_plan_name
  resource_group_name = azurerm_resource_group.connectivity.name
  location            = var.location
  tags                = var.tags
}

resource "azurerm_private_dns_zone" "private_link" {
  for_each            = toset(var.private_link_zones)
  name                = each.value
  resource_group_name = azurerm_resource_group.dns.name
  tags                = var.tags
}

resource "azurerm_private_dns_zone" "internal" {
  name                = var.internal_zone
  resource_group_name = azurerm_resource_group.dns.name
  tags                = var.tags
}

resource "azurerm_management_lock" "dns" {
  name       = "lock-private-dns"
  scope      = azurerm_resource_group.dns.id
  lock_level = "CanNotDelete"
  notes      = "Central private DNS zones."
}
