# The only file that differs between region folders.
locals {
  region        = "singapore"
  create_global = false
  expressroute  = null # No on-premises link in Singapore; it reaches on-premises through the Virtual WAN.
  # Assumed, as for AWS: no multicloud interconnect in Singapore yet, so IPsec to AWS and GCP.
  vpn_sites = {
    aws = { ip = "203.0.113.50", asn = 64600, bgp_peer = "169.254.30.1" }
    gcp = { ip = "203.0.113.60", asn = 65520, bgp_peer = "169.254.31.1" }
  }
}
