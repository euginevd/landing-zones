output "log_bucket_arn" {
  description = "Regional log archive bucket for flow, DNS and access logs."
  value       = module.log_archive.bucket_arn
}

output "log_bucket_name" {
  description = "Regional log archive bucket name."
  value       = module.log_archive.bucket_name
}

output "log_kms_key_arn" {
  description = "Regional log archive key."
  value       = module.log_archive.kms_key_arn
}
