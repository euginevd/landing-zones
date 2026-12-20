# Private endpoints for the workload type's services, in a snet-pe subnet carved from the team VNet.

variable "private_endpoints" {
  description = "Services to reach privately: name => resource ID, subresource and private DNS zones. Empty for none."
  type = map(object({
    id    = string
    sub   = string
    zones = list(string)
  }))
  default = {}
}

variable "private_network" {
  description = "True when the type uses the team VNet: reads it and adds the snet-pe subnet."
  type        = bool
  default     = false
}

locals {
  private = var.private_network
}

data "terraform_remote_state" "network" {
  count   = local.private ? 1 : 0
  backend = "azurerm"
  config  = merge(module.config.state, { key = "${module.config.state_key}/50-network/sydney.tfstate" })
}

data "azurerm_virtual_network" "team" {
  count               = local.private ? 1 : 0
  name                = "vnet-${module.naming.account}"
  resource_group_name = "rg-${module.naming.account}-network"
}

resource "azurerm_subnet" "pe" {
  count                             = local.private ? 1 : 0
  name                              = "snet-pe"
  resource_group_name               = "rg-${module.naming.account}-network"
  virtual_network_name              = data.azurerm_virtual_network.team[0].name
  address_prefixes                  = [cidrsubnet(data.azurerm_virtual_network.team[0].address_space[0], 2, 1)]
  private_endpoint_network_policies = "Enabled"
}

resource "azurerm_private_endpoint" "this" {
  for_each            = var.private_endpoints
  name                = "pe-${module.naming.prefix}-${each.key}"
  resource_group_name = azurerm_resource_group.platform.name
  location            = local.location
  subnet_id           = azurerm_subnet.pe[0].id
  private_service_connection {
    name                           = each.key
    is_manual_connection           = false
    private_connection_resource_id = each.value.id
    subresource_names              = [each.value.sub]
  }
  private_dns_zone_group {
    name                 = "default"
    private_dns_zone_ids = [for z in each.value.zones : data.terraform_remote_state.network[0].outputs.core.private_dns_zone_ids[z]]
  }
  tags = var.tags
}

output "team_network" {
  description = "The team VNet, its resource group and address space, when the type uses private endpoints."
  value = local.private ? {
    name           = data.azurerm_virtual_network.team[0].name
    resource_group = "rg-${module.naming.account}-network"
    address_space  = data.azurerm_virtual_network.team[0].address_space[0]
  } : null
}

output "private_endpoints" {
  description = "Private endpoint names, by service."
  value       = keys(var.private_endpoints)
}
