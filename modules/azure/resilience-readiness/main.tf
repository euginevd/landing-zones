# Readiness between DR tests (docs/standards/resilience.md): critical and important workloads get a service group in
# Resiliency in Azure with a zonal resiliency goal, and an audit of zone resilience in their subscription.

locals {
  enabled          = contains(["tier-critical", "tier-important"], var.tier)
  service_group    = "sg-${var.name}"
  service_group_id = "/providers/Microsoft.Management/serviceGroups/${local.service_group}"
  subscription     = "/subscriptions/${var.subscription_id}"
  # Built-in initiative "[Preview]: Resources should be Zone Resilient", audit only.
  zone_resilient = "/providers/Microsoft.Authorization/policySetDefinitions/130fb88f-0fc9-4678-bfe1-31022d71c7d5"
}

resource "azapi_resource" "service_group" {
  count     = local.enabled ? 1 : 0
  type      = "Microsoft.Management/serviceGroups@2026-08-01"
  name      = local.service_group
  parent_id = "/"
  body = {
    properties = {
      displayName = "${var.name} (${var.tier})"
      parent      = { resourceId = "/providers/Microsoft.Management/serviceGroups/${var.tenant_id}" }
    }
  }
  tags = var.tags
}

resource "azapi_resource" "member" {
  count     = local.enabled ? 1 : 0
  type      = "Microsoft.Relationships/serviceGroupMember@2026-08-01"
  name      = local.service_group
  parent_id = local.subscription
  body = {
    properties = {
      sourceId     = local.service_group_id
      sourceTenant = var.tenant_id
    }
  }
  depends_on = [azapi_resource.service_group]
}

# The GA goal API tracks zonal resiliency only; regional RTO and RPO goals are preview-only (docs/standards/resilience.md).
resource "azapi_resource" "goal" {
  count     = local.enabled ? 1 : 0
  type      = "Microsoft.AzureResilienceManagement/goalAssignments@2026-10-01"
  name      = "readiness"
  parent_id = local.service_group_id
  body = {
    properties = {
      requireZonalResiliency = true
    }
  }
  depends_on = [azapi_resource.member]
}

# Detective: audit events go to the subscription's activity log, which the platform sends to Sentinel.
resource "azurerm_subscription_policy_assignment" "zone_resilient" {
  count                = local.enabled ? 1 : 0
  name                 = "readiness-zone-resilient"
  display_name         = "Readiness: ${var.tier} resources should be zone resilient"
  subscription_id      = local.subscription
  policy_definition_id = local.zone_resilient
  location             = var.location
  metadata             = jsonencode({ tier = var.tier, standard = "docs/standards/resilience.md" })
}
