# Tool connectors (docs/spec/tooling.md): each vendor's multi-tenant app, consented once, with narrow roles at the group's root management group.

locals {
  grants = merge([for k, c in var.connectors : { for r in c.roles : "${k}/${r}" => { tool = k, role = r } }]...)
}

resource "azuread_service_principal" "tool" {
  for_each                     = var.connectors
  client_id                    = each.value.app_id
  use_existing                 = true
  app_role_assignment_required = true
  notes                        = "${each.key} connector, managed by landing-zones"
}

resource "azurerm_role_assignment" "tool" {
  for_each             = local.grants
  scope                = var.scope
  role_definition_name = each.value.role
  principal_id         = azuread_service_principal.tool[each.value.tool].object_id
  principal_type       = "ServicePrincipal"
  description          = "${each.value.tool} connector (landing-zones)"
}
