# Central Backup and DR for platform projects, in infra-shared-services (docs/spec/gcp.md section 8); team vaults come with vending.
module "central_backup" {
  source     = "../../../modules/gcp/backup"
  project_id = module.config.project_ids.shared_services
  name       = "lz-central"
  tiers      = yamldecode(file("${path.module}/../../../policies/backup/tiers.yaml")).tiers
  labels     = { app = "landing-zone", owner = "platform", "cost-centre" = "cc-1000", environment = "prod", "data-class" = "internal", criticality = "critical" }
}

output "central_backup" {
  description = "Central vault and plans."
  value       = { vault = module.central_backup.vault, plans = module.central_backup.plans }
}
