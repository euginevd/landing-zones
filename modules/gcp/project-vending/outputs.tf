output "project_id" {
  description = "Project ID."
  value       = local.project_id
}

output "folder" {
  description = "Where the project sits."
  value       = local.decommissioning ? var.folders.decommissioned : var.folders.environment
}

output "subnet" {
  description = "Team subnet in the Shared VPC, if any."
  value       = length(google_compute_subnetwork.team) == 0 ? null : { id = google_compute_subnetwork.team[0].id, attached = local.attached }
}

output "deploy_identity" {
  description = "Deploy service account, the subject it trusts and its roles."
  value = local.delete_now ? null : {
    email    = google_service_account.deploy[0].email
    subjects = local.decommissioning ? [] : [local.subject]
    roles    = keys(local.deploy_roles)
  }
}

output "grant_condition" {
  description = "Condition on the deploy SA's IAM admin role."
  value       = local.grant_condition
}

output "lifecycle" {
  description = "Decommission state: Shared VPC attachment, people's access, delete date and whether deletion runs now."
  value = {
    attached     = local.attached
    team_access  = !local.decommissioning
    delete_after = local.delete_after
    deleted      = local.delete_now
  }
}

output "project_number" {
  description = "Project number, or null once deleted."
  value       = local.delete_now ? null : module.project[0].project_number
}

output "essential_contacts" {
  description = "Essential Contacts by mailbox and notification category."
  value       = local.essential_contacts
}
