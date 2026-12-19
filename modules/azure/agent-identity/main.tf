# Microsoft Entra Agent ID: one blueprint per app, one agent identity per agent (docs/spec/identity.md section 4).
locals {
  sponsors = [for g in var.sponsor_group_ids : "https://graph.microsoft.com/v1.0/groups/${g}"]
}

resource "msgraph_resource" "blueprint" {
  url = "applications"
  body = {
    "@odata.type"         = "Microsoft.Graph.AgentIdentityBlueprint"
    displayName           = var.blueprint_name
    "sponsors@odata.bind" = local.sponsors
  }
  response_export_values = { app_id = "appId", id = "id" }
}

resource "msgraph_resource" "blueprint_principal" {
  url                    = "servicePrincipals/microsoft.graph.agentIdentityBlueprintPrincipal"
  body                   = { appId = msgraph_resource.blueprint.output.app_id }
  response_export_values = { id = "id" }
}

resource "msgraph_resource" "runtime_credential" {
  url = "applications/${msgraph_resource.blueprint.id}/federatedIdentityCredentials"
  body = {
    name      = "runtime-managed-identity"
    issuer    = "https://login.microsoftonline.com/${var.tenant_id}/v2.0"
    subject   = var.runtime_identity_principal_id
    audiences = ["api://AzureADTokenExchange"]
  }
}

resource "msgraph_resource" "agent" {
  for_each    = var.agents
  api_version = "beta"
  url         = "servicePrincipals/microsoft.graph.agentIdentity"
  body = {
    displayName              = "${var.blueprint_name}-${each.key}"
    agentIdentityBlueprintId = msgraph_resource.blueprint.output.app_id
    "sponsors@odata.bind"    = local.sponsors
  }
  response_export_values = { id = "id", app_id = "appId" }
  depends_on             = [msgraph_resource.blueprint_principal]
}
