output "vnet_id" {
  description = "VNet to connect to the regional hub."
  value       = azurerm_virtual_network.this.id
}

output "runner_subnet_id" {
  description = "Subnet for the pipeline's own runners."
  value       = azurerm_subnet.this["runners"].id
}

output "endpoints" {
  description = "Private endpoints: target name => subresource and DNS zone ID."
  value       = { for k, e in azurerm_private_endpoint.this : k => { subresource = e.private_service_connection[0].subresource_names[0], zone = e.private_dns_zone_group[0].private_dns_zone_ids[0] } }
}

output "inbound" {
  description = "Inbound rules per subnet, for the tests."
  value       = { for k, n in azurerm_network_security_group.this : k => { for r in n.security_rule : r.name => r.access } }
}
