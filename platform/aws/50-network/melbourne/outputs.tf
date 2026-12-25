output "core" {
  description = "Global network IDs, read by the other region folders and tenants."
  value = {
    ipam_id           = local.core.ipam_id
    env_pool_ids      = local.core.env_pool_ids
    global_network_id = local.core.global_network_id
    core_network_id   = local.core.core_network_id
    core_network_arn  = local.core.core_network_arn
    dx_gateway_id     = local.core.dx_gateway_id
  }
}

output "hub" {
  description = "This region's hub: VPCs, firewall vendor and DNS profile."
  value = {
    vpc_ids           = module.hub.vpc_ids
    vpc_cidrs         = module.hub.vpc_cidrs
    firewall_vendor   = module.hub.firewall_vendor
    destination_lists = module.hub.destination_lists
    on_prem_list      = module.hub.on_prem_list
    dns_profile_id    = module.hub.dns_profile_id
    execute_api_id    = module.hub.execute_api_endpoint_id
  }
}

output "fms_policy_ids" {
  description = "Firewall Manager policies in this region."
  value       = module.edge.policy_ids
}
