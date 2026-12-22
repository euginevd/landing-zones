# Central ingress (docs/spec/gcp.md section 7): a global external Application Load Balancer with Cloud Armor,
# reaching team services through Private Service Connect.

locals {
  # OWASP preconfigured rules at sensitivity 1, from the current stable set.
  waf = {
    sqli    = "sqli-v33-stable", xss = "xss-v33-stable", lfi = "lfi-v33-stable", rfi = "rfi-v33-stable", rce = "rce-v33-stable",
    method  = "methodenforcement-v33-stable", scanner = "scannerdetection-v33-stable", protocol = "protocolattack-v33-stable",
    session = "sessionfixation-v33-stable", cve = "cve-canary"
  }
  hosts = flatten([for a, v in var.apps : v.hostnames])
}

resource "google_compute_security_policy" "edge" {
  project     = var.project_id
  name        = "ca-lz-edge"
  description = "Cloud Armor on every public endpoint"
  type        = "CLOUD_ARMOR"

  adaptive_protection_config {
    layer_7_ddos_defense_config {
      enable          = true
      rule_visibility = "STANDARD"
    }
  }
  advanced_options_config {
    json_parsing = "STANDARD"
    log_level    = "VERBOSE"
  }

  dynamic "rule" {
    for_each = { for i, k in keys(local.waf) : k => { priority = 1000 + i, rule = local.waf[k] } }
    content {
      action      = "deny(403)"
      priority    = rule.value.priority
      description = "WAF ${rule.value.rule}"
      match {
        expr {
          expression = "evaluatePreconfiguredWaf('${rule.value.rule}', {'sensitivity': 1})"
        }
      }
    }
  }

  rule {
    action      = "throttle"
    priority    = 2000
    description = "Rate limit per client IP"
    match {
      versioned_expr = "SRC_IPS_V1"
      config {
        src_ip_ranges = ["*"]
      }
    }
    rate_limit_options {
      conform_action = "allow"
      exceed_action  = "deny(429)"
      enforce_on_key = "IP"
      rate_limit_threshold {
        count        = 1000
        interval_sec = 60
      }
    }
  }

  rule {
    action      = "allow"
    priority    = 2147483647
    description = "Default allow after WAF and rate limits"
    match {
      versioned_expr = "SRC_IPS_V1"
      config {
        src_ip_ranges = ["*"]
      }
    }
  }
}

resource "google_compute_ssl_policy" "modern" {
  project         = var.project_id
  name            = "ssl-lz-modern"
  profile         = "MODERN"
  min_tls_version = "TLS_1_2"
}

resource "google_compute_global_address" "edge" {
  project = var.project_id
  name    = "ip-lz-edge"
  labels  = var.labels
}

resource "google_compute_region_network_endpoint_group" "app" {
  for_each              = var.apps
  project               = var.project_id
  name                  = "neg-${each.key}"
  region                = each.value.region
  network_endpoint_type = "PRIVATE_SERVICE_CONNECT"
  psc_target_service    = each.value.service_attachment
  network               = var.hub_network
  subnetwork            = var.hub_subnets[each.value.region]
}

resource "google_compute_backend_service" "app" {
  for_each              = var.apps
  project               = var.project_id
  name                  = "bes-${each.key}"
  protocol              = "HTTPS"
  load_balancing_scheme = "EXTERNAL_MANAGED"
  security_policy       = google_compute_security_policy.edge.id
  log_config {
    enable      = true
    sample_rate = 1
  }
  backend {
    group = google_compute_region_network_endpoint_group.app[each.key].id
  }
}

resource "google_compute_url_map" "edge" {
  project     = var.project_id
  name        = "um-lz-edge"
  description = "Hostname to app; anything else gets a 404"
  default_custom_error_response_policy {
    error_response_rule {
      match_response_codes = ["4xx"]
    }
  }
  default_url_redirect {
    host_redirect          = "www.reef.example.com"
    https_redirect         = true
    redirect_response_code = "FOUND"
    strip_query            = true
  }
  dynamic "host_rule" {
    for_each = var.apps
    content {
      hosts        = host_rule.value.hostnames
      path_matcher = host_rule.key
    }
  }
  dynamic "path_matcher" {
    for_each = var.apps
    content {
      name            = path_matcher.key
      default_service = google_compute_backend_service.app[path_matcher.key].id
    }
  }
}

resource "google_compute_managed_ssl_certificate" "edge" {
  count   = length(local.hosts) > 0 ? 1 : 0
  project = var.project_id
  name    = "cert-lz-edge"
  managed {
    domains = local.hosts
  }
}

resource "google_compute_target_https_proxy" "edge" {
  count            = length(local.hosts) > 0 ? 1 : 0
  project          = var.project_id
  name             = "thp-lz-edge"
  url_map          = google_compute_url_map.edge.id
  ssl_certificates = [google_compute_managed_ssl_certificate.edge[0].id]
  ssl_policy       = google_compute_ssl_policy.modern.id
}

resource "google_compute_global_forwarding_rule" "https" {
  count                 = length(local.hosts) > 0 ? 1 : 0
  project               = var.project_id
  name                  = "fr-lz-edge-https"
  ip_address            = google_compute_global_address.edge.id
  port_range            = "443"
  target                = google_compute_target_https_proxy.edge[0].id
  load_balancing_scheme = "EXTERNAL_MANAGED"
  labels                = var.labels
}

# Detective: any external backend service without Cloud Armor is a high finding in SCC, and goes to Sentinel.
resource "google_scc_management_organization_security_health_analytics_custom_module" "no_armor" {
  organization     = var.org_id
  location         = "global"
  display_name     = "lz_backend_without_cloud_armor"
  enablement_state = "ENABLED"
  custom_config {
    description    = "External Application Load Balancer backend without a Cloud Armor policy"
    recommendation = "Route the app through the central load balancer, or attach Cloud Armor (docs/spec/gcp.md section 7)."
    severity       = "HIGH"
    predicate {
      expression = "resource.loadBalancingScheme in ['EXTERNAL', 'EXTERNAL_MANAGED'] && !has(resource.securityPolicy)"
    }
    resource_selector {
      resource_types = ["compute.googleapis.com/BackendService"]
    }
  }
}
