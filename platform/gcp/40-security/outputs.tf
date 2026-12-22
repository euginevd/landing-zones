output "org_policies" {
  description = "Policy key (parent/constraint) => GR, stage and whether dry-run."
  value       = { for k, p in local.policies : k => { gr = p.gr, stage = p.stage, dry_run = p.dry } }
}

output "custom_constraints" {
  description = "Custom constraint => GR."
  value       = { for k, c in local.customs : "custom.${k}" => c.gr }
}

output "pipeline_only" {
  description = "Folders under GR-05, and who is exempt."
  value       = { folders = keys(google_iam_deny_policy.pipeline_only), exceptions = local.exceptions }
}

output "perimeter" {
  description = "Customer data perimeter name and restricted services."
  value       = { name = google_access_context_manager_service_perimeter.customer_data.name, services = local.perimeter_services }
}

output "operations" {
  description = "Ops Agent scope, alerts, budgets and certificate pool."
  value = {
    ops_agent_folders = local.agent_folders
    alerts            = { for k, a in google_monitoring_alert_policy.platform : k => length(a.notification_channels) }
    budgets           = keys(google_billing_budget.cost_centre)
    ca_pool           = google_privateca_ca_pool.internal.id
  }
}

output "reef_controls" {
  description = "Key custody and evidence settings the tests check."
  value = {
    autokey_folders = keys(google_kms_autokey_config.teams)
    restricted_keys = { for c, k in google_kms_crypto_key.restricted : c => { protection = one(k.version_template).protection_level, crypto_space = google_kms_ekm_connection.thales[c].crypto_space_path } }
    evidence_locked = one(google_storage_bucket.forensics.retention_policy).is_locked
    evidence_days   = one(google_storage_bucket.forensics.retention_policy).retention_period / 86400
    custody_key     = { purpose = google_kms_crypto_key.custody.purpose, algorithm = one(google_kms_crypto_key.custody.version_template).algorithm, protection = one(google_kms_crypto_key.custody.version_template).protection_level }
    custody_signers = { role = google_kms_crypto_key_iam_binding.custody.role, members = google_kms_crypto_key_iam_binding.custody.members }
  }
}
