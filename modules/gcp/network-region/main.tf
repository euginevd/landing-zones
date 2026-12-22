# One region of the GCP network (docs/spec/gcp.md section 6): subnets, NAT, inspection endpoints, hybrid links.

locals {
  hub          = var.networks["hub"]
  hub_project  = local.hub.project
  dns_inbound  = cidrhost(var.ranges.hub, 2)
  zones        = [for z in var.zones : "${var.location}-${z}"]
  associations = { for p in setproduct(keys(var.networks), local.zones) : "${p[0]}/${p[1]}" => { vpc = p[0], zone = p[1] } }
  tunnels = merge([for i, s in keys(var.vpn_sites) : { for t in [0, 1] : "${s}/${t}" => {
    site    = s
    index   = t
    peer    = length(var.vpn_sites[s].peer_ips) > 1 ? t : 0
    bgp_ip  = cidrhost("169.254.${40 + i}.${t * 4}/30", 1)
    peer_ip = cidrhost("169.254.${40 + i}.${t * 4}/30", 2)
  } }]...)
}

resource "google_compute_subnetwork" "hub" {
  project                  = local.hub_project
  name                     = "snet-hub-${var.code}"
  region                   = var.location
  network                  = local.hub.id
  ip_cidr_range            = var.ranges.hub
  private_ip_google_access = true
  log_config {
    aggregation_interval = "INTERVAL_5_SEC"
    flow_sampling        = 0.5
    metadata             = "INCLUDE_ALL_METADATA"
  }
}

# The fixed inbound DNS address that AWS and Azure forward gcp.reef.internal to.
resource "google_compute_address" "dns_inbound" {
  project      = local.hub_project
  name         = "dns-inbound-${var.code}"
  region       = var.location
  subnetwork   = google_compute_subnetwork.hub.id
  address_type = "INTERNAL"
  purpose      = "DNS_RESOLVER"
  address      = local.dns_inbound
}

resource "google_compute_router" "nat" {
  for_each = var.networks
  project  = each.value.project
  name     = "cr-${each.key}-${var.code}-nat"
  region   = var.location
  network  = each.value.id
}

resource "google_compute_router_nat" "this" {
  for_each                            = google_compute_router.nat
  project                             = each.value.project
  name                                = "nat-${each.key}-${var.code}"
  router                              = each.value.name
  region                              = var.location
  nat_ip_allocate_option              = "AUTO_ONLY"
  source_subnetwork_ip_ranges_to_nat  = "ALL_SUBNETWORKS_ALL_IP_RANGES"
  enable_endpoint_independent_mapping = false
  log_config {
    enable = true
    filter = "ERRORS_ONLY"
  }
}

# Cloud NGFW Enterprise: one endpoint per zone, associated with every VPC, so the org policy's inspection applies.
resource "google_network_security_firewall_endpoint" "this" {
  for_each           = var.firewall.type == "ngfw" ? toset(local.zones) : toset([])
  name               = "fwe-lz-${each.key}"
  parent             = "organizations/${var.org_id}"
  location           = each.key
  billing_project_id = local.hub_project
  labels             = var.labels
}

resource "google_network_security_firewall_endpoint_association" "this" {
  for_each          = var.firewall.type == "ngfw" ? local.associations : {}
  name              = "fwa-${each.value.vpc}-${each.value.zone}"
  parent            = "projects/${var.networks[each.value.vpc].project}"
  location          = each.value.zone
  network           = var.networks[each.value.vpc].id
  firewall_endpoint = google_network_security_firewall_endpoint.this[each.value.zone].id
  labels            = var.labels
}

resource "google_network_security_intercept_endpoint_group_association" "this" {
  for_each                                = var.firewall.type == "paloalto" ? var.networks : {}
  project                                 = each.value.project
  intercept_endpoint_group_association_id = "panos-${each.key}-${var.code}"
  location                                = "global"
  network                                 = each.value.id
  intercept_endpoint_group                = var.firewall.intercept_endpoint_group
  labels                                  = var.labels
}

# Hybrid: Cloud Router on the hub for interconnects and VPN, advertising every environment's ranges.
resource "google_compute_router" "hybrid" {
  count   = var.interconnect != null || length(var.vpn_sites) > 0 ? 1 : 0
  project = local.hub_project
  name    = "cr-hub-${var.code}"
  region  = var.location
  network = local.hub.id
  bgp {
    asn               = var.asn
    advertise_mode    = "CUSTOM"
    advertised_groups = ["ALL_SUBNETS"]
    dynamic "advertised_ip_ranges" {
      for_each = [for k in ["prod", "nonprod", "dev", "hub"] : var.ranges[k]]
      content {
        range = advertised_ip_ranges.value
      }
    }
  }
}

