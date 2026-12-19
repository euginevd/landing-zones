output "grants" {
  description = "Tool => roles at the scope."
  value       = { for k, c in var.connectors : k => c.roles }
}
