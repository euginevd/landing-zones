output "hub_id" {
  description = "Virtual hub ID, where vending connects team VNets."
  value       = azurerm_virtual_hub.this.id
}

output "firewall" {
  description = "Hub firewall type and the routing intent next hop."
  value       = { type = var.firewall.type, id = local.firewall_id, sku = local.azure_fw ? azurerm_firewall.this[0].sku_tier : "Cloud NGFW" }
}

output "routing_intent" {
  description = "Routing policies and their next hop."
  value       = { for p in azurerm_virtual_hub_routing_intent.this.routing_policy : p.name => { destinations = p.destinations, next_hop = p.next_hop } }
}

output "dns_resolver_ip" {
  description = "Inbound resolver IP, the target for on-premises and other clouds."
  value       = azurerm_private_dns_resolver_inbound_endpoint.this.ip_configurations[0].private_ip_address
}

output "expressroute" {
  description = "ExpressRoute Direct settings, or null."
  value = local.er == null ? null : {
    macsec_cipher = [azurerm_express_route_port.this[0].link1[0].macsec_cipher, azurerm_express_route_port.this[0].link2[0].macsec_cipher]
    circuit_id    = azurerm_express_route_circuit.this[0].id
  }
}

output "vpn_sites" {
  description = "VPN sites and their IPsec settings."
  value       = { for k, c in azurerm_vpn_gateway_connection.this : k => { protocol = c.vpn_link[0].protocol, encryption = c.vpn_link[0].ipsec_policy[0].encryption_algorithm } }
}

output "firewall_rules" {
  description = "Baseline rule collections (Azure Firewall only)."
  value       = local.azure_fw ? { for c in azurerm_firewall_policy_rule_collection_group.baseline[0].network_rule_collection : c.name => c.action } : {}
}

output "idps_mode" {
  description = "IDPS mode on Azure Firewall Premium."
  value       = local.azure_fw ? azurerm_firewall_policy.this[0].intrusion_detection[0].mode : "panorama"
}

output "connections" {
  description = "Platform VNets connected to this hub."
  value       = { for k, c in azurerm_virtual_hub_connection.extra : k => c.remote_virtual_network_id }
}
