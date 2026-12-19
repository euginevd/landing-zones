# Private endpoints for the platform's own stores, and the subnet the pipeline's runners sit in (decision azure/0019).
# The stores are all in Sydney; every region has its own link secrets vault.

data "terraform_remote_state" "bootstrap" {
  count   = local.region == "sydney" ? 1 : 0
  backend = "azurerm"
  config  = merge(module.config.state, { key = "${module.config.state_key}/00-bootstrap.tfstate" })
}

data "terraform_remote_state" "security" {
  count   = local.region == "sydney" ? 1 : 0
  backend = "azurerm"
  config  = merge(module.config.state, { key = "${module.config.state_key}/40-security.tfstate" })
}

module "management" {
  source               = "../../../../modules/azure/management-network"
  code                 = local.r.code
  location             = local.r.location
  vnet_prefix          = local.nets.management
  dns_servers          = [cidrhost(cidrsubnet(local.nets.dns, 4, 0), 4)]
  private_dns_zone_ids = local.core.private_dns_zone_ids
  targets = merge(
    { kv-links = { id = azurerm_key_vault.links.id, subresource = "vault" } },
    local.region == "sydney" ? merge(
      data.terraform_remote_state.bootstrap[0].outputs.private_endpoint_targets,
      data.terraform_remote_state.logging.outputs.private_endpoint_targets,
      data.terraform_remote_state.security[0].outputs.private_endpoint_targets,
    ) : {},
  )
  tags = module.tags.tags
}

output "management" {
  description = "Runner subnet and the private endpoints in this region."
  value = {
    runner_subnet_id = module.management.runner_subnet_id
    endpoints        = keys(module.management.endpoints)
  }
}
