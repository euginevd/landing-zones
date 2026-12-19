output "account" {
  description = "Account, subscription or project name: team-app-env, cut to max_length."
  value       = local.account
}

output "repo" {
  description = "Team repo name: team-app."
  value       = "${var.team}-${var.app}"
}

output "prefix" {
  description = "Resource name prefix: team-app-env-region. Append the resource type."
  value       = local.prefix
}

output "region_code" {
  description = "Three-letter region code, or null."
  value       = local.region_code
}

output "cloud_regions" {
  description = "Cloud region names for each region folder, per cloud."
  value       = local.cloud_regions
}

output "group_prefix" {
  description = "Entra group name prefix: cld-team-app-env. Append the role."
  value       = "cld-${local.full_account}"
}
