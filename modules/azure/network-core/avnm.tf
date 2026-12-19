# Azure Virtual Network Manager: IPAM pools from Azure's block, and security admin rules teams can't override.
resource "azurerm_network_manager" "this" {
  name                = "avnm-lz"
  resource_group_name = azurerm_resource_group.connectivity.name
  location            = var.location
  scope_accesses      = ["SecurityAdmin", "Connectivity", "Routing"]
  description         = "Landing zone IPAM and security admin rules."
  scope {
    management_group_ids = [var.landing_zones_mg_id]
  }
  tags = var.tags
}

resource "azurerm_network_manager_ipam_pool" "azure" {
  name               = "pool-azure"
  network_manager_id = azurerm_network_manager.this.id
  location           = var.location
  display_name       = "Azure"
  address_prefixes   = [var.azure_block]
  tags               = var.tags
}

resource "azurerm_network_manager_ipam_pool" "region" {
  for_each           = var.ip_plan
  name               = "pool-${each.key}"
  network_manager_id = azurerm_network_manager.this.id
  location           = var.regions[each.key]
  display_name       = each.key
  parent_pool_name   = azurerm_network_manager_ipam_pool.azure.name
  address_prefixes   = [each.value.block]
  tags               = var.tags
}

locals {
  env_pools = merge([for r, v in var.ip_plan : { for e, cidr in v.environments : "${r}-${e}" => { region = r, env = e, cidr = cidr } }]...)
}

resource "azurerm_network_manager_ipam_pool" "environment" {
  for_each           = local.env_pools
  name               = "pool-${each.key}"
  network_manager_id = azurerm_network_manager.this.id
  location           = var.regions[each.value.region]
  display_name       = "${each.value.region}-${each.value.env}"
  parent_pool_name   = azurerm_network_manager_ipam_pool.region[each.value.region].name
  address_prefixes   = [each.value.cidr]
  tags               = var.tags
}

resource "azurerm_network_manager_network_group" "landing_zones" {
  name               = "ng-landing-zone-vnets"
  network_manager_id = azurerm_network_manager.this.id
  description        = "Every team VNet, added by policy."
}

# Dynamic membership: every VNet under the landing zones joins the group.
resource "azurerm_policy_definition" "network_group" {
  name                = "lz-avnm-membership"
  display_name        = "Add landing zone VNets to the AVNM network group"
  policy_type         = "Custom"
  mode                = "Microsoft.Network.Data"
  management_group_id = var.landing_zones_mg_id
  policy_rule = jsonencode({
    if   = { allOf = [{ field = "type", equals = "Microsoft.Network/virtualNetworks" }] }
    then = { effect = "addToNetworkGroup", details = { networkGroupId = azurerm_network_manager_network_group.landing_zones.id } }
  })
}

resource "azurerm_management_group_policy_assignment" "network_group" {
  name                 = "lz-avnm-membership"
  management_group_id  = var.landing_zones_mg_id
  policy_definition_id = azurerm_policy_definition.network_group.id
}

resource "azurerm_network_manager_security_admin_configuration" "this" {
  name               = "sac-lz-baseline"
  network_manager_id = azurerm_network_manager.this.id
  description        = "Baseline rules team NSGs can't override."
}

resource "azurerm_network_manager_admin_rule_collection" "baseline" {
  name                            = "arc-baseline"
  security_admin_configuration_id = azurerm_network_manager_security_admin_configuration.this.id
  network_group_ids               = [azurerm_network_manager_network_group.landing_zones.id]
}

resource "azurerm_network_manager_admin_rule" "deny_internet_high_risk" {
  name                     = "deny-internet-high-risk"
  admin_rule_collection_id = azurerm_network_manager_admin_rule_collection.baseline.id
  action                   = "Deny"
  direction                = "Inbound"
  priority                 = 100
  protocol                 = "Any"
  source_port_ranges       = ["0-65535"]
  destination_port_ranges  = var.blocked_ports
  description              = "High-risk management and database ports never open to the internet."
  source {
    address_prefix_type = "ServiceTag"
    address_prefix      = "Internet"
  }
  destination {
    address_prefix_type = "IPPrefix"
    address_prefix      = "*"
  }
}

resource "azurerm_network_manager_admin_rule" "deny_prod_nonprod" {
  for_each                 = { for r, v in var.ip_plan : r => v }
  name                     = "deny-nonprod-to-prod-${each.key}"
  admin_rule_collection_id = azurerm_network_manager_admin_rule_collection.baseline.id
  action                   = "Deny"
  direction                = "Inbound"
  priority                 = 200 + index(keys(var.ip_plan), each.key)
  protocol                 = "Any"
  source_port_ranges       = ["0-65535"]
  destination_port_ranges  = ["0-65535"]
  description              = "Prod and nonprod never talk directly."
  source {
    address_prefix_type = "IPPrefix"
    address_prefix      = each.value.environments.nonprod
  }
  destination {
    address_prefix_type = "IPPrefix"
    address_prefix      = each.value.environments.prod
  }
}
