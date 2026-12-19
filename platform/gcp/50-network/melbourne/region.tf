# The only file that differs between region folders.
locals {
  region        = "melbourne"
  create_global = false
  interconnect = {
    location = "https://www.googleapis.com/compute/v1/projects/bank-infra-network/global/interconnectLocations/mel-zone1-2600"
    vlan_ids = [311, 312]
  }
  vpn_sites = {
    onprem = { peer_ips = ["203.0.113.22"], asn = 65010 }
  }
}
