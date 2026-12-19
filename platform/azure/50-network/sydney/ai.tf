# Shared AI gateway (docs/spec/azure.md section 11), in infra-ai-platform; Sydney only, and connected to this hub.

provider "azurerm" {
  alias                           = "ai_platform"
  subscription_id                 = module.config.subscriptions.ai_platform
  tenant_id                       = module.config.tenant_id
  use_oidc                        = true
  resource_provider_registrations = "none"
  features {}
}

variable "ai_models" {
  description = "Approved models, deployed regionally in Australia East. Check regional Standard availability before changing."
  type = map(object({
    format   = optional(string, "OpenAI")
    model    = string
    version  = string
    sku      = optional(string, "Standard")
    capacity = number
  }))
  default = {
    "gpt-5.6-sol"            = { model = "gpt-5.6-sol", version = "2026-07-09", capacity = 150 }
    "text-embedding-3-large" = { model = "text-embedding-3-large", version = "1", capacity = 100 }
  }
}

variable "ai_teams" {
  description = "Teams with gateway access: their agents' Entra client IDs (fictional), approved deployments, token limit, and suspended for the kill switch."
  type = map(object({
    client_ids        = list(string)
    deployments       = list(string)
    tokens_per_minute = number
    suspended         = optional(bool, false)
  }))
  default = {
    "amla" = {
      client_ids        = ["00000000-0000-0000-0000-0000000a6e01", "00000000-0000-0000-0000-0000000a6e02"]
      deployments       = ["gpt-5.6-sol", "text-embedding-3-large"]
      tokens_per_minute = 50000
    }
  }
}

module "ai_gateway" {
  source                     = "../../../../modules/azure/ai-gateway"
  providers                  = { azurerm = azurerm.ai_platform }
  code                       = local.r.code
  location                   = local.r.location
  tenant_id                  = module.config.tenant_id
  setup_ips                  = var.setup_ips
  vnet_prefix                = local.nets.ai_platform
  dns_servers                = [cidrhost(cidrsubnet(local.nets.dns, 4, 0), 4)]
  private_dns_zone_ids       = local.core.private_dns_zone_ids
  model_locations            = { syd = "australiaeast" } # Microsoft lists no regional Standard models for Southeast
  models                     = var.ai_models
  teams                      = var.ai_teams
  log_analytics_workspace_id = data.terraform_remote_state.logging.outputs.ops_workspace_id
  tags                       = merge(module.tags.tags, { "data-classification" = "restricted" })
}

output "ai_gateway" {
  description = "AI gateway endpoint, model accounts and deployments."
  value = {
    url         = module.ai_gateway.gateway_url
    accounts    = module.ai_gateway.accounts
    deployments = module.ai_gateway.deployments
    teams       = keys(module.ai_gateway.team_access)
  }
}

locals {
  ai_links = {
    zones = { "azure-api.net" = module.ai_gateway.apim_dns_zone_id }
    vnets = { ai_platform = module.ai_gateway.vnet_id }
  }
}

# The gateway's models must be ones GR-13 allows, or the deployments would be refused.
resource "terraform_data" "ai_models_guard" {
  lifecycle {
    precondition {
      condition     = alltrue([for m in values(var.ai_models) : contains(jsondecode(file("${path.module}/../../../../policies/guardrails/azure/GR-13-approved-ai-models.json")).properties.parameters.allowedModels.defaultValue, m.model)])
      error_message = "Every gateway model must be on the GR-13 approved list."
    }
  }
}
