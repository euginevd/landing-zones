# Workload Identity Federation for GitHub Actions, and service accounts that trust exact subjects only. No keys.

resource "google_iam_workload_identity_pool" "this" {
  project                   = var.project_id
  workload_identity_pool_id = var.pool_id
  display_name              = "GitHub Actions"
  description               = "GitHub OIDC for the group's repos"
}

resource "google_iam_workload_identity_pool_provider" "github" {
  project                            = var.project_id
  workload_identity_pool_id          = google_iam_workload_identity_pool.this.workload_identity_pool_id
  workload_identity_pool_provider_id = "github"
  display_name                       = "GitHub"
  attribute_mapping = {
    "google.subject"             = "assertion.sub"
    "attribute.repository"       = "assertion.repository"
    "attribute.repository_owner" = "assertion.repository_owner"
  }
  # Only the group's GitHub owners can exchange tokens at all; service accounts then trust exact subjects.
  attribute_condition = "assertion.repository_owner in [${join(", ", [for o in var.github_owners : "'${o}'"])}]"
  oidc {
    issuer_uri = "https://token.actions.githubusercontent.com"
  }
}

resource "google_service_account" "this" {
  for_each     = var.service_accounts
  project      = var.project_id
  account_id   = each.key
  display_name = each.value.description
}

locals {
  bindings = merge([for sa, v in var.service_accounts : {
    for s in v.subjects : "${sa}/${s}" => { sa = sa, subject = "repo:${v.repository}:${s}" }
  }]...)
}

resource "google_service_account_iam_member" "wif" {
  for_each           = local.bindings
  service_account_id = google_service_account.this[each.value.sa].name
  role               = "roles/iam.workloadIdentityUser"
  member             = "principal://iam.googleapis.com/${google_iam_workload_identity_pool.this.name}/subject/${each.value.subject}"
}
