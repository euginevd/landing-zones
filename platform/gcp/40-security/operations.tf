# Operations (docs/spec/gcp.md section 12): Ops Agent and VM Manager everywhere, platform alerts to Datadog, budgets and cost export, certificates.

locals {
  ops_labels = { "app-code" = "plat", environment = "prod", owner = "plat-owners", company = "group", "cost-centre" = "cc-1000", "data-classification" = "internal", criticality = "critical" }
  ops        = module.config.project_ids.shared_services
  # Folders whose servers get the Ops Agent and report patch state; Sandbox included.
  agent_folders = [for k in ["common", "network", "production", "nonproduction", "development", "sandbox", "transitional"] : local.folders[k]]
}

# Ops Agent and OS inventory on every Linux and Windows server, rolled out 10% at a time.
resource "google_os_config_v2_policy_orchestrator_for_organization" "ops_agent" {
  organization_id        = module.config.org_id
  policy_orchestrator_id = "lz-ops-agent"
  action                 = "UPSERT"
  state                  = "ACTIVE"
  description            = "Ops Agent on every server"
  labels                 = local.ops_labels
  orchestrated_resource {
    id = "lz-ops-agent"
    os_policy_assignment_v1_payload {
      instance_filter {
        all = true
      }
      os_policies {
        id   = "ops-agent"
        mode = "ENFORCEMENT"
        resource_groups {
          inventory_filters {
            os_short_name = "debian"
          }
          inventory_filters {
            os_short_name = "rhel"
          }
          inventory_filters {
            os_short_name = "ubuntu"
          }
          resources {
            id = "install-linux"
            exec {
              validate {
                interpreter = "SHELL"
                script      = "systemctl is-active --quiet google-cloud-ops-agent && exit 100 || exit 101"
              }
              enforce {
                interpreter = "SHELL"
                script      = "curl -sSfO https://dl.google.com/cloudagents/add-google-cloud-ops-agent-repo.sh && bash add-google-cloud-ops-agent-repo.sh --also-install && exit 100"
              }
            }
          }
        }
        resource_groups {
          inventory_filters {
            os_short_name = "windows"
          }
          resources {
            id = "install-windows"
            exec {
              validate {
                interpreter = "POWERSHELL"
                script      = "if ((Get-Service google-cloud-ops-agent -ErrorAction SilentlyContinue).Status -eq 'Running') { exit 100 } else { exit 101 }"
              }
              enforce {
                interpreter = "POWERSHELL"
                script      = "(New-Object Net.WebClient).DownloadFile('https://dl.google.com/cloudagents/add-google-cloud-ops-agent-repo.ps1', \"$env:TEMP\\ops-agent.ps1\"); & \"$env:TEMP\\ops-agent.ps1\" -AlsoInstall; exit 100"
              }
            }
          }
        }
      }
      rollout {
        min_wait_duration = "600s"
        disruption_budget {
          percent = 10
        }
      }
    }
  }
  orchestration_scope {
    selectors {
      resource_hierarchy_selector {
        included_folders = local.agent_folders
      }
    }
  }
}

# One metrics scope in infra-shared-services sees every platform project.
resource "google_monitoring_monitored_project" "platform" {
  for_each      = { for k, p in module.config.project_ids : k => p if k != "shared_services" }
  metrics_scope = "locations/global/metricsScopes/${local.ops}"
  name          = each.value
}

# Datadog reads metrics through a keyless service account it impersonates, and alerts and logs through Pub/Sub.
resource "google_service_account" "datadog" {
  project      = local.ops
  account_id   = "sa-datadog"
  display_name = "Datadog integration (read only)"
}

resource "google_service_account_iam_member" "datadog" {
  service_account_id = google_service_account.datadog.name
  role               = "roles/iam.serviceAccountTokenCreator"
  member             = "serviceAccount:${var.datadog_principal}"
}

