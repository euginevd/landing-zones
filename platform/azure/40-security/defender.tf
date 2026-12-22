# Defender CSPM on every platform subscription, set in code rather than by the ALZ policy, whose remediation needs Owner (#220).
# Vended subscriptions get the same from modules/azure/subscription-vending.
resource "azapi_resource" "cspm" {
  for_each  = { for k, id in module.config.subscriptions : k => id if k != "billing_scope" }
  type      = "Microsoft.Security/pricings@2024-01-01"
  name      = "CloudPosture"
  parent_id = "/subscriptions/${each.value}"
  body = {
    properties = {
      pricingTier = "Standard"
      extensions  = [for e in var.cspm_extensions : { name = e, isEnabled = "True" }]
    }
  }
}

# Continuous export of Defender for Cloud alerts and recommendations to the Sentinel workspace (decision 0040).
# An automation only applies inside its own subscription, so each platform subscription gets one, through azapi as above;
# azurerm_security_center_automation is tied to one provider's subscription. The ALZ export to the operations workspace stays.
resource "azapi_resource" "defender_export_rg" {
  for_each  = { for k, id in module.config.subscriptions : k => id if k != "billing_scope" }
  type      = "Microsoft.Resources/resourceGroups@2024-03-01"
  name      = "rg-lz-mdfc-sentinel-syd"
  parent_id = "/subscriptions/${each.value}"
  location  = var.location
  tags      = module.tags.tags
}

resource "azapi_resource" "defender_export" {
  for_each  = azapi_resource.defender_export_rg
  type      = "Microsoft.Security/automations@2023-12-01-preview"
  name      = "lz-mdfc-to-sentinel"
  parent_id = each.value.id
  location  = var.location
  tags      = module.tags.tags
  body = {
    properties = {
      description = "Defender for Cloud alerts and recommendations to the Sentinel workspace"
      isEnabled   = true
      scopes      = [{ description = "Whole subscription", scopePath = "/subscriptions/${module.config.subscriptions[each.key]}" }]
      sources     = [for s in ["Alerts", "Assessments"] : { eventSource = s }]
      actions     = [{ actionType = "Workspace", workspaceResourceId = local.logging.sentinel_workspace_id }]
    }
  }
}
