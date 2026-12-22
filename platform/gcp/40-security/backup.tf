# Central Backup and DR for platform projects, in infra-shared-services (docs/spec/gcp.md section 8); team vaults come with vending.
module "central_backup" {
  source     = "../../../modules/gcp/backup"
  project_id = module.config.project_ids.shared_services
  name       = "lz-central"
  tiers      = yamldecode(file("${path.module}/../../../policies/backup/tiers.yaml")).tiers
  labels     = { "app-code" = "plat", environment = "prod", owner = "plat-owners", company = "group", "cost-centre" = "cc-1000", "data-classification" = "internal", criticality = "critical" }
}

# Only backup admins, the deploy service account and break-glass may restore from or weaken the central vault.
resource "google_iam_deny_policy" "backup_vault" {
  parent       = urlencode("cloudresourcemanager.googleapis.com/projects/${module.config.project_ids.shared_services}")
  name         = "gr-14-backup-admins-only"
  display_name = "GR-14 Backup admins only"
  rules {
    description = "GR-14: restores and vault changes are for the backup admin group"
    deny_rule {
      denied_principals = ["principalSet://goog/public:all"]
      exception_principals = concat(
        ["principalSet://goog/group/${var.backup_admin_group}"],
        ["principal://iam.googleapis.com/projects/-/serviceAccounts/${local.deploy_sa}"],
        [for a in local.break_glass : "principal://goog/subject/${a}"],
      )
      denied_permissions = yamldecode(file("${local.policy_dir}/deny-backup-admins-only.yaml")).permissions
    }
  }
}

output "central_backup" {
  description = "Central vault and plans."
  value       = { vault = module.central_backup.vault, plans = module.central_backup.plans }
}
