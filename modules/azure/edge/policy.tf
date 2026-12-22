locals {
  builtin = {
    appgw_waf     = "/providers/Microsoft.Authorization/policyDefinitions/564feb30-bf6a-4854-b4bb-0d2d2d1e6c66"
    frontdoor_waf = "/providers/Microsoft.Authorization/policyDefinitions/055aa869-bc98-4af8-bafc-23f1ab6ffe2c"
  }
}

# DDoS Network Protection on public IPs of critical workloads; anything else is flagged.
resource "azurerm_policy_definition" "ddos_critical" {
  name                = "lz-ddos-critical-public-ip"
  display_name        = "Public IPs in the critical tier need DDoS Network Protection"
  policy_type         = "Custom"
  mode                = "Indexed"
  management_group_id = var.reef_mg_id
  metadata            = jsonencode({ category = "Network", control = "edge" })
  policy_rule = jsonencode({
    if = { allOf = [
      { field = "type", equals = "Microsoft.Network/publicIPAddresses" },
      { field = "tags['criticality']", equals = "critical" },
      { field = "Microsoft.Network/publicIPAddresses/ddosSettings.protectionMode", notEquals = "Enabled" },
    ] }
    then = { effect = "Audit" }
  })
}

# In Online, a public IP is only allowed on an Application Gateway, the approved direct-ingress exception.
resource "azurerm_policy_definition" "online_public_ip" {
  name                = "lz-online-public-ip-appgw-only"
  display_name        = "Online public IPs only for Application Gateway"
  policy_type         = "Custom"
  mode                = "All"
  management_group_id = var.reef_mg_id
  metadata            = jsonencode({ category = "Network", control = "edge" })
  policy_rule = jsonencode({
    if = { allOf = [
      { field = "type", equals = "Microsoft.Network/publicIPAddresses" },
      { field = "tags['lz-ingress']", notEquals = "appgw" },
    ] }
    then = { effect = "Deny" }
  })
}

resource "azurerm_management_group_policy_set_definition" "edge" {
  name                = "lz-edge"
  display_name        = "Edge: WAF everywhere, DDoS on critical public IPs"
  policy_type         = "Custom"
  management_group_id = var.reef_mg_id

  policy_definition_reference {
    reference_id         = "appgw-waf"
    policy_definition_id = local.builtin.appgw_waf
    parameter_values     = jsonencode({ effect = { value = "Deny" } })
  }
  policy_definition_reference {
    reference_id         = "frontdoor-waf"
    policy_definition_id = local.builtin.frontdoor_waf
    parameter_values     = jsonencode({ effect = { value = "Deny" } })
  }
  policy_definition_reference {
    reference_id         = "ddos-critical"
    policy_definition_id = azurerm_policy_definition.ddos_critical.id
  }
}

resource "azurerm_management_group_policy_assignment" "edge" {
  name                 = "lz-edge"
  display_name         = "Edge: WAF everywhere, DDoS on critical public IPs"
  management_group_id  = var.reef_mg_id
  policy_definition_id = azurerm_management_group_policy_set_definition.edge.id
  non_compliance_message {
    content = "Public apps go through Front Door with WAF; direct ingress needs an approved Application Gateway with WAF (docs/spec/azure.md section 7)."
  }
}

resource "azurerm_management_group_policy_assignment" "online_public_ip" {
  name                 = "lz-online-pip"
  display_name         = "Online public IPs only for Application Gateway"
  management_group_id  = var.online_mg_id
  policy_definition_id = azurerm_policy_definition.online_public_ip.id
  non_compliance_message {
    content = "Use Front Door. A public IP needs an approved exception and the lz-ingress=appgw tag."
  }
}
