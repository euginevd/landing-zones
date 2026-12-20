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
