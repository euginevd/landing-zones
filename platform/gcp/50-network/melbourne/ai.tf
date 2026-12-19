# Shared AI gateway (docs/spec/gcp.md section 11), created once from Sydney with instances in Sydney and Melbourne.

locals {
  # GR-13's allowed models are the only ones a team can be given.
  approved_models = one([for p in yamldecode(file("${path.module}/../../../../policies/guardrails/gcp/org-policies.yaml")).guardrails["GR-13"].policies : p.allow if p.constraint == "vertexai.allowedModels"])
}

module "ai_gateway" {
  count      = local.create_global ? 1 : 0
  source     = "../../../../modules/gcp/ai-gateway"
  project_id = local.pids.ai_platform
  org_id     = module.config.org_id
  network = {
    project  = local.pids.network
    vpc      = local.core.networks.hub.id
    ai_range = { for r in ["sydney", "melbourne"] : r => module.config.networks[r].ai }
    dns_zone = "gcp-bank-internal"
    dns_name = module.core[0].dns.internal
  }
  approved_models = local.approved_models
  teams           = var.ai_teams
  proxy_bundle    = var.ai_proxy_bundle
  labels          = module.labels.tags
}
