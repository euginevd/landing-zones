# The only file that differs between region folders.
locals {
  region        = "melbourne"
  create_global = false
  expressroute = {
    peering_location = "Equinix-Melbourne-ME1"
    bandwidth_gbps   = 10
    circuit_gbps     = 5
    vlan_id          = 202
    peer_asn         = 65010
    primary_subnet   = "169.254.22.0/30"
    secondary_subnet = "169.254.22.4/30"
  }
  vpn_sites = {
    onprem = { ip = "203.0.113.12", asn = 65010, bgp_peer = "169.254.23.1" }
  }
}
