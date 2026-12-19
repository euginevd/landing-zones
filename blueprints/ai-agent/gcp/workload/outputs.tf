output "state_backend" {
  description = "The team's own state bucket."
  value       = { bucket = module.state.bucket, protection = module.state.protection }
}

output "backup" {
  description = "Team backup vault, plans and enrolled resources."
  value       = { vault = module.backup.vault, plans = module.backup.plans, protected = module.backup.protected }
}

output "repo" {
  description = "Team repo and the Actions variables for this environment."
  value       = { name = module.naming.repo, variables = local.repo_variables, files = module.repo.files }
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
