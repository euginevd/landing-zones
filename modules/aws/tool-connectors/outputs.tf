output "roles" {
  description = "Tool => role name in every account, and the vendor it trusts."
  value       = { for k, c in var.connectors : k => { role = "lz-tool-${k}", trusts = c.principal, external_id = true } }
}

output "agents" {
  description = "Agent => package, and the regions it's installed in."
  value       = { for k, p in var.server_agents : k => { package = p, regions = var.regions } }
}

output "template" {
  description = "Connector StackSet template, for the tests."
  value       = jsondecode(aws_cloudformation_stack_set.connectors.template_body)
}
