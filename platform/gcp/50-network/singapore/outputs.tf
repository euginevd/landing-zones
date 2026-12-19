output "core" {
  description = "Global network pieces, read by Melbourne, Singapore and vending (Sydney only)."
  value = local.create_global ? {
    networks        = module.core[0].networks
    hub_id          = module.core[0].hub_id
    internal_ranges = module.core[0].internal_ranges
    org_rules       = module.core[0].org_rules
    dns             = module.core[0].dns
    inspection      = module.core[0].security_profile_group
  } : null
}

output "region" {
  description = "This region's DNS address, inspection and hybrid links."
  value = {
    dns_inbound  = module.region.dns_inbound_ip
    inspection   = module.region.inspection
    interconnect = module.region.interconnect
    vpn_tunnels  = module.region.vpn_tunnels
    hub_subnet   = module.region.hub_subnet
  }
}

output "edge" {
  description = "Central load balancer (Sydney only)."
  value       = local.create_global ? { address = module.edge[0].address, waf = module.edge[0].waf, apps = module.edge[0].apps } : null
}

output "ai_gateway" {
  description = "AI gateway URL, Agent Gateways and team products (Sydney only)."
  value       = local.create_global ? { url = module.ai_gateway[0].url, agent_gateways = module.ai_gateway[0].agent_gateways, teams = module.ai_gateway[0].team_products, model_armor = module.ai_gateway[0].model_armor } : null
}
