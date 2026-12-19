# Layer 50, one region: network (docs/spec/azure.md section 6) and edge (section 7).

module "config" {
  source = "../../../../modules/azure/platform-config"
}

module "tags" {
  source      = "../../../../modules/shared/tags"
  app         = "landing-zone"
  owner       = "platform"
  cost_centre = "cc-1000"
  environment = "prod"
  data_class  = "internal"
  criticality = "critical"
  commit      = var.commit
}

module "ip_plan" {
  source = "../../../../modules/shared/ip-plan"
}

data "terraform_remote_state" "logging" {
  backend = "azurerm"
  config  = merge(module.config.state, { key = "${module.config.state_key}/30-logging.tfstate" })
}

data "terraform_remote_state" "identity" {
  count   = local.region == "sydney" ? 1 : 0
  backend = "azurerm"
  config  = merge(module.config.state, { key = "${module.config.state_key}/20-identity.tfstate" })
}

data "terraform_remote_state" "sydney" {
  count   = local.create_global ? 0 : 1
  backend = "azurerm"
  config  = merge(module.config.state, { key = "${module.config.state_key}/50-network/sydney.tfstate" })
}

locals {
  r        = module.config.regions[local.region]
  plan     = module.config.ip_plan[local.region]
  nets     = module.config.shared_networks[local.region]
  mg_scope = "/providers/Microsoft.Management/managementGroups/${module.config.management_groups.root}"
  core     = local.create_global ? module.core[0] : data.terraform_remote_state.sydney[0].outputs.core
  identity_vnet = local.region == "sydney" && try(data.terraform_remote_state.identity[0].outputs.domain_services, null) != null ? {
    identity = data.terraform_remote_state.identity[0].outputs.domain_services.vnet_id
  } : {}
}

resource "terraform_data" "ip_plan_guard" {
  lifecycle {
    precondition {
      condition     = length(module.ip_plan.overlaps) == 0
      error_message = "IP plan has overlapping ranges: ${jsonencode(module.ip_plan.overlaps)}"
    }
  }
}

module "core" {
  count                   = local.create_global ? 1 : 0
  source                  = "../../../../modules/azure/network-core"
  location                = local.r.location
  resource_group_name     = module.config.connectivity.resource_group
  dns_resource_group_name = module.config.connectivity.dns_rg
  ddos_plan_name          = element(split("/", module.config.connectivity.ddos_plan_id), 8)
  ip_plan                 = module.config.ip_plan
  azure_block             = module.ip_plan.cloud_blocks.azure
  regions                 = { for k, v in module.config.regions : k => v.location }
  landing_zones_mg_id     = local.mg_scope
  tags                    = module.tags.tags
}

# Key Vault for this region's link secrets, loaded by the network team during the first build (README).
resource "azurerm_resource_group" "secrets" {
  name     = "rg-lz-netsecrets-${local.r.code}"
  location = local.r.location
  tags     = module.tags.tags
}

resource "azurerm_key_vault" "links" {
  name                          = "kv-lz-conn-${local.r.code}"
  resource_group_name           = azurerm_resource_group.secrets.name
  location                      = local.r.location
  tenant_id                     = module.config.tenant_id
  sku_name                      = "premium"
  rbac_authorization_enabled    = true
  purge_protection_enabled      = true
  soft_delete_retention_days    = 90
  public_network_access_enabled = length(var.setup_ips) > 0
  network_acls {
    bypass         = "AzureServices"
    ip_rules       = var.setup_ips
    default_action = "Deny"
  }
  tags = module.tags.tags
}

resource "azurerm_user_assigned_identity" "erport" {
  count               = local.expressroute == null ? 0 : 1
  name                = "id-erport-${local.r.code}"
  resource_group_name = azurerm_resource_group.secrets.name
  location            = local.r.location
  tags                = module.tags.tags
}

resource "azurerm_role_assignment" "erport" {
  count                = local.expressroute == null ? 0 : 1
  scope                = azurerm_key_vault.links.id
  role_definition_name = "Key Vault Secrets User"
  principal_id         = azurerm_user_assigned_identity.erport[0].principal_id
  principal_type       = "ServicePrincipal"
}

data "azurerm_key_vault_secret" "psk" {
  for_each     = local.vpn_sites
  name         = "vpn-psk-${each.key}"
  key_vault_id = azurerm_key_vault.links.id
}

module "hub" {
  source         = "../../../../modules/azure/network-hub"
  code           = local.r.code
  location       = local.r.location
  virtual_wan_id = local.core.virtual_wan_id
  hub_prefix     = local.nets.hub
  dns_prefix     = local.nets.dns
  region_block   = local.plan.block
  environments   = local.plan.environments
  firewall       = var.firewall
  expressroute   = local.expressroute
  expressroute_port = local.expressroute == null ? null : {
    macsec_cak_secret = "${azurerm_key_vault.links.vault_uri}secrets/macsec-cak"
    macsec_ckn_secret = "${azurerm_key_vault.links.vault_uri}secrets/macsec-ckn"
    identity_id       = azurerm_user_assigned_identity.erport[0].id
  }
  vpn_sites                       = { for k, v in local.vpn_sites : k => merge(v, { psk_secret_id = data.azurerm_key_vault_secret.psk[k].id }) }
  vpn_psks                        = { for k, s in data.azurerm_key_vault_secret.psk : k => s.value }
  dns_forwarders                  = var.dns_forwarders
  private_dns_zone_ids            = merge(local.core.private_dns_zone_ids, local.ai_links.zones)
  extra_vnet_ids                  = merge(local.identity_vnet, local.ai_links.vnets, { management = module.management.vnet_id })
  network_manager_id              = local.core.network_manager_id
  security_admin_configuration_id = local.core.security_admin_configuration_id
  log_analytics_workspace_id      = data.terraform_remote_state.logging.outputs.ops_workspace_id
  tags                            = module.tags.tags
  depends_on                      = [terraform_data.ip_plan_guard, azurerm_role_assignment.erport]
}
