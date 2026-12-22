output "tags" {
  description = "The required tags plus repo and commit, usable as AWS tags, Azure tags or GCP labels."
  value       = local.tags
}

output "keys" {
  description = "The seven required tag keys."
  value       = keys(local.required)
}
