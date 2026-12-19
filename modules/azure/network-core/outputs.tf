output "virtual_wan_id" {
  description = "Virtual WAN ID."
  value       = azurerm_virtual_wan.this.id
}

output "ddos_plan_id" {
  description = "DDoS Network Protection plan ID."
  value       = azurerm_network_ddos_protection_plan.this.id
}

output "private_dns_zone_ids" {
  description = "Private Link and internal zone IDs by name."
  value       = merge({ for k, z in azurerm_private_dns_zone.private_link : k => z.id }, { (var.internal_zone) = azurerm_private_dns_zone.internal.id })
}

output "network_manager_id" {
  description = "AVNM ID."
  value       = azurerm_network_manager.this.id
}

output "security_admin_configuration_id" {
  description = "Security admin configuration, deployed per region by the hubs."
  value       = azurerm_network_manager_security_admin_configuration.this.id
}

output "ipam_pools" {
  description = "IPAM pool IDs: azure, per region and per region-environment."
  value = merge(
    { azure = azurerm_network_manager_ipam_pool.azure.id },
    { for k, p in azurerm_network_manager_ipam_pool.region : k => p.id },
    { for k, p in azurerm_network_manager_ipam_pool.environment : k => p.id }
  )
}

output "ipam_ranges" {
  description = "IPAM pool ranges by pool key, for the tests and vending."
  value = merge(
    { azure = azurerm_network_manager_ipam_pool.azure.address_prefixes[0] },
    { for k, p in azurerm_network_manager_ipam_pool.region : k => p.address_prefixes[0] },
    { for k, p in azurerm_network_manager_ipam_pool.environment : k => p.address_prefixes[0] }
  )
}

output "admin_rules" {
  description = "Security admin rules: name => action and ports."
  value = merge(
    { (azurerm_network_manager_admin_rule.deny_internet_high_risk.name) = { action = azurerm_network_manager_admin_rule.deny_internet_high_risk.action, ports = azurerm_network_manager_admin_rule.deny_internet_high_risk.destination_port_ranges } },
    { for k, r in azurerm_network_manager_admin_rule.deny_prod_nonprod : r.name => { action = r.action, ports = r.destination_port_ranges } }
  )
}
