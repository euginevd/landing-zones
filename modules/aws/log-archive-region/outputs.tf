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

output "central_log_group_prefix" {
  description = "Where CloudWatch puts the log groups it copies from regions with no archive of their own."
  value       = local.central_log_group_prefix
}

output "security_lake_arn" {
  description = "Security Lake data lake ARN for this region."
  value       = aws_securitylake_data_lake.this.arn
}

output "sentinel" {
  description = "What Sentinel's AWS S3 connectors need: the role ARN and a queue URL per log type. Null when sentinel is unset."
  value = local.sentinel_on ? {
    role_arn = aws_iam_role.sentinel[0].arn
    sqs_urls = { for k, q in aws_sqs_queue.sentinel : k => q.url }
  } : null
}
