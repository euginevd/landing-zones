output "placement" {
  description = "Folder each brownfield project sits in."
  value       = { for k, p in google_project.brownfield : k => p.folder_id }
}

output "blockers" {
  description = "What each project still has to fix."
  value       = local.failures
}

output "transitional_dry_run" {
  description = "Constraint => GR, dry-run on Transitional with enforcement reset."
  value       = { for k, p in google_org_policy_policy.dry_run : k => { gr = local.dry_run[k].gr, enforced = !one(p.spec).reset } }
}