resource "google_compute_interconnect" "this" {
  for_each             = var.interconnect == null ? {} : { "1" = "AVAILABILITY_DOMAIN_1", "2" = "AVAILABILITY_DOMAIN_2" }
  project              = local.hub_project
  name                 = "ic-${var.code}-${each.key}"
  interconnect_type    = "DEDICATED"
  link_type            = var.interconnect.link_type
  requested_link_count = var.interconnect.links
  location             = var.interconnect.location
  customer_name        = "Reef Financial Group"
  noc_contact_email    = var.interconnect.noc_contact
  admin_enabled        = true
  macsec_enabled       = true
  requested_features   = ["IF_MACSEC"]
  macsec {
    fail_open = false
    pre_shared_keys {
      name = "ckn-${var.code}-${each.key}"
    }
  }
  labels = var.labels
}

resource "google_compute_interconnect_attachment" "this" {
  for_each      = google_compute_interconnect.this
  project       = local.hub_project
  name          = "ica-${var.code}-${each.key}"
  region        = var.location
  type          = "DEDICATED"
  interconnect  = each.value.id
  router        = google_compute_router.hybrid[0].id
  vlan_tag8021q = var.interconnect.vlan_ids[tonumber(each.key) - 1]
  bandwidth     = var.interconnect.bandwidth
  mtu           = "1500"
  admin_enabled = true
  labels        = var.labels
}

resource "google_compute_ha_vpn_gateway" "this" {
  count   = length(var.vpn_sites) > 0 ? 1 : 0
  project = local.hub_project
  name    = "vpngw-hub-${var.code}"
  region  = var.location
  network = local.hub.id
}

resource "google_compute_external_vpn_gateway" "site" {
  for_each        = var.vpn_sites
  project         = local.hub_project
  name            = "peer-${each.key}-${var.code}"
  redundancy_type = length(each.value.peer_ips) > 1 ? "TWO_IPS_REDUNDANCY" : "SINGLE_IP_INTERNALLY_REDUNDANT"
  dynamic "interface" {
    for_each = each.value.peer_ips
    content {
      id         = interface.key
      ip_address = interface.value
    }
  }
  labels = var.labels
}

data "google_secret_manager_secret_version" "psk" {
  for_each = var.vpn_sites
  project  = local.hub_project
  secret   = "vpn-psk-${each.key}-${var.code}"
}

resource "google_compute_vpn_tunnel" "this" {
  for_each                        = local.tunnels
  project                         = local.hub_project
  name                            = "vpn-${each.value.site}-${var.code}-${each.value.index}"
  region                          = var.location
  vpn_gateway                     = google_compute_ha_vpn_gateway.this[0].id
  vpn_gateway_interface           = each.value.index
  peer_external_gateway           = google_compute_external_vpn_gateway.site[each.value.site].id
  peer_external_gateway_interface = each.value.peer
  router                          = google_compute_router.hybrid[0].id
  shared_secret                   = data.google_secret_manager_secret_version.psk[each.value.site].secret_data
  ike_version                     = 2
  cipher_suite {
    phase1 {
      encryption = ["AES-GCM-256"]
      integrity  = []
      prf        = ["PRF-HMAC-SHA2-384"]
      dh         = ["Group-20"]
    }
    phase2 {
      encryption = ["AES-GCM-256"]
      integrity  = []
      pfs        = ["Group-20"]
    }
  }
}

resource "google_compute_router_interface" "vpn" {
  for_each   = local.tunnels
  project    = local.hub_project
  name       = "if-${google_compute_vpn_tunnel.this[each.key].name}"
  router     = google_compute_router.hybrid[0].name
  region     = var.location
  ip_range   = "${each.value.bgp_ip}/30"
  vpn_tunnel = google_compute_vpn_tunnel.this[each.key].name
}

resource "google_compute_router_peer" "vpn" {
  for_each                  = local.tunnels
  project                   = local.hub_project
  name                      = "bgp-${google_compute_vpn_tunnel.this[each.key].name}"
  router                    = google_compute_router.hybrid[0].name
  region                    = var.location
  interface                 = google_compute_router_interface.vpn[each.key].name
  peer_ip_address           = each.value.peer_ip
  peer_asn                  = var.vpn_sites[each.value.site].asn
  advertised_route_priority = 200
}

# Hybrid links join the NCC hub as spokes, so every VPC learns the routes.
resource "google_network_connectivity_spoke" "interconnect" {
  count    = var.interconnect != null ? 1 : 0
  project  = local.hub_project
  name     = "spoke-ic-${var.code}"
  location = var.location
  hub      = var.hub_id
  linked_interconnect_attachments {
    uris                       = [for a in google_compute_interconnect_attachment.this : a.self_link]
    site_to_site_data_transfer = false
  }
  labels = var.labels
}

resource "google_network_connectivity_spoke" "vpn" {
  count    = length(var.vpn_sites) > 0 ? 1 : 0
  project  = local.hub_project
  name     = "spoke-vpn-${var.code}"
  location = var.location
  hub      = var.hub_id
  linked_vpn_tunnels {
    uris                       = [for t in google_compute_vpn_tunnel.this : t.self_link]
    site_to_site_data_transfer = false
  }
  labels = var.labels
}
