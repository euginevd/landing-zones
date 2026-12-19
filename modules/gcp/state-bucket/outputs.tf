output "bucket" {
  description = "State bucket name."
  value       = google_storage_bucket.this.name
}

output "kms_key_id" {
  description = "The bucket's customer-managed key."
  value       = google_kms_crypto_key.this.id
}

output "protection" {
  description = "Settings the tests check."
  value = {
    versioning = google_storage_bucket.this.versioning[0].enabled
    uniform    = google_storage_bucket.this.uniform_bucket_level_access
    public     = google_storage_bucket.this.public_access_prevention
    cmk        = google_storage_bucket.this.encryption[0].default_kms_key_name != null
    hsm        = google_kms_crypto_key.this.version_template[0].protection_level == "HSM"
  }
}
