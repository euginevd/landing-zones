# The only file that differs between region folders.
locals {
  region            = "ap-southeast-1"
  region_code       = "sin"
  azs               = ["ap-southeast-1a", "ap-southeast-1b"]
  create_global     = false
  firewall_log_days = 1    # The shortest CloudWatch allows: the copy to keep is in Sydney (decision 0084).
  direct_connect    = null # No on-premises link in Singapore; it reaches on-premises over Cloud WAN.
  # Assumed: Interconnect - multicloud isn't offered in Singapore yet, so IPsec to Azure and GCP.
  cloud_vpn_peers = {
    azure = { ip = "203.0.113.30", asn = 65515 }
    gcp   = { ip = "203.0.113.40", asn = 65520 }
  }
}
