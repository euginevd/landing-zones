output "key_arn" {
  description = "KMS key backed by the external key store."
  value       = aws_kms_key.this.arn
}

output "key_store_id" {
  description = "Custom key store ID."
  value       = aws_kms_custom_key_store.this.id
}

output "proxy_path" {
  description = "The company's own area on the key store proxy."
  value       = aws_kms_custom_key_store.this.xks_proxy_uri_path
}
