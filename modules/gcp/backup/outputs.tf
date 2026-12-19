output "vault" {
  description = "Vault location and enforced minimum retention."
  value = {
    id        = google_backup_dr_backup_vault.this.id
    location  = google_backup_dr_backup_vault.this.location
    minimum   = google_backup_dr_backup_vault.this.backup_minimum_enforced_retention_duration
    locked_at = google_backup_dr_backup_vault.this.effective_time
  }
}

output "plans" {
  description = "Tier => plan ID."
  value       = { for k, p in google_backup_dr_backup_plan.tier : k => p.id }
}

output "protected" {
  description = "Resource => plan it's attached to."
  value       = { for k, a in google_backup_dr_backup_plan_association.this : k => a.backup_plan }
}