resource "google_organization_iam_member" "datadog" {
  for_each = toset(["roles/monitoring.viewer", "roles/compute.viewer", "roles/cloudasset.viewer", "roles/browser"])
  org_id   = module.config.org_id
  role     = each.value
  member   = "serviceAccount:${google_service_account.datadog.email}"
}

resource "google_kms_crypto_key_iam_member" "pubsub" {
  crypto_key_id = google_kms_crypto_key.ops.id
  role          = "roles/cloudkms.cryptoKeyEncrypterDecrypter"
  member        = "serviceAccount:service-${data.terraform_remote_state.org.outputs.projects.shared_services.number}@gcp-sa-pubsub.iam.gserviceaccount.com"
}

resource "google_pubsub_topic" "datadog" {
  for_each                   = toset(["alerts", "logs"])
  project                    = local.ops
  name                       = "datadog-${each.key}"
  kms_key_name               = google_kms_crypto_key.ops.id
  message_retention_duration = "86400s"
  labels                     = local.ops_labels
  message_storage_policy {
    allowed_persistence_regions = ["australia-southeast1", "australia-southeast2"]
  }
  depends_on = [google_kms_crypto_key_iam_member.pubsub]
}

resource "google_pubsub_subscription" "datadog" {
  for_each                   = google_pubsub_topic.datadog
  project                    = local.ops
  name                       = "datadog-${each.key}"
  topic                      = each.value.id
  ack_deadline_seconds       = 60
  message_retention_duration = "604800s"
  expiration_policy {
    ttl = ""
  }
}

resource "google_pubsub_subscription_iam_member" "datadog" {
  for_each     = google_pubsub_subscription.datadog
  project      = local.ops
  subscription = each.value.name
  role         = "roles/pubsub.subscriber"
  member       = "serviceAccount:${google_service_account.datadog.email}"
}

resource "google_logging_organization_sink" "datadog" {
  name             = "lz-datadog"
  org_id           = module.config.org_id
  include_children = true
  destination      = "pubsub.googleapis.com/${google_pubsub_topic.datadog["logs"].id}"
  filter           = "severity>=WARNING AND NOT logName:\"data_access\""
}

resource "google_pubsub_topic_iam_member" "datadog_sink" {
  project = local.ops
  topic   = google_pubsub_topic.datadog["logs"].name
  role    = "roles/pubsub.publisher"
  member  = google_logging_organization_sink.datadog.writer_identity
}

resource "google_monitoring_notification_channel" "platform" {
  for_each     = { email = { type = "email", labels = { email_address = var.platform_email } }, datadog = { type = "pubsub", labels = { topic = google_pubsub_topic.datadog["alerts"].id } } }
  project      = local.ops
  display_name = "lz-platform-${each.key}"
  type         = each.value.type
  labels       = each.value.labels
}

resource "google_pubsub_topic_iam_member" "monitoring" {
  project = local.ops
  topic   = google_pubsub_topic.datadog["alerts"].name
  role    = "roles/pubsub.publisher"
  member  = "serviceAccount:service-${data.terraform_remote_state.org.outputs.projects.shared_services.number}@gcp-sa-monitoring-notification.iam.gserviceaccount.com"
}

