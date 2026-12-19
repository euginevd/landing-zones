# Differs between region folders, along with ai.tf (Sydney only).
locals {
  region        = "sydney"
  create_global = true # Virtual WAN, DDoS plan, Private Link zones, AVNM and Front Door, created once from Sydney.
  expressroute = {
    peering_location = "Equinix-Sydney-SY3"
    bandwidth_gbps   = 10
    circuit_gbps     = 5
    vlan_id          = 201
    peer_asn         = 65010
    primary_subnet   = "169.254.20.0/30"
    secondary_subnet = "169.254.20.4/30"
  }
  vpn_sites = {
    onprem = { ip = "203.0.113.11", asn = 65010, bgp_peer = "169.254.21.1" }
  }
}
