output "ipam_id" {
  description = "IPAM ID."
  value       = aws_vpc_ipam.this.id
}

output "env_pool_ids" {
  description = "\"<region>-<environment>\" => IPAM pool ID."
  value       = { for k, p in aws_vpc_ipam_pool.env : k => p.id }
}

output "env_pool_cidrs" {
  description = "\"<region>-<environment>\" => CIDR."
  value       = { for k, p in aws_vpc_ipam_pool_cidr.env : k => p.cidr }
}

output "global_network_id" {
  description = "Network Manager global network ID."
  value       = aws_networkmanager_global_network.this.id
}

output "core_network_id" {
  description = "Cloud WAN core network ID."
  value       = aws_networkmanager_core_network.this.id
}

output "core_network_arn" {
  description = "Cloud WAN core network ARN."
  value       = aws_networkmanager_core_network.this.arn
}

output "core_network_policy" {
  description = "The core network policy, decoded, for tests and review."
  value       = local.policy
}

output "dx_gateway_id" {
  description = "Direct Connect gateway ID."
  value       = aws_dx_gateway.this.id
}