# Platform faults: hybrid links, NAT, the AI gateway and patch compliance.
locals {
  platform_alerts = {
    vpn-down          = { filter = "metric.type=\"vpn.googleapis.com/tunnel_established\" AND resource.type=\"vpn_gateway\"", comparison = "COMPARISON_LT", threshold = 1, aligner = "ALIGN_MIN", severity = "CRITICAL" }
    interconnect-down = { filter = "metric.type=\"interconnect.googleapis.com/network/interconnect/link/operational\" AND resource.type=\"interconnect\"", comparison = "COMPARISON_LT", threshold = 1, aligner = "ALIGN_MIN", severity = "CRITICAL" }
    nat-drops         = { filter = "metric.type=\"router.googleapis.com/nat/dropped_sent_packets_count\" AND resource.type=\"nat_gateway\"", comparison = "COMPARISON_GT", threshold = 0, aligner = "ALIGN_RATE", severity = "WARNING" }
    ai-gateway-5xx    = { filter = "metric.type=\"apigee.googleapis.com/proxy/response_count\" AND resource.type=\"apigee.googleapis.com/Proxy\" AND metric.label.response_code>=500", comparison = "COMPARISON_GT", threshold = 5, aligner = "ALIGN_RATE", severity = "ERROR" }
    patch-failed      = { filter = "metric.type=\"logging.googleapis.com/user/lz-patch-failed\" AND resource.type=\"global\"", comparison = "COMPARISON_GT", threshold = 0, aligner = "ALIGN_COUNT", severity = "WARNING" }
  }
}

resource "google_logging_metric" "patch_failed" {
  project = local.ops
  name    = "lz-patch-failed"
  filter  = "resource.type=\"gce_instance\" AND jsonPayload.@type=\"type.googleapis.com/google.cloud.osconfig.v1.PatchJob\" AND jsonPayload.state=\"FAILED\""
  metric_descriptor {
    metric_kind = "DELTA"
    value_type  = "INT64"
  }
}

resource "google_monitoring_alert_policy" "platform" {
  for_each              = local.platform_alerts
  project               = local.ops
  display_name          = "lz ${each.key}"
  combiner              = "OR"
  severity              = each.value.severity
  notification_channels = [for c in google_monitoring_notification_channel.platform : c.id]
  user_labels           = { owner = "plat-owners" }
  conditions {
    display_name = each.key
    condition_threshold {
      filter          = each.value.filter
      comparison      = each.value.comparison
      threshold_value = each.value.threshold
      duration        = "300s"
      aggregations {
        alignment_period   = "300s"
        per_series_aligner = each.value.aligner
      }
    }
  }
  alert_strategy {
    auto_close = "86400s"
  }
  depends_on = [google_logging_metric.patch_failed]
}

# Cost: budgets per cost centre on the billing account, and the billing export reported by cost-centre label.
resource "google_billing_budget" "cost_centre" {
  for_each        = var.cost_centre_budgets
  billing_account = module.config.billing_account
  display_name    = "lz-${each.key}"
  amount {
    specified_amount {
      currency_code = "AUD"
      units         = tostring(each.value)
    }
  }
  budget_filter {
    labels                 = { "cost-centre" = each.key }
    calendar_period        = "MONTH"
    credit_types_treatment = "INCLUDE_ALL_CREDITS"
  }
  dynamic "threshold_rules" {
    for_each = [0.8, 1.0]
    content {
      threshold_percent = threshold_rules.value
    }
  }
  all_updates_rule {
    monitoring_notification_channels = [google_monitoring_notification_channel.platform["email"].id]
    disable_default_iam_recipients   = false
  }
}

resource "google_bigquery_dataset" "billing" {
  project                    = local.ops
  dataset_id                 = "billing_export"
  location                   = "australia-southeast1"
  description                = "Cloud Billing detailed export, set on the billing account by hand (decision gcp/0014)."
  delete_contents_on_destroy = false
  labels                     = local.ops_labels
  default_encryption_configuration {
    kms_key_name = google_kms_crypto_key.ops.id
  }
}

resource "google_bigquery_table" "cost_by_cost_centre" {
  project             = local.ops
  dataset_id          = google_bigquery_dataset.billing.dataset_id
  table_id            = "cost_by_cost_centre"
  deletion_protection = true
  view {
    use_legacy_sql = false
    query          = <<-SQL
      SELECT invoice.month AS month,
        IFNULL((SELECT value FROM UNNEST(labels) WHERE key = 'cost-centre'), 'untagged') AS cost_centre,
        project.id AS project, SUM(cost) + SUM(IFNULL((SELECT SUM(c.amount) FROM UNNEST(credits) c), 0)) AS net_cost
      FROM `${local.ops}.billing_export.gcp_billing_export_resource_v1_${replace(module.config.billing_account, "-", "_")}`
      GROUP BY month, cost_centre, project
    SQL
  }
}

