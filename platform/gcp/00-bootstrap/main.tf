# Layer 00 (docs/spec/gcp.md section 1): seed project, state and the pipeline's service accounts. No Cloud Build project.

module "config" {
  source = "../../../modules/gcp/platform-config"
}

module "labels" {
  source      = "../../../modules/shared/tags"
  app         = "plat"
  owner       = "plat-owners"
  cost_centre = "cc-1000"
  environment = "prod"
  data_class  = "internal"
  criticality = "critical"
  commit      = var.commit
}

locals {
  org = "organizations/${module.config.org_id}"
  # Read-only for plans; the deploy SA builds folders, projects, policy, logging and networks.
  plan_org_roles = ["roles/viewer", "roles/iam.securityReviewer", "roles/orgpolicy.policyViewer", "roles/logging.viewer", "roles/securitycenter.adminViewer"]
  deploy_org_roles = [
    "roles/resourcemanager.organizationAdmin", "roles/resourcemanager.folderAdmin", "roles/resourcemanager.projectCreator",
    "roles/resourcemanager.projectDeleter", "roles/resourcemanager.lienModifier", "roles/orgpolicy.policyAdmin", "roles/iam.organizationRoleAdmin",
    "roles/iam.denyAdmin", "roles/iam.securityAdmin", "roles/logging.configWriter", "roles/compute.xpnAdmin", "roles/compute.orgSecurityPolicyAdmin",
    "roles/compute.orgSecurityResourceAdmin", "roles/securitycenter.admin", "roles/dlp.admin", "roles/accesscontextmanager.policyAdmin", "roles/billing.user",
    "roles/serviceusage.serviceUsageAdmin", "roles/pubsub.admin", "roles/privilegedaccessmanager.admin",
  ]
  apis = ["cloudresourcemanager", "cloudbilling", "iam", "iamcredentials", "sts", "serviceusage", "cloudkms", "storage", "orgpolicy",
  "logging", "accesscontextmanager", "securitycenter", "dlp", "billingbudgets", "cloudidentity", "privilegedaccessmanager"]
}

resource "google_folder" "bootstrap" {
  display_name        = module.config.folders.bootstrap
  parent              = local.org
  deletion_protection = true
}

resource "google_project" "seed" {
  name                = module.config.projects.seed.name
  project_id          = module.config.project_ids.seed
  folder_id           = google_folder.bootstrap.folder_id
  billing_account     = module.config.billing_account
  auto_create_network = false
  deletion_policy     = "PREVENT"
  labels              = module.labels.tags
}

resource "google_project_service" "seed" {
  for_each           = toset(local.apis)
  project            = google_project.seed.project_id
  service            = "${each.key}.googleapis.com"
  disable_on_destroy = false
}

resource "google_resource_manager_lien" "seed" {
  parent       = "projects/${google_project.seed.number}"
  restrictions = ["resourcemanager.projects.delete"]
  origin       = "landing-zones"
  reason       = "Holds Terraform state and the pipeline identities"
}

module "state" {
  source     = "../../../modules/gcp/state-bucket"
  project_id = google_project.seed.project_id
  name       = module.config.state.bucket
  location   = module.config.regions.sydney.location
  labels     = module.labels.tags
  depends_on = [google_project_service.seed]
}

module "wif" {
  source        = "../../../modules/gcp/github-wif"
  project_id    = google_project.seed.project_id
  github_owners = var.github_owners
  service_accounts = {
    "sa-lz-plan"   = { description = "Pull request plans, read-only", repository = module.config.github_repository, subjects = ["pull_request", "environment:gcp-plan"] }
    "sa-lz-deploy" = { description = "Deploys from main, behind the gcp-prod environment", repository = module.config.github_repository, subjects = ["environment:gcp-prod"] }
  }
  depends_on = [google_project_service.seed]
}

resource "google_organization_iam_member" "plan" {
  for_each = toset(local.plan_org_roles)
  org_id   = module.config.org_id
  role     = each.key
  member   = module.wif.service_accounts["sa-lz-plan"].member
}

resource "google_organization_iam_member" "deploy" {
  for_each = toset(local.deploy_org_roles)
  org_id   = module.config.org_id
  role     = each.key
  member   = module.wif.service_accounts["sa-lz-deploy"].member
}

# Both write the state lock; only deploy changes state objects in practice.
resource "google_storage_bucket_iam_member" "state" {
  for_each = { plan = "roles/storage.objectUser", deploy = "roles/storage.objectAdmin" }
  bucket   = module.state.bucket
  role     = each.value
  member   = module.wif.service_accounts["sa-lz-${each.key}"].member
}
