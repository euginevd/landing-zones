# Layer 60 (docs/spec/azure.md section 10): existing subscriptions sit in Transitional with policies in DoNotEnforce, then move to Corp or Online.

module "config" {
  source = "../../../modules/azure/platform-config"
}

data "terraform_remote_state" "security" {
  backend = "azurerm"
  config  = merge(module.config.state, { key = "${module.config.state_key}/40-security.tfstate" })
}

locals {
  mg_id        = { for k, v in module.config.management_groups : k => "/providers/Microsoft.Management/managementGroups/${v}" }
  transitional = local.mg_id.transitional
  sets         = data.terraform_remote_state.security.outputs.guardrail_set_ids

  waves = [for f in fileset(var.migrations_dir, "wave-*.yaml") : yamldecode(file("${var.migrations_dir}/${f}"))]
  subscriptions = merge([
    for w in local.waves : { for a in w.accounts : a.name => merge(a, { wave = w.wave }) } if w.cloud == "azure"
  ]...)

  exceptions = { for f in fileset(var.exceptions_dir, "EXC-*.yaml") : trimsuffix(f, ".yaml") => yamldecode(file("${var.exceptions_dir}/${f}")) }
  today      = formatdate("YYYY-MM-DD", plantimestamp())

  # Every check a subscription must pass before it leaves Transitional; each failure is named.
  failures = {
    for n, a in local.subscriptions : n => concat(
      a.readiness.iacAdoptionPct >= var.min_iac_adoption_pct ? [] : ["IaC adoption ${a.readiness.iacAdoptionPct}% is under ${var.min_iac_adoption_pct}%"],
      a.readiness.longLivedKeys == 0 ? [] : ["${a.readiness.longLivedKeys} client secrets or keys (GR-09)"],
      a.readiness.localUsers == 0 ? [] : ["${a.readiness.localUsers} local accounts"],
      a.readiness.criticalFindings == 0 ? [] : ["${a.readiness.criticalFindings} critical findings open"],
      a.readiness.logsCentral ? [] : ["logs not reaching the central workspaces"],
      a.readiness.publicExposures == 0 ? [] : ["${a.readiness.publicExposures} public exposures (GR-02, GR-03)"],
      a.readiness.overlappingRanges == 0 ? [] : ["${a.readiness.overlappingRanges} ranges overlap the IP plan"],
      a.readiness.outsideApprovedRegions == 0 ? [] : ["${a.readiness.outsideApprovedRegions} resources outside approved regions (GR-01)"],
      [for e in try(a.exceptions, []) : "${e} missing from the register" if !contains(keys(local.exceptions), e)],
      [for e in try(a.exceptions, []) : "${e} expired" if contains(keys(local.exceptions), e) && try(tostring(local.exceptions[e].expires), "0000-00-00") < local.today],
    )
  }
}

# The group's guardrails watch Transitional without blocking, so teams see what to fix.
resource "azurerm_management_group_policy_assignment" "audit" {
  for_each             = { for gr, s in local.sets : gr => s if s.stage == "live" && s.scope == "root" }
  name                 = "tr-${lower(each.key)}"
  display_name         = "${each.key} (Transitional, DoNotEnforce)"
  management_group_id  = local.transitional
  policy_definition_id = each.value.id
  enforce              = false
  metadata             = jsonencode({ grId = each.key, stage = "transitional" })
}

# Landing zone guardrails (Corp's GR-02) are audited here too, so a move to Corp brings no surprises.
resource "azurerm_management_group_policy_assignment" "audit_landing_zone" {
  for_each             = { for gr, s in local.sets : gr => s if s.stage == "live" && contains(["corp", "landing_zones"], s.scope) }
  name                 = "tr-lz-${lower(each.key)}"
  display_name         = "${each.key} (Transitional, DoNotEnforce)"
  management_group_id  = local.transitional
  policy_definition_id = each.value.id
  enforce              = false
  metadata             = jsonencode({ grId = each.key, stage = "transitional" })
}

resource "azurerm_management_group_subscription_association" "brownfield" {
  for_each            = local.subscriptions
  management_group_id = each.value.status == "moved" ? local.mg_id[each.value.target] : local.transitional
  subscription_id     = "/subscriptions/${each.value.id}"

  lifecycle {
    # Moving into Corp or Online puts the subscription under every enforced guardrail.
    precondition {
      condition     = each.value.status != "moved" || length(local.failures[each.key]) == 0
      error_message = "${each.key} can't leave Transitional yet: ${join("; ", local.failures[each.key])}."
    }
  }
}
