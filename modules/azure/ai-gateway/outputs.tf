output "gateway_url" {
  description = "Private gateway endpoint for agents."
  value       = "${azurerm_api_management.this.gateway_url}/${azurerm_api_management_api.openai.path}"
}

output "vnet_id" {
  description = "AI platform VNet, connected to the hub."
  value       = azurerm_virtual_network.this.id
}

output "apim_dns_zone_id" {
  description = "Private zone for the gateway's hostnames, linked to the resolver."
  value       = azurerm_private_dns_zone.apim.id
}

output "accounts" {
  description = "Model accounts by region code, with their protections."
  value = { for k, a in azurerm_cognitive_account.this : k => {
    id            = a.id
    location      = a.location
    local_auth    = a.local_auth_enabled
    public_access = a.public_network_access_enabled
    cmk           = length(a.customer_managed_key) > 0
  } }
}

output "deployments" {
  description = "Model deployments by region/name, with SKU and content filter."
  value       = { for k, d in azurerm_cognitive_deployment.this : k => { sku = d.sku[0].name, rai_policy = d.rai_policy_name, model = d.model[0].name } }
}

output "content_filters" {
  description = "Content Safety filters on every deployment."
  value       = local.content_filters
}

output "team_access" {
  description = "Per-team approved deployments and token limits enforced by the gateway."
  value       = local.active_teams
}

output "suspended_teams" {
  description = "Teams stopped by the kill switch."
  value       = sort([for k, t in var.teams : k if t.suspended])
}

output "policy_xml" {
  description = "Gateway API policy, for the tests."
  value       = azurerm_api_management_api_policy.openai.xml_content
}
