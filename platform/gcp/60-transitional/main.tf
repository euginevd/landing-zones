# Layer 60 (docs/spec/gcp.md section 10): existing projects sit in Transitional with guardrails in dry-run, then move to their environment folder.

module "config" {
  source = "../../../modules/gcp/platform-config"
}

data "terraform_remote_state" "org" {
  backend = "gcs"
  config  = { bucket = module.config.state.bucket, prefix = "${module.config.state.prefix}/10-org" }
}

locals {
  folders      = data.terraform_remote_state.org.outputs.folders
  transitional = local.folders.transitional

  waves = [for f in fileset(var.migrations_dir, "wave-*.yaml") : yamldecode(file("${var.migrations_dir}/${f}"))]
  projects = merge([
    for w in local.waves : { for a in w.accounts : a.name => merge(a, { wave = w.wave }) } if w.cloud == "gcp"
  ]...)

  exceptions = { for f in fileset(var.exceptions_dir, "EXC-*.yaml") : trimsuffix(f, ".yaml") => yamldecode(file("${var.exceptions_dir}/${f}")) }
  today      = formatdate("YYYY-MM-DD", plantimestamp())

  # Every check a project must pass before it leaves Transitional; each failure is named.
  failures = {
    for n, a in local.projects : n => concat(
      a.readiness.iacAdoptionPct >= var.min_iac_adoption_pct ? [] : ["IaC adoption ${a.readiness.iacAdoptionPct}% is under ${var.min_iac_adoption_pct}%"],
      a.readiness.longLivedKeys == 0 ? [] : ["${a.readiness.longLivedKeys} service account keys (GR-09)"],
      a.readiness.localUsers == 0 ? [] : ["${a.readiness.localUsers} non-federated accounts"],
      a.readiness.criticalFindings == 0 ? [] : ["${a.readiness.criticalFindings} critical findings open"],
      a.readiness.logsCentral ? [] : ["logs not reaching lz-audit"],
      a.readiness.publicExposures == 0 ? [] : ["${a.readiness.publicExposures} public exposures (GR-02, GR-03)"],
      a.readiness.overlappingRanges == 0 ? [] : ["${a.readiness.overlappingRanges} ranges overlap the IP plan"],
      a.readiness.outsideApprovedRegions == 0 ? [] : ["${a.readiness.outsideApprovedRegions} resources outside approved regions (GR-01)"],
      [for e in try(a.exceptions, []) : "${e} missing from the register" if !contains(keys(local.exceptions), e)],
      [for e in try(a.exceptions, []) : "${e} expired" if contains(keys(local.exceptions), e) && try(tostring(local.exceptions[e].expires), "0000-00-00") < local.today],
    )
  }

  # Org-wide guardrails, re-stated on Transitional as dry-run so teams see violations without being blocked.
  policy_dir = "${path.module}/../../../policies/guardrails/gcp"
  catalogue  = yamldecode(file("${local.policy_dir}/org-policies.yaml")).guardrails
  customs    = yamldecode(file("${local.policy_dir}/custom-constraints.yaml")).constraints
  dry_run = merge(
    { for p in flatten([for gr, g in local.catalogue : [for p in g.policies : merge(p, { gr = gr }) if lookup(p, "scope", "org") == "org"]]) : p.constraint => {
      gr      = p.gr
      enforce = lookup(p, "enforce", null)
      allow   = [for v in lookup(p, "allow", []) : v == "CUSTOMER_ID" ? "is:${module.config.customer_id}" : v]
      deny    = lookup(p, "deny", [])
    } },
    { for k, c in local.customs : "custom.${k}" => { gr = c.gr, enforce = true, allow = [], deny = [] } }
  )
}

resource "google_org_policy_policy" "dry_run" {
  for_each = local.dry_run
  name     = "${local.transitional}/policies/${each.key}"
  parent   = local.transitional

  spec {
    reset = true
  }

  dry_run_spec {
    rules {
      enforce  = each.value.enforce == true ? "TRUE" : null
      deny_all = contains(each.value.deny, "all") ? "TRUE" : null
      dynamic "values" {
        for_each = length(each.value.allow) > 0 || (length(each.value.deny) > 0 && !contains(each.value.deny, "all")) ? [1] : []
        content {
          allowed_values = length(each.value.allow) > 0 ? each.value.allow : null
          denied_values  = contains(each.value.deny, "all") || length(each.value.deny) == 0 ? null : each.value.deny
        }
      }
    }
  }
}

# Existing projects come under code by import; only their folder is managed here.
import {
  for_each = local.projects
  to       = google_project.brownfield[each.key]
  id       = each.value.id
}

resource "google_project" "brownfield" {
  for_each            = local.projects
  project_id          = each.value.id
  name                = each.value.name
  folder_id           = each.value.status == "moved" ? local.folders[each.value.target] : local.transitional
  auto_create_network = false
  deletion_policy     = "PREVENT"
  labels              = { owner = each.value.owner, migration-wave = each.value.wave, migration-status = each.value.status }

  lifecycle {
    prevent_destroy = true
    ignore_changes  = [name, billing_account, auto_create_network]

    # Moving into an environment folder puts the project under every enforced guardrail.
    precondition {
      condition     = each.value.status != "moved" || length(local.failures[each.key]) == 0
      error_message = "${each.key} can't leave Transitional yet: ${join("; ", local.failures[each.key])}."
    }
  }
}
