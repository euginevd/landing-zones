output "frontdoor_profile_id" {
  description = "Front Door profile, where teams add Private Link origins."
  value       = azurerm_cdn_frontdoor_profile.this.id
}

output "waf" {
  description = "Front Door WAF settings."
  value = {
    mode        = azurerm_cdn_frontdoor_firewall_policy.this.mode
    sku         = azurerm_cdn_frontdoor_profile.this.sku_name
    rule_sets   = [for r in azurerm_cdn_frontdoor_firewall_policy.this.managed_rule : "${r.type}/${r.version}"]
    rate_limits = [for r in azurerm_cdn_frontdoor_firewall_policy.this.custom_rule : r.rate_limit_threshold]
  }
}

output "edge_policies" {
  description = "Edge policy references and their scope."
  value = {
    set       = [for r in azurerm_management_group_policy_set_definition.edge.policy_definition_reference : r.reference_id]
    online    = azurerm_management_group_policy_assignment.online_public_ip.management_group_id
    ddos_rule = jsondecode(azurerm_policy_definition.ddos_critical.policy_rule)
  }
}
