output "networks" {
  description = "VPC key => id, self link and project."
  value       = { for k, n in google_compute_network.this : k => { id = n.id, self_link = n.self_link, project = n.project } }
}

output "hub_id" {
  description = "NCC hub ID."
  value       = google_network_connectivity_hub.this.id
}

output "spokes" {
  description = "VPC spokes on the hub."
  value       = keys(google_network_connectivity_spoke.vpc)
}

output "internal_ranges" {
  description = "region/vpc => reserved internal range ID and CIDR, for vending."
  value       = { for k, r in google_network_connectivity_internal_range.reserved : k => { id = r.id, cidr = r.ip_cidr_range } }
}

output "security_profile_group" {
  description = "Inspection profile group, and which firewall it uses."
  value       = { id = google_network_security_security_profile_group.this.id, type = var.firewall.type }
}

output "org_rules" {
  description = "Org firewall rules by name: priority, direction, action and ranges."
  value       = { for k, r in google_compute_firewall_policy_rule.org : k => { priority = r.priority, action = r.action, direction = r.direction, src = r.match[0].src_ip_ranges, dst = r.match[0].dest_ip_ranges } }
}

output "dns" {
  description = "Internal zone and forwarded domains."
  value       = { internal = google_dns_managed_zone.internal.dns_name, forwarded = { for k, z in google_dns_managed_zone.forward : k => [for t in z.forwarding_config[0].target_name_servers : t.ipv4_address] } }
}
