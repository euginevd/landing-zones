# The only file that differs between region folders.
locals {
  region        = "sydney"
  create_global = true # VPCs, NCC hub, DNS, org firewall and the central load balancer, created once from Sydney.
  interconnect = {
    location = "https://www.googleapis.com/compute/v1/projects/reef-infra-network/global/interconnectLocations/syd-zone1-1605"
    vlan_ids = [301, 302]
  }
  vpn_sites = {
    onprem = { peer_ips = ["203.0.113.21"], asn = 65010 }
  }
}
