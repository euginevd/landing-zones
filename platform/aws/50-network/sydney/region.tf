# The only file that differs between region folders.
locals {
  region            = "ap-southeast-2"
  region_code       = "syd"
  azs               = ["ap-southeast-2a", "ap-southeast-2b"]
  create_global     = true # IPAM, Cloud WAN, DX gateway, delegations and CloudFront policies, created once from Sydney.
  firewall_log_days = 90
  direct_connect = {
    location          = "EqSY3"
    bandwidth         = "10Gbps"
    macsec_secret_arn = "arn:aws:secretsmanager:ap-southeast-2:${local.network_account}:secret:lz/dx/macsec-syd"
    vlan              = 101
    customer_asn      = 65010
    vpn_peer_ip       = "203.0.113.10"
  }
  cloud_vpn_peers = {}
}
