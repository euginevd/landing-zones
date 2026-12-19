output "dns_inbound_ip" {
  description = "Inbound DNS forwarder IP."
  value       = google_compute_address.dns_inbound.address
}

output "inspection" {
  description = "Firewall type, and the VPCs and zones it covers."
  value = {
    type         = var.firewall.type
    associations = var.firewall.type == "ngfw" ? keys(google_network_security_firewall_endpoint_association.this) : keys(google_network_security_intercept_endpoint_group_association.this)
  }
}

output "interconnect" {
  description = "Interconnects and whether MACsec is on."
  value       = { for k, i in google_compute_interconnect.this : k => { macsec = i.macsec_enabled, location = i.location } }
}

output "vpn_tunnels" {
  description = "VPN tunnels by site/index, with IKE version and cipher."
  value       = { for k, t in google_compute_vpn_tunnel.this : k => { ike = t.ike_version, cipher = t.cipher_suite[0].phase1[0].encryption } }
}

output "nat" {
  description = "Cloud NAT per VPC."
  value       = keys(google_compute_router_nat.this)
}

output "hub_subnet" {
  description = "Hub subnet ID in this region."
  value       = google_compute_subnetwork.hub.id
}
