# Hierarchical firewall at the org that team rules can't override, and inspection by Cloud NGFW or Palo Alto.

resource "google_network_security_security_profile" "this" {
  name        = "lz-${var.firewall.type}"
  parent      = local.org
  location    = "global"
  type        = var.firewall.type == "ngfw" ? "THREAT_PREVENTION" : "CUSTOM_INTERCEPT"
  description = var.firewall.type == "ngfw" ? "Cloud NGFW Enterprise threat prevention, blocking medium and above" : "Palo Alto VM-Series through Network Security Integration"
  dynamic "threat_prevention_profile" {
    for_each = var.firewall.type == "ngfw" ? [1] : []
    content {
      dynamic "severity_overrides" {
        for_each = ["CRITICAL", "HIGH", "MEDIUM"]
        content {
          severity = severity_overrides.value
          action   = "DENY"
        }
      }
    }
  }
  dynamic "custom_intercept_profile" {
    for_each = var.firewall.type == "paloalto" ? [1] : []
    content {
      intercept_endpoint_group = var.firewall.intercept_endpoint_group
    }
  }
  labels = var.labels
}

resource "google_network_security_security_profile_group" "this" {
  name                      = "lz-inspect"
  parent                    = local.org
  location                  = "global"
  description               = "Applied to internet and cross-environment traffic"
  threat_prevention_profile = var.firewall.type == "ngfw" ? google_network_security_security_profile.this.id : null
  custom_intercept_profile  = var.firewall.type == "paloalto" ? google_network_security_security_profile.this.id : null
  labels                    = var.labels
}

resource "google_compute_firewall_policy" "org" {
  parent      = local.org
  short_name  = "lz-org"
  description = "Group-wide rules; team rules can't override them"
}

resource "google_compute_firewall_policy_association" "org" {
  name              = "lz-org"
  attachment_target = local.org
  firewall_policy   = google_compute_firewall_policy.org.id
}

locals {
  org_rules = {
    iap              = { priority = 1000, direction = "INGRESS", action = "goto_next", src = local.google_ranges.iap, dst = null, proto = "tcp", ports = ["22", "3389"], desc = "IAP for admin access, decided lower down" }
    hc               = { priority = 1010, direction = "INGRESS", action = "goto_next", src = local.google_ranges.health_check, dst = null, proto = "tcp", ports = null, desc = "Google health checks and load balancers" }
    risky            = { priority = 1100, direction = "INGRESS", action = "deny", src = ["0.0.0.0/0"], dst = null, proto = "tcp", ports = ["22", "23", "135-139", "445", "1433", "3306", "3389", "5432", "5985-5986"], desc = "High-risk ports from anywhere else" }
    prod_from_lower  = { priority = 2000, direction = "INGRESS", action = "deny", src = concat(local.ranges_of.nonprod, local.ranges_of.dev), dst = local.ranges_of.prod, proto = "all", ports = null, desc = "Nonprod and dev never reach prod" }
    lower_from_prod  = { priority = 2010, direction = "INGRESS", action = "deny", src = local.ranges_of.prod, dst = concat(local.ranges_of.nonprod, local.ranges_of.dev), proto = "all", ports = null, desc = "Prod never reaches nonprod and dev" }
    inspect_internet = { priority = 3000, direction = "EGRESS", action = "apply_security_profile_group", src = null, dst = ["0.0.0.0/0"], proto = "all", ports = null, desc = "Inspect all egress, internet and cross-environment" }
  }
}

resource "google_compute_firewall_policy_rule" "org" {
  for_each               = local.org_rules
  firewall_policy        = google_compute_firewall_policy.org.id
  priority               = each.value.priority
  direction              = each.value.direction
  action                 = each.value.action
  description            = each.value.desc
  enable_logging         = each.value.action != "goto_next"
  security_profile_group = each.value.action == "apply_security_profile_group" ? "//networksecurity.googleapis.com/${google_network_security_security_profile_group.this.id}" : null
  match {
    src_ip_ranges  = each.value.src
    dest_ip_ranges = each.value.dst
    layer4_configs {
      ip_protocol = each.value.proto
      ports       = each.value.ports
    }
  }
}

# Sandbox has no route to the corporate network or the other clouds.
resource "google_compute_firewall_policy" "sandbox" {
  parent      = var.sandbox_folder
  short_name  = "lz-sandbox"
  description = "Sandbox: internet only"
}

resource "google_compute_firewall_policy_association" "sandbox" {
  name              = "lz-sandbox"
  attachment_target = var.sandbox_folder
  firewall_policy   = google_compute_firewall_policy.sandbox.id
}

resource "google_compute_firewall_policy_rule" "sandbox" {
  firewall_policy = google_compute_firewall_policy.sandbox.id
  priority        = 500
  direction       = "EGRESS"
  action          = "deny"
  description     = "No private destinations"
  enable_logging  = true
  match {
    dest_ip_ranges = ["10.0.0.0/8", "172.16.0.0/12", "192.168.0.0/16"]
    layer4_configs {
      ip_protocol = "all"
    }
  }
}
