output "platform_groups" {
  description = "Privileged platform group object IDs by name, for cloud role assignments."
  value       = { for k, g in azuread_group.privileged : k => g.object_id }
}

output "group_management_client_id" {
  description = "Client ID of the group-management app used by vending."
  value       = azuread_application.groups.client_id
}

output "group_management_object_id" {
  description = "Service principal object ID of the group-management app, set as owner of team groups."
  value       = azuread_service_principal.groups.object_id
}
