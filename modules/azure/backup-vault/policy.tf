# Tag-based backup (GR-14): VMs tagged backup-tier=<tier> are enrolled in that tier's policy by DeployIfNotExists.
locals {
  tag_policy = "/providers/Microsoft.Authorization/policyDefinitions/345fa903-145c-4fe1-8bcd-93ec2adccde8"
  assign     = var.subscription_id != null
}

resource "azurerm_user_assigned_identity" "backup_policy" {
  count               = local.assign ? 1 : 0
  name                = "id-${var.name}-backup-policy"
  resource_group_name = var.resource_group_name
  location            = var.location
  tags                = var.tags
}

resource "azurerm_role_assignment" "backup_policy" {
  for_each             = local.assign ? toset(["Backup Contributor", "Virtual Machine Contributor"]) : toset([])
  scope                = "/subscriptions/${var.subscription_id}"
  role_definition_name = each.value
  principal_id         = azurerm_user_assigned_identity.backup_policy[0].principal_id
  principal_type       = "ServicePrincipal"
}

resource "azurerm_subscription_policy_assignment" "tier" {
  for_each             = local.assign ? var.tiers : {}
  name                 = "backup-${each.key}"
  display_name         = "GR-14 Backup VMs tagged ${each.key}"
  subscription_id      = "/subscriptions/${var.subscription_id}"
  policy_definition_id = local.tag_policy
  location             = var.location
  metadata             = jsonencode({ grId = "GR-14" })
  parameters = jsonencode({
    vaultLocation     = { value = var.location }
    inclusionTagName  = { value = "backup-tier" }
    inclusionTagValue = { value = [each.key] }
    backupPolicyId    = { value = azurerm_backup_policy_vm.tier[each.key].id }
    effect            = { value = "DeployIfNotExists" }
  })
  identity {
    type         = "UserAssigned"
    identity_ids = [azurerm_user_assigned_identity.backup_policy[0].id]
  }
}
