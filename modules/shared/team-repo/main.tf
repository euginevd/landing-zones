# The team's workload repo, created from templates/team-repo, and one GitHub environment per tenant folder.

locals {
  template_dir = coalesce(var.template_dir, "${path.module}/../../../templates/team-repo")
  # Shared files, plus the cloud's own infra and workflow from clouds/<cloud>/.
  sources = merge(
    { for f in fileset(local.template_dir, "**") : f => f if !startswith(f, "clouds/") && f != "TEMPLATE.md" && !strcontains(f, ".terraform") },
    { for f in fileset("${local.template_dir}/clouds/${var.cloud}", "**") : f => "clouds/${var.cloud}/${f}" if !strcontains(f, ".terraform") }
  )
  files = var.create ? {
    for dest, src in local.sources :
    trimsuffix(dest, ".tftpl") => endswith(src, ".tftpl") ? templatefile("${local.template_dir}/${src}", var.template_values) : file("${local.template_dir}/${src}")
  } : {}
  repo = var.create ? github_repository.this[0].name : var.name
}

resource "github_repository" "this" {
  count                  = var.create ? 1 : 0
  name                   = var.name
  description            = "${lookup(var.template_values, "app_name", var.name)} (${var.name}), vended by landing-zones"
  visibility             = "private"
  auto_init              = true
  has_issues             = true
  has_wiki               = false
  has_projects           = false
  allow_merge_commit     = false
  allow_rebase_merge     = false
  allow_squash_merge     = true
  delete_branch_on_merge = true
  archive_on_destroy     = true

  security_and_analysis {
    secret_scanning {
      status = "enabled"
    }
    secret_scanning_push_protection {
      status = "enabled"
    }
  }
}

resource "github_repository_vulnerability_alerts" "this" {
  count      = var.create ? 1 : 0
  repository = github_repository.this[0].name
  enabled    = true
}

resource "github_repository_file" "this" {
  for_each            = local.files
  repository          = local.repo
  branch              = "main"
  file                = each.key
  content             = each.value
  commit_message      = "Vend starter file ${each.key}"
  overwrite_on_create = true

  lifecycle {
    ignore_changes = [content]
  }
}

resource "github_team_repository" "this" {
  count      = var.create ? 1 : 0
  team_id    = var.team_slug
  repository = local.repo
  permission = "push"
}

resource "github_repository_ruleset" "main" {
  count       = var.create ? 1 : 0
  name        = "main"
  repository  = local.repo
  target      = "branch"
  enforcement = "active"

  conditions {
    ref_name {
      include = ["~DEFAULT_BRANCH"]
      exclude = []
    }
  }

  rules {
    deletion         = true
    non_fast_forward = true
    pull_request {
      required_approving_review_count = 1
      dismiss_stale_reviews_on_push   = true
      require_last_push_approval      = true
    }
  }
}

resource "github_repository_environment" "this" {
  repository          = local.repo
  environment         = var.environment
  prevent_self_review = var.environment == "prod"
  can_admins_bypass   = false

  dynamic "reviewers" {
    for_each = var.environment == "prod" && length(var.prod_reviewer_team_ids) > 0 ? [1] : []
    content {
      teams = var.prod_reviewer_team_ids
    }
  }

  deployment_branch_policy {
    protected_branches     = false
    custom_branch_policies = true
  }
}

# Named, because "protected branches" is documented for classic branch protection and main uses a ruleset.
resource "github_repository_environment_deployment_policy" "main" {
  repository     = local.repo
  environment    = github_repository_environment.this.environment
  branch_pattern = "main"
}

resource "github_actions_environment_variable" "this" {
  for_each      = var.variables
  repository    = local.repo
  environment   = github_repository_environment.this.environment
  variable_name = each.key
  value         = each.value
}
