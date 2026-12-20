output "state_backend" {
  description = "The team's own state bucket."
  value       = module.base.state_backend
}

output "backup" {
  description = "Team backup vault, plans and enrolled resources."
  value       = module.base.backup
}

output "repo" {
  description = "Team repo and the Actions variables for this environment."
  value       = module.base.repo
}

output "dr" {
  description = "DR pattern and targets for this workload's tier."
  value       = module.base.dr
}

output "patching" {
  description = "Patch ring day and rollout."
  value       = module.base.patching
}

output "agents" {
  description = "Agent Runtime settings the tests check."
  value = var.agents == null ? null : {
    identity = one(google_vertex_ai_reasoning_engine.agents[0].spec).identity_type
    region   = google_vertex_ai_reasoning_engine.agents[0].region
    cmek     = one(google_vertex_ai_reasoning_engine.agents[0].encryption_spec).kms_key_name != null
    gateway  = local.ai.url
    models   = var.agents.models
  }
}
