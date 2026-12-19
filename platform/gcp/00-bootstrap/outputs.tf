output "seed_project_id" {
  description = "Seed project ID."
  value       = google_project.seed.project_id
}

output "bootstrap_folder" {
  description = "Bootstrap folder name (folders/<id>)."
  value       = google_folder.bootstrap.name
}

output "state_backend" {
  description = "gcs backend settings; add prefix per folder."
  value       = { bucket = module.state.bucket }
}

output "state_protection" {
  description = "State bucket settings."
  value       = module.state.protection
}

output "workload_identity_provider" {
  description = "For google-github-actions/auth."
  value       = module.wif.provider_name
}

output "pool_name" {
  description = "Workload identity pool, for team deploy service accounts at vending."
  value       = trimsuffix(module.wif.provider_name, "/providers/github")
}

output "service_accounts" {
  description = "Pipeline service accounts, their subjects and org roles."
  value = {
    plan   = merge(module.wif.service_accounts["sa-lz-plan"], { roles = local.plan_org_roles })
    deploy = merge(module.wif.service_accounts["sa-lz-deploy"], { roles = local.deploy_org_roles })
  }
}
