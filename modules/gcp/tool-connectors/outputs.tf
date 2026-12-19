output "grants" {
  description = "Tool => roles at the organisation."
  value       = { for k, c in var.connectors : k => c.roles }
}

output "agents" {
  description = "Agents installed on every server."
  value       = keys(var.server_agents)
}
