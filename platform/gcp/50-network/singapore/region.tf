# The only file that differs between region folders.
locals {
  region        = "singapore"
  create_global = false
  interconnect  = null # IPsec to on-premises, AWS and Azure (docs/spec/network.md).
  vpn_sites = {
    onprem = { peer_ips = ["203.0.113.23"], asn = 65010 }
    aws    = { peer_ips = ["198.51.100.31", "198.51.100.32"], asn = 64600 }
    azure  = { peer_ips = ["198.51.100.41", "198.51.100.42"], asn = 65515 }
  }
}
