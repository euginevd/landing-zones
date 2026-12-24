# The only file that differs between region folders.
locals {
  region            = "ap-southeast-4"
  region_code       = "mel"
  azs               = ["ap-southeast-4a", "ap-southeast-4b"]
  create_global     = false
  firewall_log_days = 90
  direct_connect = {
    location          = "EqME2"
    bandwidth         = "10Gbps"
    macsec_secret_arn = "arn:aws:secretsmanager:ap-southeast-4:${local.network_account}:secret:lz/dx/macsec-mel"
    vlan              = 102
    customer_asn      = 65011
    vpn_peer_ip       = "203.0.113.11"
  }
  cloud_vpn_peers = {}
}
