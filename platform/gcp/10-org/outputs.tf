output "folders" {
  description = "Folder key => folders/<id>, Bootstrap included."
  value       = local.folder_ids
}

output "projects" {
  description = "Platform project key => project ID and number."
  value       = { for k, p in google_project.platform : k => { id = p.project_id, number = p.number, folder = local.projects[k].folder } }
}

output "creators" {
  description = "Who can create projects and folders."
  value       = { for k, b in google_organization_iam_binding.creators : k => b.members }
}
