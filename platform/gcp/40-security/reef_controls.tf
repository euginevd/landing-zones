# Group controls (docs/spec/gcp.md section 13): key custody, forensics evidence. Approved services are GR-11; liens are in 10-org.

locals {
  keys     = module.config.project_ids.security_tooling
  projects = data.terraform_remote_state.org.outputs.projects
  # The one list of companies in the group, kept in the request schema (decision 0068).
  companies = toset(jsondecode(file("${path.module}/../../../requests/schemas/request.v1.json")).properties.spec.properties.company.enum)
}

# Cloud KMS Autokey: a CMEK per resource, created on demand in sec-security-tooling, for every team folder.
resource "google_kms_autokey_config" "teams" {
  for_each    = toset(["production", "nonproduction", "development", "sandbox", "transitional"])
  folder      = trimprefix(local.folders[each.key], "folders/")
  key_project = "projects/${local.keys}"
}

# Restricted data: Cloud EKM over the interconnect to the group's Thales CipherTrust Manager (keys never leave the group).
# Each company has its own crypto space, connection and key, so revoking one leaves the others working (decision 0069).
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
  for_each            = local.companies
  project             = local.keys
  name                = "ekm-${each.key}-syd"
  location            = "australia-southeast1"
  key_management_mode = "CLOUD_KMS"
  crypto_space_path   = "v0/cryptospaces/${each.key}-restricted"
  service_resolvers {
    service_directory_service = google_service_directory_service.thales.id
    hostname                  = "ekm.reef.internal"
    server_certificates {
      raw_der = var.thales_server_certificate
    }
  }
}

resource "google_kms_key_ring" "restricted" {
  for_each = local.companies
  project  = local.keys
  name     = "kr-restricted-${each.key}-syd"
  location = "australia-southeast1"
}

resource "google_kms_crypto_key" "restricted" {
  for_each           = local.companies
  name               = "restricted-data"
  key_ring           = google_kms_key_ring.restricted[each.key].id
  crypto_key_backend = google_kms_ekm_connection.thales[each.key].id
  labels             = merge(local.ops_labels, { company = each.key })
  version_template {
    algorithm        = "EXTERNAL_SYMMETRIC_ENCRYPTION"
    protection_level = "EXTERNAL_VPC"
  }
  lifecycle {
    prevent_destroy = true
  }
}

# Evidence store in sec-forensics: write-once for seven years.
# nosemgrep: terraform.gcp.security.gcp-cloud-storage-logging.gcp-cloud-storage-logging -- access is logged by the organisation's Data Access audit logs (platform/gcp/30-logging)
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

# Chain of custody (scripts/custody.py): SecOps signs evidence manifests with an HSM key; Data Access logs record each signature.
resource "google_kms_key_ring" "custody" {
  project  = module.config.project_ids.forensics
  name     = "kr-evidence-custody-syd"
  location = "australia-southeast1"
}

# No rotation period: Cloud KMS rotates only symmetric keys automatically. Old versions stay to verify old manifests.
resource "google_kms_crypto_key" "custody" {
  name     = "evidence-custody"
  key_ring = google_kms_key_ring.custody.id
  purpose  = "ASYMMETRIC_SIGN"
  labels   = local.ops_labels
  version_template {
    algorithm        = "EC_SIGN_P256_SHA256"
    protection_level = "HSM"
  }
  lifecycle {
    prevent_destroy = true
  }
}

# Authoritative for this role on this key: only the forensics group signs.
resource "google_kms_crypto_key_iam_binding" "custody" {
  crypto_key_id = google_kms_crypto_key.custody.id
  role          = "roles/cloudkms.signerVerifier"
  members       = ["group:${var.secops_group}"]
}
