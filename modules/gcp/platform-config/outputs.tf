output "org_id" {
  description = "Organisation ID."
  value       = local.org_id
}

output "customer_id" {
  description = "Cloud Identity customer ID."
  value       = local.customer_id
}

output "domain" {
  description = "The group's domain, the only one allowed in IAM."
  value       = local.domain
}

output "billing_account" {
  description = "Billing account ID."
  value       = local.billing_account
}

output "prefix" {
  description = "Project ID prefix."
  value       = local.prefix
}

output "projects" {
  description = "Platform projects: key => name and folder key."
  value       = local.projects
}

output "project_ids" {
  description = "Platform project IDs by key."
  value       = local.project_ids
}

output "regions" {
  description = "Region folder => location, code and pair."
  value       = local.regions
}

output "folders" {
  description = "Folder key => display name."
  value       = local.folders
}

output "environments" {
  description = "Environment => folder key and Shared VPC host project key."
  value       = local.environments
}

output "networks" {
  description = "Region => hub, DNS, PSC, AI and per-environment ranges."
  value       = local.networks
}

output "ip_plan" {
  description = "GCP's block of the IP plan by region."
  value       = module.ip_plan.plan.gcp
}

output "onprem_ranges" {
  description = "On-premises ranges."
  value       = module.ip_plan.onprem_ranges
}

output "state" {
  description = "gcs backend settings; add prefix per folder."
  value       = local.state
}

output "dns_inbound" {
  description = "Cloud DNS inbound forwarder IPs by region."
  value       = local.dns_inbound
}

output "github_repository" {
  description = "The platform repo."
  value       = var.github_repository
}
