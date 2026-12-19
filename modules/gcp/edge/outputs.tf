output "address" {
  description = "Global anycast IP of the central load balancer."
  value       = google_compute_global_address.edge.address
}

output "waf" {
  description = "Cloud Armor policy: preconfigured rules and adaptive protection."
  value = {
    rules    = values(local.waf)
    adaptive = google_compute_security_policy.edge.adaptive_protection_config[0].layer_7_ddos_defense_config[0].enable
  }
}

output "apps" {
  description = "App => backend service and its Cloud Armor policy."
  value       = { for k, b in google_compute_backend_service.app : k => { security_policy = b.security_policy, scheme = b.load_balancing_scheme } }
}

output "unprotected_check" {
  description = "The SCC custom module that flags backends without Cloud Armor."
  value       = google_scc_management_organization_security_health_analytics_custom_module.no_armor.custom_config[0].predicate[0].expression
}