resource "google_kms_key_ring" "ops" {
  project  = local.ops
  name     = "kr-ops-syd"
  location = "australia-southeast1"
}

resource "google_kms_crypto_key" "ops" {
  name            = "ops"
  key_ring        = google_kms_key_ring.ops.id
  rotation_period = "7776000s"
  version_template {
    algorithm        = "GOOGLE_SYMMETRIC_ENCRYPTION"
    protection_level = "HSM"
  }
  lifecycle {
    prevent_destroy = true
  }
}

resource "google_kms_crypto_key_iam_member" "bigquery" {
  crypto_key_id = google_kms_crypto_key.ops.id
  role          = "roles/cloudkms.cryptoKeyEncrypterDecrypter"
  member        = "serviceAccount:bq-${data.terraform_remote_state.org.outputs.projects.shared_services.number}@bigquery-encryption.iam.gserviceaccount.com"
}

# Private certificates: CA Service pool in Sydney under the group's offline root, used by Certificate Manager; Venafi keeps the inventory.
resource "google_privateca_ca_pool" "internal" {
  project  = local.ops
  name     = "lz-internal-syd"
  location = "australia-southeast1"
  tier     = "ENTERPRISE"
  labels   = local.ops_labels
  publishing_options {
    publish_ca_cert = true
    publish_crl     = true
  }
  issuance_policy {
    maximum_lifetime = "7776000s"
    allowed_key_types {
      elliptic_curve {
        signature_algorithm = "ECDSA_P256"
      }
    }
    allowed_key_types {
      rsa {
        min_modulus_size = 3072
      }
    }
  }
}

resource "google_privateca_certificate_authority" "issuing" {
  project                  = local.ops
  pool                     = google_privateca_ca_pool.internal.name
  certificate_authority_id = "lz-issuing-syd"
  location                 = "australia-southeast1"
  type                     = "SUBORDINATE"
  deletion_protection      = true
  lifetime                 = "94608000s"
  labels                   = local.ops_labels
  key_spec {
    algorithm = "EC_P384_SHA384"
  }
  config {
    subject_config {
      subject {
        organization = "Reef Financial Group"
        common_name  = "Reef GCP Issuing CA Sydney"
      }
    }
    x509_config {
      ca_options {
        is_ca                  = true
        max_issuer_path_length = 0
      }
      key_usage {
        base_key_usage {
          cert_sign = true
          crl_sign  = true
        }
        extended_key_usage {
          server_auth = true
          client_auth = true
        }
      }
    }
  }
}

resource "google_certificate_manager_certificate_issuance_config" "internal" {
  project                    = local.ops
  name                       = "lz-internal"
  location                   = "global"
  rotation_window_percentage = 66
  key_algorithm              = "ECDSA_P256"
  lifetime                   = "2592000s"
  labels                     = local.ops_labels
  certificate_authority_config {
    certificate_authority_service_config {
      ca_pool = google_privateca_ca_pool.internal.id
    }
  }
}

resource "google_service_account" "venafi" {
  project      = local.ops
  account_id   = "sa-venafi"
  display_name = "Venafi certificate inventory (read only)"
}

resource "google_service_account_iam_member" "venafi" {
  service_account_id = google_service_account.venafi.name
  role               = "roles/iam.workloadIdentityUser"
  member             = var.venafi_principal
}

resource "google_organization_iam_member" "venafi" {
  for_each = toset(["roles/certificatemanager.viewer", "roles/privateca.auditor", "roles/compute.viewer"])
  org_id   = module.config.org_id
  role     = each.value
  member   = "serviceAccount:${google_service_account.venafi.email}"
}
