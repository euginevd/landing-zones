# Layer 10 (docs/spec/gcp.md section 2): folders by environment as in Google's blueprint, platform projects, and who can create them.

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

data "terraform_remote_state" "bootstrap" {
  backend = "gcs"
  config  = { bucket = module.config.state.bucket, prefix = "${module.config.state.prefix}/00-bootstrap" }
}

locals {
  org        = "organizations/${module.config.org_id}"
  deploy_sa  = data.terraform_remote_state.bootstrap.outputs.service_accounts.deploy.member
  folder_ids = merge({ bootstrap = data.terraform_remote_state.bootstrap.outputs.bootstrap_folder }, { for k, f in google_folder.this : k => f.name })
  # Bootstrap comes from layer 00.
  folders = { for k, v in module.config.folders : k => v if k != "bootstrap" }
  # Platform projects other than the seed, and the APIs each needs.
  projects = { for k, p in module.config.projects : k => p if k != "seed" }
  apis = {
    log_archive      = ["logging", "storage", "pubsub", "bigquery", "cloudkms"]
    security_tooling = ["securitycenter", "dlp", "pubsub", "cloudkms", "cloudasset"]
    forensics        = ["storage", "compute", "cloudkms"]
    recovery         = ["backupdr", "compute", "storage", "cloudkms"]
    identity         = ["managedidentities", "dns", "compute", "privilegedaccessmanager"]
    ai_platform      = ["aiplatform", "apigee", "modelarmor", "compute", "servicenetworking", "dns", "cloudkms"]
    shared_services  = ["osconfig", "monitoring", "certificatemanager", "privateca", "backupdr", "cloudbilling", "bigquery"]
    network          = ["compute", "dns", "networkconnectivity", "networksecurity", "certificatemanager", "servicenetworking"]
    vpc_prod         = ["compute", "dns", "servicenetworking", "networkconnectivity"]
    vpc_nonprod      = ["compute", "dns", "servicenetworking", "networkconnectivity"]
    vpc_dev          = ["compute", "dns", "servicenetworking", "networkconnectivity"]
  }
  project_apis = merge([for p, list in local.apis : { for a in distinct(concat(list, ["logging", "monitoring", "serviceusage", "cloudresourcemanager", "iam"])) : "${p}/${a}" => { project = p, api = a } }]...)
}

resource "google_folder" "this" {
  for_each            = local.folders
  display_name        = each.value
  parent              = local.org
  deletion_protection = true
}

resource "google_project" "platform" {
  for_each            = local.projects
  name                = each.value.name
  project_id          = module.config.project_ids[each.key]
  folder_id           = trimprefix(local.folder_ids[each.value.folder], "folders/")
  billing_account     = module.config.billing_account
  auto_create_network = false
  deletion_policy     = "PREVENT"
  labels              = module.labels.tags
}

resource "google_project_service" "platform" {
  for_each           = local.project_apis
  project            = google_project.platform[each.value.project].project_id
  service            = "${each.value.api}.googleapis.com"
  disable_on_destroy = false
}

# Liens so platform projects can't be deleted by mistake (also docs/spec/gcp.md section 13).
resource "google_resource_manager_lien" "platform" {
  for_each     = google_project.platform
  parent       = "projects/${each.value.number}"
  restrictions = ["resourcemanager.projects.delete"]
  origin       = "landing-zones"
  reason       = "Platform project: change through the landing-zones repo"
}

# Only the pipeline creates folders and projects. Authoritative, so the domain's default projectCreator grant goes.
resource "google_organization_iam_binding" "creators" {
  for_each = toset(["roles/resourcemanager.projectCreator", "roles/resourcemanager.folderCreator", "roles/billing.creator"])
  org_id   = module.config.org_id
  role     = each.key
  members  = each.key == "roles/billing.creator" ? [] : [local.deploy_sa]
}

resource "google_essential_contacts_contact" "this" {
  for_each                            = var.essential_contacts
  parent                              = local.org
  email                               = each.key
  language_tag                        = "en-AU"
  notification_category_subscriptions = each.value
}
