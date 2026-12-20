# AI agent blueprint, workload part: the shared base plus Agent Runtime (agents.tf).

module "config" {
  source = "../../../../modules/gcp/platform-config"
}

module "naming" {
  source      = "../../../../modules/shared/naming"
  app         = var.app
  environment = var.environment
}

module "base" {
  source                     = "../../../base/gcp/workload"
  app                        = var.app
  environment                = var.environment
  region                     = var.region
  regions                    = var.regions
  project_id                 = var.project_id
  deploy_service_account     = var.deploy_service_account
  workload_identity_provider = var.workload_identity_provider
  labels                     = var.labels
  owns_repo                  = var.owns_repo
  team_slug                  = var.team_slug
  environments               = var.environments
  template_values            = var.template_values
  backup_protected           = var.backup_protected
}

locals {
  location = module.base.location
}

moved {
  from = module.state
  to   = module.base.module.state
}

moved {
  from = google_storage_bucket_iam_member.deploy_state
  to   = module.base.google_storage_bucket_iam_member.deploy_state
}

moved {
  from = module.backup
  to   = module.base.module.backup
}

moved {
  from = module.repo
  to   = module.base.module.repo
}

moved {
  from = terraform_data.dr_guard
  to   = module.base.terraform_data.dr_guard
}

moved {
  from = google_os_config_patch_deployment.weekly
  to   = module.base.google_os_config_patch_deployment.weekly
}
