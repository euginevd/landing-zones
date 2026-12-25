output "vpc_ids" {
  description = "Hub VPC IDs: inspection and endpoints."
  value       = { for k, v in aws_vpc.this : k => v.id }
}

output "vpc_cidrs" {
  description = "Hub VPC CIDRs."
  value       = local.vpcs
}

output "firewall_vendor" {
  description = "Inspection firewall in use."
  value       = var.firewall_vendor
}

output "destination_lists" {
  description = "Approved destination => prefix list of the app networks that may reach it."
  value       = { for name, list in aws_ec2_managed_prefix_list.app_destination : name => list.id }
}

output "on_prem_list" {
  description = "Prefix list of the apps the on-premises networks may reach."
  value       = aws_ec2_managed_prefix_list.on_prem.id
}

output "dns_profile_id" {
  description = "Route 53 Profile shared with every VPC (endpoint zones and forwarding rules)."
  value       = aws_route53profiles_profile.this.id
}

output "execute_api_endpoint_id" {
  description = "Shared execute-api endpoint: a team's private API Gateway API allows calls through this one only."
  value       = aws_vpc_endpoint.interface["execute-api"].id
}

output "resolver_inbound_endpoint_id" {
  description = "Inbound Resolver endpoint, for on-premises and other clouds to forward to."
  value       = aws_route53_resolver_endpoint.this["INBOUND"].id
}

output "vpn_peers" {
  description = "VPN peers attached to the hybrid segment."
  value       = keys(local.vpn_peers)
}
