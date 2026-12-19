output "tags" {
  description = "The required tags as a map, usable as AWS tags, Azure tags or GCP labels."
  value       = local.tags
}

output "keys" {
  description = "The eight required tag keys."
  value       = keys(local.required)
}
