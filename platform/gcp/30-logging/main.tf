# Layer 30 (docs/spec/gcp.md section 4): org sinks to locked buckets in sec-log-archive, Data Access logs, and the Sentinel feed.

module "config" {
  source = "../../../modules/gcp/platform-config"
}

module "entra" {
  source = "../../../modules/azure/platform-config"
}

data "terraform_remote_state" "bootstrap" {
  backend = "gcs"
  config  = { bucket = module.config.state.bucket, prefix = "${module.config.state.prefix}/00-bootstrap" }
}

data "terraform_remote_state" "org" {
  backend = "gcs"
  config  = { bucket = module.config.state.bucket, prefix = "${module.config.state.prefix}/10-org" }
}

data "terraform_remote_state" "identity" {
  backend = "gcs"
  config  = { bucket = module.config.state.bucket, prefix = "${module.config.state.prefix}/20-identity" }
}

locals {
  org         = "organizations/${module.config.org_id}"
  project     = module.config.project_ids.log_archive
  location    = module.config.regions.sydney.location
  deploy_sa   = data.terraform_remote_state.bootstrap.outputs.service_accounts.deploy.member
  break_glass = data.terraform_remote_state.identity.outputs.break_glass_accounts

  # Audit, VPC flow, DNS and firewall logs from every project, plus Cloud Identity sign-ins.
  audit_filter = join(" OR ", [
    "logName:\"/logs/cloudaudit.googleapis.com\"",
    "logName:\"/logs/compute.googleapis.com%2Fvpc_flows\"",
    "logName:\"/logs/dns.googleapis.com%2Fdns_queries\"",
    "logName:\"/logs/compute.googleapis.com%2Ffirewall\"",
    "logName:\"/logs/networksecurity.googleapis.com%2Ffirewall_threat\"",
    "protoPayload.serviceName=\"login.googleapis.com\"",
  ])
  # Services that hold customer data get Data Access logs.
  data_access_services = ["storage.googleapis.com", "bigquery.googleapis.com", "cloudsql.googleapis.com", "spanner.googleapis.com", "alloydb.googleapis.com",
  "aiplatform.googleapis.com", "secretmanager.googleapis.com", "cloudkms.googleapis.com", "firestore.googleapis.com", "modelarmor.googleapis.com"]
}

resource "google_kms_key_ring" "logs" {
  project  = local.project
  name     = "lz-logs"
  location = local.location
}

resource "google_kms_crypto_key" "logs" {
  name            = "lz-logs"
  key_ring        = google_kms_key_ring.logs.id
  rotation_period = "7776000s"
  version_template {
    algorithm        = "GOOGLE_SYMMETRIC_ENCRYPTION"
    protection_level = "HSM"
  }
  lifecycle {
    prevent_destroy = true
  }
}

data "google_logging_project_cmek_settings" "this" {
  project = local.project
}

resource "google_kms_crypto_key_iam_member" "logging" {
  crypto_key_id = google_kms_crypto_key.logs.id
  role          = "roles/cloudkms.cryptoKeyEncrypterDecrypter"
  member        = "serviceAccount:${data.google_logging_project_cmek_settings.this.service_account_id}"
}

# Locked for seven years: the retention can't be shortened and the bucket can't be deleted.
resource "google_logging_project_bucket_config" "audit" {
  project          = local.project
  bucket_id        = "lz-audit"
  location         = local.location
  retention_days   = 2557
  locked           = true
  enable_analytics = true
  description      = "Org-wide audit, flow, DNS and firewall logs. Seven years, locked."
  cmek_settings {
    kms_key_name = google_kms_crypto_key.logs.id
  }
  depends_on = [google_kms_crypto_key_iam_member.logging]
}

resource "google_logging_organization_sink" "audit" {
  name             = "lz-audit-to-archive"
  org_id           = module.config.org_id
  destination      = "logging.googleapis.com/${google_logging_project_bucket_config.audit.id}"
  filter           = local.audit_filter
  include_children = true
}

resource "google_project_iam_member" "audit_writer" {
  project = local.project
  role    = "roles/logging.bucketWriter"
  member  = google_logging_organization_sink.audit.writer_identity
  condition {
    title      = "lz-audit only"
    expression = "resource.name.endsWith(\"locations/${local.location}/buckets/lz-audit\")"
  }
}

resource "google_organization_iam_audit_config" "data_access" {
  for_each = toset(local.data_access_services)
  org_id   = module.config.org_id
  service  = each.key
  audit_log_config {
    log_type = "ADMIN_READ"
  }
  audit_log_config {
    log_type = "DATA_READ"
  }
  audit_log_config {
    log_type = "DATA_WRITE"
  }
}

# Sentinel reads logs and Security Command Center findings from Pub/Sub, signing in with federation from Entra.
resource "google_kms_crypto_key_iam_member" "pubsub" {
  crypto_key_id = google_kms_crypto_key.logs.id
  role          = "roles/cloudkms.cryptoKeyEncrypterDecrypter"
  member        = "serviceAccount:service-${data.terraform_remote_state.org.outputs.projects.log_archive.number}@gcp-sa-pubsub.iam.gserviceaccount.com"
}

resource "google_pubsub_topic" "sentinel" {
  for_each                   = toset(["logs", "scc-findings"])
  project                    = local.project
  name                       = "sentinel-${each.key}"
  kms_key_name               = google_kms_crypto_key.logs.id
  message_retention_duration = "604800s"
  message_storage_policy {
    allowed_persistence_regions = [local.location, module.config.regions.melbourne.location]
  }
  depends_on = [google_kms_crypto_key_iam_member.pubsub]
}

