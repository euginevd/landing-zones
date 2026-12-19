# GR-05: an IAM deny policy on every folder but Sandbox, so only the pipeline and break-glass change resources.

locals {
  denied     = yamldecode(file("${local.policy_dir}/deny-pipeline-only.yaml")).permissions
  deny_scope = { for k, f in local.folders : k => f if k != "sandbox" }
  exceptions = concat(
    ["principal://iam.googleapis.com/projects/-/serviceAccounts/${local.deploy_sa}"],
    ["principalSet://goog/group/${var.pipeline_group}"],
    [for a in local.break_glass : "principal://goog/subject/${a}"],
  )
}

resource "google_iam_deny_policy" "pipeline_only" {
  for_each     = local.deny_scope
  parent       = urlencode("cloudresourcemanager.googleapis.com/${each.value}")
  name         = "gr-05-pipeline-only"
  display_name = "GR-05 Only the pipeline writes"
  rules {
    description = "GR-05: people can look; deploy service accounts and break-glass change resources"
    deny_rule {
      denied_principals    = ["principalSet://goog/public:all"]
      exception_principals = local.exceptions
      denied_permissions   = local.denied
    }
  }
}
