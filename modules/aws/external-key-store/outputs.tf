output "key_arn" {
  description = "KMS key backed by the external key store."
  value       = aws_kms_key.this.arn
}

output "key_store_id" {
  description = "Custom key store ID."
  value       = aws_kms_custom_key_store.this.id
}
