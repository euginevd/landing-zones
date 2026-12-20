# Guardrails from policies/guardrails/gcp, one Organization Policy per constraint, staged through Policy Staging.

locals {
  policy_dir = "${path.module}/../../../policies/guardrails/gcp"
  catalogue  = yamldecode(file("${local.policy_dir}/org-policies.yaml")).guardrails
  customs    = yamldecode(file("${local.policy_dir}/custom-constraints.yaml")).constraints

  # Parent by stage: dry-run then enforced on Policy Staging; live-audit adds a dry run at the live scope; live enforces there.
  entries = flatten([for gr, g in local.catalogue : [for p in g.policies : {
    gr         = gr
    title      = g.title
    constraint = p.constraint
    stage      = lookup(var.guardrail_stages, gr, "live")
    live_scope = lookup(p, "scope", "org")
    enforce    = lookup(p, "enforce", null)
    allow      = [for v in lookup(p, "allow", []) : v == "CUSTOMER_ID" ? "is:${module.config.customer_id}" : v]
    deny       = lookup(p, "deny", [])
  }]])
  policies = merge(
    { for e in local.entries : "${e.stage == "live" ? e.live_scope : "policy_staging"}/${e.constraint}" => merge(e, {
      parent = e.stage == "live" ? (e.live_scope == "org" ? local.org : local.folders[e.live_scope]) : local.folders.policy_staging
      dry    = e.stage == "canary-audit"
    }) },
    { for e in local.entries : "${e.live_scope}/${e.constraint}" => merge(e, {
      parent = e.live_scope == "org" ? local.org : local.folders[e.live_scope]
      dry    = true
    }) if e.stage == "live-audit" },
  )
}

resource "google_org_policy_custom_constraint" "this" {
  for_each       = local.customs
  name           = "${local.org}/customConstraints/custom.${each.key}"
  parent         = local.org
  display_name   = each.value.display_name
  description    = "${each.value.gr}: see docs/standards/guardrails.md"
  resource_types = each.value.resource_types
  method_types   = each.value.method_types
  condition      = each.value.condition
  action_type    = each.value.action_type
}

resource "google_org_policy_policy" "guardrail" {
  for_each = local.policies
  name     = "${each.value.parent}/policies/${each.value.constraint}"
  parent   = each.value.parent

  dynamic "spec" {
    for_each = each.value.dry ? [] : [1]
    content {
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

  dynamic "dry_run_spec" {
    for_each = each.value.dry ? [1] : []
    content {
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

  depends_on = [google_org_policy_custom_constraint.this]
}

# GR-07 app-code check, off until var.enforce_app_code_tag is switched on (decision 0060).
resource "google_org_policy_policy" "app_code" {
  count  = var.enforce_app_code_tag ? 1 : 0
  name   = "${local.org}/policies/custom.lzBucketAppCodeLabel"
  parent = local.org

  spec {
    rules {
      enforce = "TRUE"
    }
  }

  depends_on = [google_org_policy_custom_constraint.this]
}
