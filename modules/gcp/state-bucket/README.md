# gcp/state-bucket

A Cloud Storage bucket for Terraform state: object versioning, 90-day soft delete, uniform bucket-level access, public access prevention enforced, and an HSM-protected Cloud KMS key rotated every 90 days. The gcs backend locks state with a lock object, so no extra lock table is needed.
