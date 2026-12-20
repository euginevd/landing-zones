output "project_id" {
  description = "The team's project."
  value       = module.project.project_id
}

output "folder" {
  description = "Environment folder, or Decommissioned."
  value       = module.project.folder
}

output "deploy_identity" {
  description = "Deploy service account and the subject it trusts."
  value       = module.project.deploy_identity
}

output "subnet" {
  description = "Team subnet in the Shared VPC."
  value       = module.project.subnet
}

output "lifecycle" {
  description = "Decommission state."
  value       = module.project.lifecycle
}

output "readonly_group" {
  description = "The team's Entra read-only group."
  value       = module.groups.groups["readonly"]
}

output "workload_identity_provider" {
  description = "For the team repo's GCP_WORKLOAD_IDENTITY_PROVIDER."
  value       = "${data.terraform_remote_state.bootstrap.outputs.pool_name}/providers/github"
}

output "perimeter" {
  description = "VPC Service Controls perimeter the project is in, if any."
  value       = local.in_perimeter ? data.terraform_remote_state.security[0].outputs.perimeter.name : null
}
