# ExpressRoute Direct into the hub, MACsec on both links, with VPN as backup (docs/spec/network.md section 3).
locals {
  er = var.expressroute
}

resource "azurerm_express_route_port" "this" {
  count               = local.er == null ? 0 : 1
  name                = "erport-lz-${var.code}"
  resource_group_name = azurerm_resource_group.hub.name
  location            = var.location
  peering_location    = local.er.peering_location
  bandwidth_in_gbps   = local.er.bandwidth_gbps
  encapsulation       = "QinQ"
  billing_type        = "MeteredData"
  tags                = var.tags

  identity {
    type         = "UserAssigned"
    identity_ids = [var.expressroute_port.identity_id]
  }
  link1 {
    admin_enabled                 = true
    macsec_cipher                 = "GcmAesXpn256"
    macsec_cak_keyvault_secret_id = var.expressroute_port.macsec_cak_secret
    macsec_ckn_keyvault_secret_id = var.expressroute_port.macsec_ckn_secret
    macsec_sci_enabled            = true
  }
  link2 {
    admin_enabled                 = true
    macsec_cipher                 = "GcmAesXpn256"
    macsec_cak_keyvault_secret_id = var.expressroute_port.macsec_cak_secret
    macsec_ckn_keyvault_secret_id = var.expressroute_port.macsec_ckn_secret
    macsec_sci_enabled            = true
  }
}

resource "azurerm_express_route_circuit" "this" {
  count                 = local.er == null ? 0 : 1
  name                  = "erc-lz-${var.code}"
  resource_group_name   = azurerm_resource_group.hub.name
  location              = var.location
  express_route_port_id = azurerm_express_route_port.this[0].id
  bandwidth_in_gbps     = local.er.circuit_gbps
  tags                  = var.tags
  sku {
    tier   = "Premium"
    family = "MeteredData"
  }
}

resource "azurerm_express_route_circuit_peering" "private" {
  count                         = local.er == null ? 0 : 1
  peering_type                  = "AzurePrivatePeering"
  express_route_circuit_name    = azurerm_express_route_circuit.this[0].name
  resource_group_name           = azurerm_resource_group.hub.name
  vlan_id                       = local.er.vlan_id
  peer_asn                      = local.er.peer_asn
  primary_peer_address_prefix   = local.er.primary_subnet
  secondary_peer_address_prefix = local.er.secondary_subnet
  ipv4_enabled                  = true
}

resource "azurerm_express_route_gateway" "this" {
  count               = local.er == null ? 0 : 1
  name                = "ergw-lz-${var.code}"
  resource_group_name = azurerm_resource_group.hub.name
  location            = var.location
  virtual_hub_id      = azurerm_virtual_hub.this.id
  scale_units         = 2
  tags                = var.tags
}

resource "azurerm_express_route_connection" "this" {
  count                            = local.er == null ? 0 : 1
  name                             = "erconn-lz-${var.code}"
  express_route_gateway_id         = azurerm_express_route_gateway.this[0].id
  express_route_circuit_peering_id = azurerm_express_route_circuit_peering.private[0].id
  internet_security_enabled        = true
  routing_weight                   = 10
}

# Site-to-site VPN: backup to on-premises, and the IPsec fallback to AWS and GCP.
resource "azurerm_vpn_gateway" "this" {
  count               = length(var.vpn_sites) > 0 ? 1 : 0
  name                = "vpngw-lz-${var.code}"
  resource_group_name = azurerm_resource_group.hub.name
  location            = var.location
  virtual_hub_id      = azurerm_virtual_hub.this.id
  scale_unit          = 2
  routing_preference  = "Microsoft Network"
  tags                = var.tags
  bgp_settings {
    asn         = 65515
    peer_weight = 0
  }
}

resource "azurerm_vpn_site" "this" {
  for_each            = var.vpn_sites
  name                = "vst-${each.key}-${var.code}"
  resource_group_name = azurerm_resource_group.hub.name
  location            = var.location
  virtual_wan_id      = var.virtual_wan_id
  tags                = var.tags
  link {
    name       = "link-1"
    ip_address = each.value.ip
    bgp {
      asn             = each.value.asn
      peering_address = each.value.bgp_peer
    }
  }
}

resource "azurerm_vpn_gateway_connection" "this" {
  for_each                  = var.vpn_sites
  name                      = "vpnconn-${each.key}-${var.code}"
  vpn_gateway_id            = azurerm_vpn_gateway.this[0].id
  remote_vpn_site_id        = azurerm_vpn_site.this[each.key].id
  internet_security_enabled = true

  vpn_link {
    name             = "link-1"
    vpn_site_link_id = "${azurerm_vpn_site.this[each.key].id}/vpnSiteLinks/link-1"
    bgp_enabled      = true
    protocol         = "IKEv2"
    shared_key       = var.vpn_psks[each.key]
    ipsec_policy {
      encryption_algorithm     = "GCMAES256"
      integrity_algorithm      = "GCMAES256"
      ike_encryption_algorithm = "GCMAES256"
      ike_integrity_algorithm  = "SHA384"
      dh_group                 = "ECP384"
      pfs_group                = "ECP384"
      sa_data_size_kb          = 102400000
      sa_lifetime_sec          = 3600
    }
  }
}
