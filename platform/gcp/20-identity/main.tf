# Layer 20 (docs/spec/gcp.md section 3, docs/spec/identity.md): Entra sign-in, group roles, just-in-time admin, Managed AD.

module "config" {
  source = "../../../modules/gcp/platform-config"
}

module "entra" {
  source = "../../../modules/azure/platform-config"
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
  org    = "organizations/${module.config.org_id}"
  group  = { for g in ["cld-platform-admin", "cld-sre", "cld-cloudops", "cld-security", "cld-auditors", "cld-pim-approvers"] : g => "group:${g}@${module.config.domain}" }
  domain = module.config.domain

  # Standing access: look, never change. Changes go through the pipeline (GR-05).
  standing = {
    "cld-platform-admin" = ["roles/viewer", "roles/iam.securityReviewer"]
    "cld-sre"            = ["roles/viewer", "roles/monitoring.viewer", "roles/logging.viewer"]
    "cld-cloudops"       = ["roles/browser", "roles/billing.viewer", "roles/cloudsupport.techSupportEditor"]
    "cld-security"       = ["roles/iam.securityReviewer", "roles/securitycenter.adminViewer", "roles/logging.privateLogViewer"]
    "cld-auditors"       = ["roles/iam.securityReviewer", "roles/cloudasset.viewer", "roles/orgpolicy.policyViewer"]
  }
  standing_members = merge([for g, roles in local.standing : { for r in roles : "${g}/${r}" => { group = g, role = r } }]...)

  # Just in time through Privileged Access Manager; the grant expires on its own.
  entitlements = {
    "lz-platform-admin" = { group = "cld-platform-admin", roles = ["roles/resourcemanager.organizationAdmin", "roles/owner"], duration = "3600s" }
    "lz-sre-operator"   = { group = "cld-sre", roles = ["roles/compute.instanceAdmin.v1", "roles/osconfig.patchJobExecutor"], duration = "14400s" }
    "lz-security-ir"    = { group = "cld-security", roles = ["roles/securitycenter.admin", "roles/compute.securityAdmin", "roles/iam.securityAdmin"], duration = "14400s" }
  }
}

# Sign-in through Entra ID; users and groups arrive by SCIM from Entra's Google Cloud connector.
resource "google_cloud_identity_inbound_saml_sso_profile" "entra" {
  customer     = "customers/${module.config.customer_id}"
  display_name = "Entra ID"
  idp_config {
    entity_id                  = "https://sts.windows.net/${module.entra.tenant_id}/"
    single_sign_on_service_uri = "https://login.microsoftonline.com/${module.entra.tenant_id}/saml2"
    logout_redirect_uri        = "https://login.microsoftonline.com/${module.entra.tenant_id}/saml2"
  }
}

# Break-glass super admins sit in their own OU, where only hardware security keys count as passkeys (#221).
# 2SV enforcement and "only security key" are read-only in the Policy API, so they're set in the Admin console.
resource "google_cloud_identity_policy" "break_glass_passkeys" {
  customer = "customers/${module.config.customer_id}"
  policy_query {
    org_unit = var.break_glass_org_unit
  }
  setting {
    type       = "settings/security.passkeys_restriction"
    value_json = jsonencode({ allowed_passkeys_type = "HARDWARE_SECURITY_KEYS_ONLY" })
  }
}

resource "google_organization_iam_member" "standing" {
  for_each = local.standing_members
  org_id   = module.config.org_id
  role     = each.value.role
  member   = local.group[each.value.group]
}

resource "google_privileged_access_manager_entitlement" "this" {
  for_each             = local.entitlements
  entitlement_id       = each.key
  parent               = local.org
  location             = "global"
  max_request_duration = each.value.duration
  eligible_users {
    principals = [local.group[each.value.group]]
  }
  privileged_access {
    gcp_iam_access {
      resource      = "//cloudresourcemanager.googleapis.com/${local.org}"
      resource_type = "cloudresourcemanager.googleapis.com/Organization"
      dynamic "role_bindings" {
        for_each = each.value.roles
        content {
          role = role_bindings.value
        }
      }
    }
  }
  requester_justification_config {
    unstructured {}
  }
  approval_workflow {
    manual_approvals {
      require_approver_justification = true
      steps {
        approvals_needed = 1
        approvers {
          principals = [local.group["cld-pim-approvers"]]
        }
      }
    }
  }
  additional_notification_targets {
    admin_email_recipients = ["secops@${local.domain}"]
  }
}

# Managed Microsoft AD in infra-identity, for servers that must join a domain, trusting on-premises AD.
resource "google_active_directory_domain" "this" {
  count               = var.managed_ad.enabled ? 1 : 0
  project             = module.config.project_ids.identity
  domain_name         = "gcp.${var.managed_ad.onprem_domain}"
  locations           = [module.config.regions.sydney.location, module.config.regions.melbourne.location]
  reserved_ip_range   = module.config.networks.sydney.ad
  authorized_networks = ["projects/${module.config.project_ids.network}/global/networks/vpc-hub"]
  deletion_protection = true
  labels              = module.labels.tags
}

data "google_secret_manager_secret_version" "trust" {
  count   = var.managed_ad.enabled ? 1 : 0
  project = module.config.project_ids.identity
  secret  = "ad-trust-handshake"
}

resource "google_active_directory_domain_trust" "onprem" {
  count                    = var.managed_ad.enabled ? 1 : 0
  project                  = module.config.project_ids.identity
  domain                   = google_active_directory_domain.this[0].domain_name
  target_domain_name       = var.managed_ad.onprem_domain
  target_dns_ip_addresses  = var.managed_ad.onprem_dns
  trust_direction          = "BIDIRECTIONAL"
  trust_type               = "FOREST"
  selective_authentication = true
  trust_handshake_secret   = data.google_secret_manager_secret_version.trust[0].secret_data
}
