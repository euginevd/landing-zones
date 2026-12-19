output "core" {
  description = "Global network pieces, read by Melbourne, Singapore and vending."
  value = local.create_global ? {
    virtual_wan_id                  = module.core[0].virtual_wan_id
    ddos_plan_id                    = module.core[0].ddos_plan_id
    private_dns_zone_ids            = module.core[0].private_dns_zone_ids
    network_manager_id              = module.core[0].network_manager_id
    security_admin_configuration_id = module.core[0].security_admin_configuration_id
    ipam_pools                      = module.core[0].ipam_pools
    ipam_ranges                     = module.core[0].ipam_ranges
    admin_rules                     = module.core[0].admin_rules
  } : local.core
}

output "hub" {
  description = "This region's hub: ID, firewall, routing intent, resolver IP, links."
  value = {
    id             = module.hub.hub_id
    firewall       = module.hub.firewall
    routing_intent = module.hub.routing_intent
    dns_resolver   = module.hub.dns_resolver_ip
    expressroute   = module.hub.expressroute
    vpn_sites      = module.hub.vpn_sites
  }
}

output "edge" {
  description = "Front Door profile and WAF settings (Sydney only)."
  value       = local.create_global ? { frontdoor_profile_id = module.edge[0].frontdoor_profile_id, waf = module.edge[0].waf, policies = module.edge[0].edge_policies } : null
}
