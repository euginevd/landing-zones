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

output "web" {
  description = "The service and how it is reached."
  value = {
    service  = google_cloud_run_v2_service.web.name
    ingress  = google_cloud_run_v2_service.web.ingress
    identity = google_service_account.runtime.email
    egress   = var.subnet == null ? "none" : "vpc"
    cmek     = one(google_cloud_run_v2_service.web.template).encryption_key == google_kms_crypto_key.web.id && google_artifact_registry_repository.images.kms_key_name == google_kms_crypto_key.web.id
    registry = local.registry
  }
}
