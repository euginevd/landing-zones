output "groups" {
  description = "Group object ID and name by role."
  value       = { for r, g in azuread_group.this : r => { object_id = g.object_id, display_name = g.display_name } }
}
