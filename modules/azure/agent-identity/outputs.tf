output "blueprint_app_id" {
  description = "Blueprint client ID."
  value       = msgraph_resource.blueprint.output.app_id
}

output "agent_ids" {
  description = "Agent identity object IDs by agent, for role assignments."
  value       = { for k, a in msgraph_resource.agent : k => a.output.id }
}

output "agent_names" {
  description = "Agent identity display names by agent."
  value       = { for k, a in msgraph_resource.agent : k => a.body.displayName }
}

output "credential_subject" {
  description = "The only credential the blueprint trusts: the runtime managed identity."
  value       = msgraph_resource.runtime_credential.body.subject
}
