output "bucket" {
  description = "State bucket name."
  value       = aws_s3_bucket.state.bucket
}

output "kms_key_arn" {
  description = "KMS key encrypting state."
  value       = aws_kms_key.state.arn
}

output "backend_config" {
  description = "Values for each folder's backend.hcl (the key is set per folder)."
  value = {
    bucket       = aws_s3_bucket.state.bucket
    region       = aws_s3_bucket.state.region
    encrypt      = true
    kms_key_id   = aws_kms_key.state.arn
    use_lockfile = true
  }
}
