# Bank controls (docs/spec/gcp.md section 13): key custody, forensics evidence. Approved services are GR-11; liens are in 10-org.

locals {
  keys     = module.config.project_ids.security_tooling
  projects = data.terraform_remote_state.org.outputs.projects
}

# Cloud KMS Autokey: a CMEK per resource, created on demand in sec-security-tooling, for every team folder.
resource "google_kms_autokey_config" "teams" {
  for_each    = toset(["production", "nonproduction", "development", "sandbox", "transitional"])
  folder      = trimprefix(local.folders[each.key], "folders/")
  key_project = "projects/${local.keys}"
}

# Restricted data: Cloud EKM over the interconnect to the bank's Thales CipherTrust Manager (keys never leave the bank).
resource "google_service_directory_namespace" "ekm" {
  project      = local.keys
  location     = "australia-southeast1"
  namespace_id = "ekm"
  labels       = local.ops_labels
}

resource "google_service_directory_service" "thales" {
  namespace  = google_service_directory_namespace.ekm.id
  service_id = "thales-ciphertrust"
}

resource "google_service_directory_endpoint" "thales" {
  for_each    = var.thales_endpoints
  service     = google_service_directory_service.thales.id
  endpoint_id = each.key
  address     = each.value
  port        = 443
  network     = "projects/${local.projects.network.number}/locations/global/networks/vpc-hub"
}

resource "google_kms_ekm_connection" "thales" {
  project             = local.keys
  name                = "ekm-thales-syd"
  location            = "australia-southeast1"
  key_management_mode = "CLOUD_KMS"
  crypto_space_path   = "v0/cryptospaces/arcvault-restricted"
  service_resolvers {
    service_directory_service = google_service_directory_service.thales.id
    hostname                  = "ekm.arcvault.internal"
    server_certificates {
      raw_der = var.thales_server_certificate
    }
  }
}

resource "google_kms_key_ring" "restricted" {
  project  = local.keys
  name     = "kr-restricted-syd"
  location = "australia-southeast1"
}

resource "google_kms_crypto_key" "restricted" {
  name               = "restricted-data"
  key_ring           = google_kms_key_ring.restricted.id
  crypto_key_backend = google_kms_ekm_connection.thales.id
  labels             = local.ops_labels
  version_template {
    algorithm        = "EXTERNAL_SYMMETRIC_ENCRYPTION"
    protection_level = "EXTERNAL_VPC"
  }
  lifecycle {
    prevent_destroy = true
  }
}

# Evidence store in sec-forensics: write-once for seven years.
resource "google_storage_bucket" "forensics" {
  project                     = module.config.project_ids.forensics
  name                        = "${module.config.prefix}-sec-forensics-evidence"
  location                    = "australia-southeast1"
  storage_class               = "STANDARD"
  uniform_bucket_level_access = true
  public_access_prevention    = "enforced"
  force_destroy               = false
  labels                      = local.ops_labels
  versioning {
    enabled = true
  }
  retention_policy {
    retention_period = 2557 * 86400
    is_locked        = true
  }
  encryption {
    default_kms_key_name = google_kms_crypto_key.ops.id
  }
}

resource "google_storage_bucket_iam_member" "forensics" {
  bucket = google_storage_bucket.forensics.name
  role   = "roles/storage.objectCreator"
  member = "group:${var.secops_group}"
}
