output "plan" {
  description = "cloud => region => { block, environments = { env => cidr } }."
  value       = local.plan
}

output "overlaps" {
  description = "Any ranges that overlap. Must be empty."
  value       = local.overlaps
}

output "onprem_ranges" {
  description = "On-premises ranges, for routes and firewall rules."
  value       = var.onprem_ranges
}

output "cloud_blocks" {
  description = "Each cloud's /11."
  value       = var.cloud_blocks
}
