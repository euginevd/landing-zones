# Shared AI gateway in infra-ai-platform (docs/spec/gcp.md section 11): Apigee over PSC, Model Armor, Agent Gateway, Australian endpoints only.

locals {
  primary = var.regions["sydney"]
  # Vertex AI regional endpoints; the global endpoint is never a target.
  endpoints = { for k, l in var.regions : k => "${l}-aiplatform.googleapis.com" }
  filters = {
    rai = ["SEXUALLY_EXPLICIT", "HATE_SPEECH", "HARASSMENT", "DANGEROUS"]
  }
}

resource "google_kms_key_ring" "ai" {
  for_each = var.regions
  project  = var.project_id
  name     = "kr-ai-gateway-${each.key}"
  location = each.value
}

resource "google_kms_crypto_key" "ai" {
  for_each        = var.regions
  name            = "apigee"
  key_ring        = google_kms_key_ring.ai[each.key].id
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

resource "google_project_service_identity" "apigee" {
  provider = google-beta
  project  = var.project_id
  service  = "apigee.googleapis.com"
}

resource "google_kms_crypto_key_iam_member" "apigee" {
  for_each      = var.regions
  crypto_key_id = google_kms_crypto_key.ai[each.key].id
  role          = "roles/cloudkms.cryptoKeyEncrypterDecrypter"
  member        = "serviceAccount:${google_project_service_identity.apigee.email}"
}

# PSC-only Apigee: no VPC peering, runtime data and disks on group keys.
resource "google_apigee_organization" "this" {
  project_id                           = var.project_id
  analytics_region                     = local.primary
  runtime_type                         = "CLOUD"
  billing_type                         = "PAYG"
  disable_vpc_peering                  = true
  runtime_database_encryption_key_name = google_kms_crypto_key.ai["sydney"].id
  retention                            = "MINIMUM"
  depends_on                           = [google_kms_crypto_key_iam_member.apigee]
}

resource "google_apigee_instance" "this" {
  for_each                 = var.regions
  name                     = "ai-${each.key}"
  location                 = each.value
  org_id                   = google_apigee_organization.this.id
  disk_encryption_key_name = google_kms_crypto_key.ai[each.key].id
  consumer_accept_list     = [var.network.project]
  access_logging_config {
    enabled = true
    filter  = "status_code >= 0"
  }
}

resource "google_apigee_environment" "ai" {
  org_id          = google_apigee_organization.this.id
  name            = "ai"
  description     = "AI gateway"
  type            = "COMPREHENSIVE"
  deployment_type = "PROXY"
  api_proxy_type  = "PROGRAMMABLE"
}

resource "google_apigee_instance_attachment" "ai" {
  for_each    = var.regions
  instance_id = google_apigee_instance.this[each.key].id
  environment = google_apigee_environment.ai.name
}

resource "google_apigee_envgroup" "ai" {
  org_id    = google_apigee_organization.this.id
  name      = "ai"
  hostnames = ["ai.${trimsuffix(var.network.dns_name, ".")}"]
}

resource "google_apigee_envgroup_attachment" "ai" {
  envgroup_id = google_apigee_envgroup.ai.id
  environment = google_apigee_environment.ai.name
}

resource "google_apigee_target_server" "vertex" {
  for_each = local.endpoints
  env_id   = google_apigee_environment.ai.id
  name     = "vertex-${each.key}"
  host     = each.value
  port     = 443
  protocol = "HTTP"
  s_sl_info {
    enabled = true
  }
}

# Service account the proxy calls Vertex AI as.
resource "google_service_account" "gateway" {
  project      = var.project_id
  account_id   = "sa-ai-gateway"
  display_name = "AI gateway to Vertex AI"
}

resource "google_project_iam_member" "gateway" {
  for_each = toset(["roles/aiplatform.user", "roles/modelarmor.user"])
  project  = var.project_id
  role     = each.value
  member   = "serviceAccount:${google_service_account.gateway.email}"
}

resource "google_apigee_api" "gateway" {
  count         = var.proxy_bundle == null ? 0 : 1
  org_id        = google_apigee_organization.this.name
  name          = "ai-gateway"
  config_bundle = var.proxy_bundle
}

resource "google_apigee_api_deployment" "gateway" {
  count           = var.proxy_bundle == null ? 0 : 1
  org_id          = google_apigee_organization.this.name
  environment     = google_apigee_environment.ai.name
  proxy_id        = google_apigee_api.gateway[0].name
  revision        = google_apigee_api.gateway[0].latest_revision_id
  service_account = google_service_account.gateway.email
}

# One product per team: the models it may call and its token quota, read by the proxy's LLMTokenQuota.
# A suspended team loses its product, so its agents' calls are refused (GR-13 kill switch).
resource "google_apigee_api_product" "team" {
  for_each      = { for k, t in var.teams : k => t if !t.suspended }
  org_id        = google_apigee_organization.this.id
  name          = "ai-${each.key}"
  display_name  = "AI models for ${each.key}"
  approval_type = "manual"
  environments  = [google_apigee_environment.ai.name]
  attributes {
    name  = "access"
    value = "internal"
  }
  operation_group {
    operation_config_type = "proxy"
    operation_configs {
      api_source = "ai-gateway"
      dynamic "operations" {
        for_each = each.value.models
        content {
          resource = "/v1/projects/*/locations/*/${operations.value}:*"
          methods  = ["POST"]
        }
      }
      quota {
        limit     = tostring(each.value.tokens_per_minute)
        interval  = "1"
        time_unit = "minute"
      }
    }
  }
}

# PSC endpoint for the gateway in the hub, at ai.gcp.reef.internal.
resource "google_compute_subnetwork" "ai" {
  for_each                 = var.regions
  project                  = var.network.project
  name                     = "snet-ai-${each.key}"
  region                   = each.value
  network                  = var.network.vpc
  ip_cidr_range            = var.network.ai_range[each.key]
  private_ip_google_access = true
  log_config {
    aggregation_interval = "INTERVAL_5_SEC"
    flow_sampling        = 0.5
    metadata             = "INCLUDE_ALL_METADATA"
  }
}

resource "google_compute_address" "gateway" {
  for_each     = var.regions
  project      = var.network.project
  name         = "psc-ai-gateway-${each.key}"
  region       = each.value
  subnetwork   = google_compute_subnetwork.ai[each.key].id
  address_type = "INTERNAL"
}

resource "google_compute_forwarding_rule" "gateway" {
  for_each              = var.regions
  project               = var.network.project
  name                  = "psc-ai-gateway-${each.key}"
  region                = each.value
  network               = var.network.vpc
  ip_address            = google_compute_address.gateway[each.key].id
  target                = google_apigee_instance.this[each.key].service_attachment
  load_balancing_scheme = ""
}

resource "google_dns_record_set" "gateway" {
  project      = var.network.project
  managed_zone = var.network.dns_zone
  name         = "ai.${var.network.dns_name}"
  type         = "A"
  ttl          = 60
  routing_policy {
    dynamic "geo" {
      for_each = var.regions
      content {
        location = geo.value
        rrdatas  = [google_compute_address.gateway[geo.key].address]
      }
    }
  }
}

# Agent Gateway: clients reach agents, and agents reach tools, only through governed paths.
resource "google_compute_network_attachment" "agents" {
  for_each              = var.regions
  project               = var.network.project
  name                  = "na-agents-${each.key}"
  region                = each.value
  connection_preference = "ACCEPT_MANUAL"
  subnetworks           = [google_compute_subnetwork.ai[each.key].id]
  producer_accept_lists = [var.project_id]
}

resource "google_network_services_agent_gateway" "this" {
  for_each   = { for p in setproduct(keys(var.regions), ["CLIENT_TO_AGENT", "AGENT_TO_ANYWHERE"]) : "${p[0]}/${p[1]}" => { region = p[0], path = p[1] } }
  project    = var.project_id
  name       = "agw-${lower(replace(each.value.path, "_", "-"))}-${each.value.region}"
  location   = var.regions[each.value.region]
  registries = ["//agentregistry.googleapis.com/projects/${var.project_id}/locations/${var.regions[each.value.region]}"]
  labels     = var.labels
  google_managed {
    governed_access_path = each.value.path
  }
  dynamic "network_config" {
    for_each = each.value.path == "AGENT_TO_ANYWHERE" ? [1] : []
    content {
      egress {
        network_attachment = google_compute_network_attachment.agents[each.value.region].id
      }
      dns_peering_config {
        domains        = [var.network.dns_name]
        target_network = var.network.vpc
        target_project = var.network.project
      }
    }
  }
}

# Model Armor: the template the gateway applies, and an org-wide floor for every Vertex AI call.
resource "google_model_armor_template" "default" {
  for_each    = var.regions
  project     = var.project_id
  location    = each.value
  template_id = "lz-default"
  labels      = var.labels
  filter_config {
    pi_and_jailbreak_filter_settings {
      filter_enforcement = "ENABLED"
      confidence_level   = "LOW_AND_ABOVE"
    }
    malicious_uri_filter_settings {
      filter_enforcement = "ENABLED"
    }
    sdp_settings {
      basic_config {
        filter_enforcement = "ENABLED"
      }
    }
    rai_settings {
      dynamic "rai_filters" {
        for_each = local.filters.rai
        content {
          filter_type      = rai_filters.value
          confidence_level = "MEDIUM_AND_ABOVE"
        }
      }
    }
  }
  template_metadata {
    enforcement_type         = "INSPECT_AND_BLOCK"
    log_sanitize_operations  = true
    log_template_operations  = true
    data_residency_compliant = true
    multi_language_detection {
      enable_multi_language_detection = true
    }
  }
}

resource "google_model_armor_floorsetting" "org" {
  parent                           = "organizations/${var.org_id}"
  location                         = "global"
  enable_floor_setting_enforcement = true
  integrated_services              = ["AI_PLATFORM", "GOOGLE_MCP_SERVER"]
  ai_platform_floor_setting {
    inspect_and_block    = true
    enable_cloud_logging = true
  }
  google_mcp_server_floor_setting {
    inspect_and_block    = true
    enable_cloud_logging = true
  }
  filter_config {
    pi_and_jailbreak_filter_settings {
      filter_enforcement = "ENABLED"
      confidence_level   = "MEDIUM_AND_ABOVE"
    }
    malicious_uri_filter_settings {
      filter_enforcement = "ENABLED"
    }
    rai_settings {
      dynamic "rai_filters" {
        for_each = local.filters.rai
        content {
          filter_type      = rai_filters.value
          confidence_level = "HIGH"
        }
      }
    }
  }
}
