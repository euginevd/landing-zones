# Data platform blueprint, workload part: the shared base plus a BigQuery and Cloud Storage lake under a group-owned key.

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
  extra_repo_variables = {
    LAKE_BUCKET        = local.bucket
    LAKE_DATASETS_JSON = jsonencode({ for z in var.zones : z => replace("${var.app}_${var.environment}_${z}", "-", "_") })
  }
}

locals {
  bucket = "${var.project_id}-lake"
}

# GR-04: one HSM key for the lake's datasets and bucket.
resource "google_kms_key_ring" "data" {
  project  = var.project_id
  name     = "kr-${module.naming.prefix}-data"
  location = module.base.location
}

resource "google_kms_crypto_key" "data" {
  name            = "data"
  key_ring        = google_kms_key_ring.data.id
  rotation_period = "7776000s"
  version_template {
    algorithm        = "GOOGLE_SYMMETRIC_ENCRYPTION"
    protection_level = "HSM"
  }
  labels = var.labels
  lifecycle {
    prevent_destroy = true
  }
}

data "google_bigquery_default_service_account" "this" {
  project = var.project_id
}

data "google_storage_project_service_account" "this" {
  project = var.project_id
}

resource "google_kms_crypto_key_iam_member" "services" {
  for_each = {
    bigquery = data.google_bigquery_default_service_account.this.member
    storage  = "serviceAccount:${data.google_storage_project_service_account.this.email_address}"
  }
  crypto_key_id = google_kms_crypto_key.data.id
  role          = "roles/cloudkms.cryptoKeyEncrypterDecrypter"
  member        = each.value
}

resource "google_bigquery_dataset" "zone" {
  for_each                   = toset(var.zones)
  project                    = var.project_id
  dataset_id                 = replace("${var.app}_${var.environment}_${each.value}", "-", "_")
  location                   = module.base.location
  delete_contents_on_destroy = false
  max_time_travel_hours      = "168"
  default_encryption_configuration {
    kms_key_name = google_kms_crypto_key.data.id
  }
  labels     = merge(var.labels, { zone = each.value })
  depends_on = [google_kms_crypto_key_iam_member.services]
}

# nosemgrep: terraform.gcp.security.gcp-cloud-storage-logging.gcp-cloud-storage-logging -- access is logged by the organisation's Data Access audit logs (platform/gcp/30-logging)
resource "google_storage_bucket" "lake" {
  project                     = var.project_id
  name                        = local.bucket
  location                    = module.base.location
  uniform_bucket_level_access = true
  public_access_prevention    = "enforced"
  versioning {
    enabled = true
  }
  soft_delete_policy {
    retention_duration_seconds = 2592000
  }
  encryption {
    default_kms_key_name = google_kms_crypto_key.data.id
  }
  labels     = var.labels
  depends_on = [google_kms_crypto_key_iam_member.services]
}