resource "google_pubsub_subscription" "sentinel" {
  for_each                   = google_pubsub_topic.sentinel
  project                    = local.project
  name                       = "${each.value.name}-sentinel"
  topic                      = each.value.id
  ack_deadline_seconds       = 60
  message_retention_duration = "604800s"
  expiration_policy {
    ttl = ""
  }
}

resource "google_logging_organization_sink" "sentinel" {
  name             = "lz-audit-to-sentinel"
  org_id           = module.config.org_id
  destination      = "pubsub.googleapis.com/${google_pubsub_topic.sentinel["logs"].id}"
  filter           = local.audit_filter
  include_children = true
}

resource "google_pubsub_topic_iam_member" "sentinel_sink" {
  project = local.project
  topic   = google_pubsub_topic.sentinel["logs"].name
  role    = "roles/pubsub.publisher"
  member  = google_logging_organization_sink.sentinel.writer_identity
}

resource "google_scc_v2_organization_notification_config" "sentinel" {
  config_id    = "lz-findings-to-sentinel"
  organization = module.config.org_id
  location     = "global"
  description  = "Active findings to Sentinel"
  pubsub_topic = google_pubsub_topic.sentinel["scc-findings"].id
  streaming_config {
    filter = "state = \"ACTIVE\" AND mute != \"MUTED\""
  }
}

resource "google_iam_workload_identity_pool" "sentinel" {
  project                   = local.project
  workload_identity_pool_id = "sentinel"
  display_name              = "Microsoft Sentinel"
}

resource "google_iam_workload_identity_pool_provider" "sentinel" {
  project                            = local.project
  workload_identity_pool_id          = google_iam_workload_identity_pool.sentinel.workload_identity_pool_id
  workload_identity_pool_provider_id = "entra"
  display_name                       = "Entra ID"
  attribute_mapping                  = { "google.subject" = "assertion.sub" }
  attribute_condition                = "assertion.tid == '${module.entra.tenant_id}'"
  oidc {
    issuer_uri        = "https://sts.windows.net/${module.entra.tenant_id}/"
    allowed_audiences = [var.sentinel_app_id_uri]
  }
}

resource "google_service_account" "sentinel" {
  project      = local.project
  account_id   = "sa-sentinel-reader"
  display_name = "Microsoft Sentinel GCP connector"
}

resource "google_service_account_iam_member" "sentinel" {
  service_account_id = google_service_account.sentinel.name
  role               = "roles/iam.workloadIdentityUser"
  member             = "principalSet://iam.googleapis.com/${google_iam_workload_identity_pool.sentinel.name}/*"
}

resource "google_pubsub_subscription_iam_member" "sentinel" {
  for_each     = google_pubsub_subscription.sentinel
  project      = local.project
  subscription = each.value.name
  role         = "roles/pubsub.subscriber"
  member       = "serviceAccount:${google_service_account.sentinel.email}"
}

# Sinks can't be changed or deleted by anyone but the pipeline.
resource "google_iam_deny_policy" "logging" {
  parent       = urlencode("cloudresourcemanager.googleapis.com/${local.org}")
  name         = "lz-protect-logging"
  display_name = "Log sinks and buckets can't be removed"
  rules {
    description = "Only the deploy service account changes org sinks and log buckets"
    deny_rule {
      denied_principals    = ["principalSet://goog/public:all"]
      exception_principals = ["principal://iam.googleapis.com/projects/-/serviceAccounts/${trimprefix(local.deploy_sa, "serviceAccount:")}"]
      denied_permissions   = ["logging.googleapis.com/sinks.delete", "logging.googleapis.com/sinks.update", "logging.googleapis.com/buckets.delete", "logging.googleapis.com/buckets.update"]
    }
  }
}

# Break-glass sign-ins alert the SOC.
resource "google_logging_metric" "break_glass" {
  project     = local.project
  name        = "lz-break-glass-sign-in"
  bucket_name = google_logging_project_bucket_config.audit.id
  description = "Sign-ins by the Cloud Identity break-glass accounts"
  filter      = "protoPayload.serviceName=\"login.googleapis.com\" AND protoPayload.authenticationInfo.principalEmail=(${join(" OR ", [for a in local.break_glass : "\"${a}\""])})"
  metric_descriptor {
    metric_kind = "DELTA"
    value_type  = "INT64"
  }
}

resource "google_monitoring_notification_channel" "secops" {
  project      = local.project
  display_name = "SecOps"
  type         = "email"
  labels       = { email_address = var.secops_email }
}

resource "google_monitoring_alert_policy" "break_glass" {
  project      = local.project
  display_name = "Break-glass sign-in"
  combiner     = "OR"
  severity     = "CRITICAL"
  conditions {
    display_name = "Any break-glass sign-in"
    condition_threshold {
      filter          = "metric.type=\"logging.googleapis.com/user/${google_logging_metric.break_glass.name}\" AND resource.type=\"logging_bucket\""
      comparison      = "COMPARISON_GT"
      threshold_value = 0
      duration        = "0s"
      aggregations {
        alignment_period   = "60s"
        per_series_aligner = "ALIGN_COUNT"
      }
    }
  }
  notification_channels = [google_monitoring_notification_channel.secops.id]
}
