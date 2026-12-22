# Clean recovery (docs/runbooks/clean-recovery.md, decision 0078): an empty Melbourne landing spot in sec-recovery, no network path out.
locals {
  recovery_denied_types = [
    "Microsoft.Network/virtualNetworks/virtualNetworkPeerings",
    "Microsoft.Network/virtualNetworkGateways",
    "Microsoft.Network/connections",
    "Microsoft.Network/expressRouteCircuits",
    "Microsoft.Network/vpnGateways",
    "Microsoft.Network/virtualHubs",
    "Microsoft.Network/privateLinkServices",
    "Microsoft.Network/privateEndpoints",
    "Microsoft.Network/virtualWans",
    "Microsoft.Network/publicIPAddresses",
    "Microsoft.Network/publicIPPrefixes",
    "Microsoft.Network/natGateways",
  ]
  roles = {
    contributor     = "/providers/Microsoft.Authorization/roleDefinitions/b24988ac-6181-4e5c-a4ac-9a37f5a50fa3"
    backup_operator = "/providers/Microsoft.Authorization/roleDefinitions/00c29273-979b-4161-815c-10b084fb9324"
  }
}

resource "azurerm_resource_group" "recovery" {
  provider = azurerm.recovery
  name     = "rg-lz-recovery-mel"
  location = "australiasoutheast"
  tags     = module.tags.tags
}

resource "azurerm_policy_definition" "recovery_isolation" {
  provider     = azurerm.recovery
  name         = "lz-recovery-isolation"
  display_name = "Clean recovery: no peering, gateways, private links, public IPs or NAT"
  policy_type  = "Custom"
  mode         = "All"
  policy_rule = jsonencode({
    if   = { field = "type", in = local.recovery_denied_types }
    then = { effect = "deny" }
  })
}

resource "azurerm_subscription_policy_assignment" "recovery_isolation" {
  provider             = azurerm.recovery
  name                 = "lz-recovery-isolation"
  subscription_id      = "/subscriptions/${module.config.subscriptions.recovery}"
  policy_definition_id = azurerm_policy_definition.recovery_isolation.id
  enforce              = true
}

# Built-in "Subnets should be private": no default outbound access, so with public IPs and NAT denied nothing reaches the internet.
resource "azurerm_subscription_policy_assignment" "recovery_private_subnets" {
  provider             = azurerm.recovery
  name                 = "lz-recovery-private-subnets"
  subscription_id      = "/subscriptions/${module.config.subscriptions.recovery}"
  policy_definition_id = "/providers/Microsoft.Authorization/policyDefinitions/7bca8353-aa3b-429b-904a-9229c4385837"
  parameters           = jsonencode({ effect = { value = "Deny" } })
  enforce              = true
}

# Restores need PIM: Backup Operator on the central vault to start one, Contributor where it lands.
resource "azurerm_pim_eligible_role_assignment" "recovery" {
  for_each = {
    restore_from = { scope = module.central_backup.recovery_vault_id, sub = module.config.subscriptions.management, role = local.roles.backup_operator }
    restore_into = { scope = azurerm_resource_group.recovery.id, sub = module.config.subscriptions.recovery, role = local.roles.contributor }
  }
  scope              = each.value.scope
  role_definition_id = "/subscriptions/${each.value.sub}${each.value.role}"
  principal_id       = var.recovery_group_id
  justification      = "Clean recovery during an incident (docs/runbooks/clean-recovery.md)"
}
