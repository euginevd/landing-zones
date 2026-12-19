# Agent identities (docs/spec/identity.md): one Entra Agent ID per agent, trusting only the runtime identity the agents run as.

variable "agents" {
  description = "Agents in the app; each gets its own Entra Agent ID. Empty for apps without agents."
  type        = list(string)
  default     = []
}

resource "azapi_resource" "agent_runtime" {
  count     = length(var.agents) > 0 ? 1 : 0
  type      = "Microsoft.ManagedIdentity/userAssignedIdentities@2024-11-30"
  name      = "id-${module.naming.account}-agents"
  parent_id = "/subscriptions/${module.subscription.subscription_id}/resourceGroups/rg-${module.naming.account}-deploy"
  location  = module.config.regions[var.region].location
  tags      = module.tags.tags
  body      = {}
  response_export_values = {
    principal_id = "properties.principalId"
    client_id    = "properties.clientId"
  }
}

module "agent_identity" {
  count                         = length(var.agents) > 0 ? 1 : 0
  source                        = "../../../../modules/azure/agent-identity"
  blueprint_name                = module.naming.account
  agents                        = toset(var.agents)
  sponsor_group_ids             = [module.groups.groups["operator"].object_id]
  tenant_id                     = module.config.tenant_id
  runtime_identity_principal_id = azapi_resource.agent_runtime[0].output.principal_id
}

output "agents" {
  description = "Runtime identity the agents run as (the gateway caller), and each agent's Entra Agent ID."
  value = length(var.agents) > 0 ? {
    runtime_identity_id = azapi_resource.agent_runtime[0].id
    gateway_client_id   = azapi_resource.agent_runtime[0].output.client_id
    blueprint_app_id    = module.agent_identity[0].blueprint_app_id
    agent_ids           = module.agent_identity[0].agent_ids
  } : null
}
