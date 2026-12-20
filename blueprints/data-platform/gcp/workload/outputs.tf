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

output "lake" {
  description = "The lake: datasets, bucket, and how they are protected."
  value = {
    datasets = sort([for d in google_bigquery_dataset.zone : d.dataset_id])
    bucket   = google_storage_bucket.lake.name
    location = google_storage_bucket.lake.location
    cmek     = alltrue([for d in google_bigquery_dataset.zone : one(d.default_encryption_configuration).kms_key_name == google_kms_crypto_key.data.id]) && one(google_storage_bucket.lake.encryption).default_kms_key_name == google_kms_crypto_key.data.id
    public   = google_storage_bucket.lake.public_access_prevention != "enforced"
    hsm      = one(google_kms_crypto_key.data.version_template).protection_level == "HSM"
  }
}
