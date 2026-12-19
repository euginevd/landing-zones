# Direct Connect with MACsec into the DX gateway (hybrid segment), Site-to-Site VPN as backup, and IPsec to other clouds.

locals {
  vpn_peers = merge(
    var.direct_connect == null ? {} : { onprem = { ip = var.direct_connect.vpn_peer_ip, asn = var.direct_connect.customer_asn } },
    var.cloud_vpn_peers,
  )
}

resource "aws_dx_connection" "this" {
  count           = var.direct_connect == null ? 0 : 1
  region          = var.region
  name            = "${local.name}-dx"
  location        = var.direct_connect.location
  bandwidth       = var.direct_connect.bandwidth
  request_macsec  = true
  encryption_mode = "must_encrypt"
  skip_destroy    = true
}

resource "aws_dx_macsec_key_association" "this" {
  count         = var.direct_connect == null ? 0 : 1
  region        = var.region
  connection_id = aws_dx_connection.this[0].id
  secret_arn    = var.direct_connect.macsec_secret_arn
}

resource "aws_dx_transit_virtual_interface" "this" {
  count          = var.direct_connect == null ? 0 : 1
  region         = var.region
  name           = "${local.name}-tvif"
  connection_id  = aws_dx_connection.this[0].id
  dx_gateway_id  = var.dx_gateway_id
  vlan           = var.direct_connect.vlan
  address_family = "ipv4"
  bgp_asn        = var.direct_connect.customer_asn
  mtu            = 8500
}

resource "aws_customer_gateway" "this" {
  for_each   = local.vpn_peers
  region     = var.region
  bgp_asn    = each.value.asn
  ip_address = each.value.ip
  type       = "ipsec.1"
  tags       = { Name = "${local.name}-${each.key}" }
}

resource "aws_vpn_connection" "this" {
  for_each              = local.vpn_peers
  region                = var.region
  customer_gateway_id   = aws_customer_gateway.this[each.key].id
  type                  = "ipsec.1"
  preshared_key_storage = "SecretsManager"
  tunnel1_ike_versions  = ["ikev2"]
  tunnel2_ike_versions  = ["ikev2"]
  tags                  = { Name = "${local.name}-${each.key}" }
}

resource "aws_networkmanager_site_to_site_vpn_attachment" "this" {
  for_each           = local.vpn_peers
  core_network_id    = var.core_network_id
  vpn_connection_arn = aws_vpn_connection.this[each.key].arn
  tags               = { Name = "${local.name}-${each.key}", segment = "hybrid" }
}
