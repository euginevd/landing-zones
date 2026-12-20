# Project vending (docs/spec/gcp.md section 9) on Google's project factory module.

locals {
  # One entry per mailbox; a mailbox that fills several roles gets all their categories.
  essential_contacts = { for email, cats in {
    for c in concat([
      { email = var.contacts.security, cats = ["SECURITY", "LEGAL"] },
      { email = var.contacts.operations, cats = ["TECHNICAL", "TECHNICAL_INCIDENTS", "SUSPENSION"] },
      ], [for e in distinct(concat([var.contacts.billing], var.budget.contacts)) : { email = e, cats = ["BILLING"] }]
    ) : c.email => c.cats...
  } : email => sort(distinct(flatten(cats))) }
  decommissioning = var.decommission != null
  delete_after    = local.decommissioning ? timeadd("${var.decommission}T00:00:00Z", "${var.hold_days * 24}h") : null
  delete_now      = local.decommissioning ? timecmp(plantimestamp(), local.delete_after) >= 0 : false
  attached        = var.network != null && !local.decommissioning
  project_id      = "${var.prefix}-${var.name}"
  subject         = "repo:${var.github.owner}/${var.github.repository}:environment:${var.github.environment}"
  # The deploy SA can manage the project but grant only approved roles, never owner or IAM admin.
  grant_condition = "api.getAttribute('iam.googleapis.com/modifiedGrantsByRole', []).hasOnly([${join(", ", [for r in var.grantable_roles : "'${r}'"])}])"
  deploy_roles = local.decommissioning ? {} : {
    "roles/editor"                          = null
    "roles/resourcemanager.projectIamAdmin" = local.grant_condition
  }
}

# The team's subnet, allocated from its environment's reserved range in the region.
resource "google_network_connectivity_internal_range" "team" {
  count             = var.network == null || local.delete_now ? 0 : 1
  project           = var.network.host_project
  name              = "ir-${var.name}-${var.network.region}"
  network           = var.network.vpc
  usage             = "FOR_VPC"
  peering           = "FOR_SELF"
  prefix_length     = var.network.prefix_length
  target_cidr_range = [var.network.parent_range]
  description       = "Vended to ${var.name}"
  labels            = var.labels
}

resource "google_compute_subnetwork" "team" {
  count                    = var.network == null || local.delete_now ? 0 : 1
  project                  = var.network.host_project
  name                     = "snet-${var.name}"
  region                   = var.network.region
  network                  = var.network.vpc
  reserved_internal_range  = "networkconnectivity.googleapis.com/${google_network_connectivity_internal_range.team[0].id}"
  private_ip_google_access = true
  log_config {
    aggregation_interval = "INTERVAL_5_SEC"
    flow_sampling        = 0.5
    metadata             = "INCLUDE_ALL_METADATA"
  }
}

module "project" {
  count   = local.delete_now ? 0 : 1
  source  = "terraform-google-modules/project-factory/google"
  version = "18.4.0"

  name                        = var.name
  project_id                  = local.project_id
  random_project_id           = false
  org_id                      = var.org_id
  folder_id                   = trimprefix(local.decommissioning ? var.folders.decommissioned : var.folders.environment, "folders/")
  billing_account             = var.billing_account
  svpc_host_project_id        = local.attached ? var.network.host_project : ""
  shared_vpc_subnets          = local.attached ? [google_compute_subnetwork.team[0].id] : []
  grant_network_role          = local.attached
  activate_apis               = var.apis
  labels                      = var.labels
  auto_create_network         = false
  default_service_account     = "disable"
  create_project_sa           = false
  lien                        = !local.decommissioning
  deletion_policy             = "DELETE"
  budget_amount               = var.budget.amount
  budget_alert_spent_percents = [0.8, 1.0]
  budget_alert_spend_basis    = "CURRENT_SPEND"
  essential_contacts          = local.essential_contacts
  language_tag                = "en-AU"
}

# VM Manager: patch state and OS inventory for every server in the project.
resource "google_compute_project_metadata_item" "osconfig" {
  for_each = local.delete_now ? {} : { enable-osconfig = "TRUE", enable-guest-attributes = "TRUE" }
  project  = module.project[0].project_id
  key      = each.key
  value    = each.value
}

resource "google_service_account" "deploy" {
  count        = local.delete_now ? 0 : 1
  project      = module.project[0].project_id
  account_id   = "sa-deploy"
  display_name = "Deploys from ${var.github.owner}/${var.github.repository} (${var.github.environment})"
}

resource "google_service_account_iam_member" "wif" {
  count              = local.decommissioning ? 0 : 1
  service_account_id = google_service_account.deploy[0].name
  role               = "roles/iam.workloadIdentityUser"
  member             = "principal://iam.googleapis.com/${var.github.pool}/subject/${local.subject}"
}

resource "google_project_iam_member" "deploy" {
  for_each = local.deploy_roles
  project  = module.project[0].project_id
  role     = each.key
  member   = "serviceAccount:${google_service_account.deploy[0].email}"
  dynamic "condition" {
    for_each = each.value == null ? [] : [each.value]
    content {
      title      = "approved-grants-only"
      expression = condition.value
    }
  }
}

resource "google_project_iam_member" "team" {
  count   = local.decommissioning ? 0 : 1
  project = module.project[0].project_id
  role    = "roles/viewer"
  member  = "group:${var.team_group}"
}

data "google_cloud_identity_group_lookup" "pipelines" {
  group_key {
    id = var.pipeline_group
  }
}

resource "google_cloud_identity_group_membership" "pipelines" {
  count = local.decommissioning ? 0 : 1
  group = data.google_cloud_identity_group_lookup.pipelines.name
  preferred_member_key {
    id = google_service_account.deploy[0].email
  }
  roles {
    name = "MEMBER"
  }
}
