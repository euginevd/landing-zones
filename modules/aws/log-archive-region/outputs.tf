output "bucket_arn" {
  description = "Log archive bucket for flow, DNS and access logs in this region."
  value       = aws_s3_bucket.logs.arn
}

output "bucket_name" {
  description = "Log archive bucket name."
  value       = aws_s3_bucket.logs.bucket
}

output "kms_key_arn" {
  description = "Log archive key in this region."
  value       = aws_kms_key.logs.arn
}

output "security_lake_arn" {
  description = "Security Lake data lake ARN for this region."
  value       = aws_securitylake_data_lake.this.arn
}
