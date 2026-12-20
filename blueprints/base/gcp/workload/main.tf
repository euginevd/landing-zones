# Shared workload base: state bucket, backup vault, patching, DR checks and the team repo, in the team's project and GitHub.

module "config" {
  source = "../../../../modules/gcp/platform-config"
}

module "naming" {
  source      = "../../../../modules/shared/naming"
  app         = var.app
  environment = var.environment
}

locals {
  location     = module.config.regions[var.region].location
  state_bucket = "${var.project_id}-tfstate"
  repo_variables = merge({
    GCP_PROJECT_ID                 = var.project_id
    GCP_SERVICE_ACCOUNT            = var.deploy_service_account
    GCP_WORKLOAD_IDENTITY_PROVIDER = var.workload_identity_provider
    GCP_REGION                     = local.location
    STATE_BUCKET                   = local.state_bucket
    FIRST_ENVIRONMENT              = var.environments[0]
    ENVIRONMENTS_JSON              = jsonencode(var.environments)
    LABELS_JSON                    = jsonencode(var.labels)
  }, var.extra_repo_variables)
}

module "state" {
  source     = "../../../../modules/gcp/state-bucket"
  project_id = var.project_id
  name       = local.state_bucket
  location   = local.location
  labels     = var.labels
}

resource "google_storage_bucket_iam_member" "deploy_state" {
  bucket = module.state.bucket
  role   = "roles/storage.objectUser"
  member = "serviceAccount:${var.deploy_service_account}"
}

module "backup" {
  source     = "../../../../modules/gcp/backup"
  project_id = var.project_id
  name       = module.naming.prefix
  location   = local.location
  tiers      = yamldecode(file("${path.module}/../../../../policies/backup/tiers.yaml")).tiers
  protected  = var.backup_protected
  labels     = var.labels
}

module "repo" {
  source          = "../../../../modules/shared/team-repo"
  name            = module.naming.repo
  create          = var.owns_repo
  team_slug       = var.team_slug
  environment     = var.environment
  cloud           = "gcp"
  template_values = var.template_values
  variables       = local.repo_variables
}
