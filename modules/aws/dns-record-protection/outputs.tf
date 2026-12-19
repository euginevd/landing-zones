output "protected" {
  description = "Protected records as zone|name|type."
  value       = [for r in var.records : "${r.zone_id}|${r.name}|${r.type}"]
}
