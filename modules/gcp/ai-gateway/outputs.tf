output "url" {
  description = "Private gateway address teams call."
  value       = "https://ai.${trimsuffix(var.network.dns_name, ".")}"
}

output "endpoints" {
  description = "Vertex AI regional endpoints behind the gateway."
  value       = local.endpoints
}

output "agent_gateways" {
  description = "<region>/<path> => Agent Gateway ID."
  value       = { for k, g in google_network_services_agent_gateway.this : k => g.id }
}

output "team_products" {
  description = "Team => API product with its models and quota."
  value       = { for k, p in google_apigee_api_product.team : k => { name = p.name, models = var.teams[k].models, tokens_per_minute = var.teams[k].tokens_per_minute } }
}

output "model_armor" {
  description = "Template per region and the org floor."
  value       = { templates = { for k, t in google_model_armor_template.default : k => t.id }, floor_enforced = google_model_armor_floorsetting.org.enable_floor_setting_enforcement }
}

output "protection" {
  description = "Settings the tests check."
  value = {
    vpc_peering = !google_apigee_organization.this.disable_vpc_peering
    cmek        = google_apigee_organization.this.runtime_database_encryption_key_name != null
    locations   = [for i in google_apigee_instance.this : i.location]
    targets     = [for t in google_apigee_target_server.vertex : t.host]
  }
}

output "suspended_teams" {
  description = "Teams stopped by the kill switch."
  value       = sort([for k, t in var.teams : k if t.suspended])
}
