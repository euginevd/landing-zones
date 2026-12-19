# Layer 60 (docs/spec/aws.md section 10): brownfield accounts sit in Transitional until ready, then move to Workloads.

module "tags" {
  source      = "../../../modules/shared/tags"
  app         = "landing-zone"
  owner       = "platform"
  cost_centre = "cc-1000"
  environment = "prod"
  data_class  = "internal"
  criticality = "critical"
  commit      = var.commit
}

data "terraform_remote_state" "org" {
  backend = "s3"
  config = {
    bucket       = var.state_bucket
    key          = "platform/aws/10-org.tfstate"
    region       = var.home_region
    use_lockfile = true
  }
}

locals {
  ou_ids = data.terraform_remote_state.org.outputs.ou_ids

  waves = [for f in fileset(var.migrations_dir, "wave-*.yaml") : yamldecode(file("${var.migrations_dir}/${f}"))]
  accounts = merge([
    for w in local.waves : { for a in w.accounts : a.name => merge(a, { wave = w.wave }) } if w.cloud == "aws"
  ]...)

  exceptions = { for f in fileset(var.exceptions_dir, "EXC-*.yaml") : trimsuffix(f, ".yaml") => yamldecode(file("${var.exceptions_dir}/${f}")) }
  today      = formatdate("YYYY-MM-DD", plantimestamp())

  # Every check an account must pass before it leaves Transitional; each failure is named.
  failures = {
    for n, a in local.accounts : n => concat(
      a.readiness.iacAdoptionPct >= var.min_iac_adoption_pct ? [] : ["IaC adoption ${a.readiness.iacAdoptionPct}% is under ${var.min_iac_adoption_pct}%"],
      a.readiness.longLivedKeys == 0 ? [] : ["${a.readiness.longLivedKeys} long-lived access keys (GR-09)"],
      a.readiness.localUsers == 0 ? [] : ["${a.readiness.localUsers} local IAM users"],
      a.readiness.criticalFindings == 0 ? [] : ["${a.readiness.criticalFindings} critical findings open"],
      a.readiness.logsCentral ? [] : ["logs not reaching sec-log-archive"],
      a.readiness.publicExposures == 0 ? [] : ["${a.readiness.publicExposures} public exposures (GR-02, GR-03)"],
      a.readiness.overlappingRanges == 0 ? [] : ["${a.readiness.overlappingRanges} ranges overlap the IP plan"],
      a.readiness.outsideApprovedRegions == 0 ? [] : ["${a.readiness.outsideApprovedRegions} resources outside approved regions (GR-01)"],
      [for e in try(a.exceptions, []) : "${e} missing from the register" if !contains(keys(local.exceptions), e)],
      [for e in try(a.exceptions, []) : "${e} expired" if contains(keys(local.exceptions), e) && try(tostring(local.exceptions[e].expires), "0000-00-00") < local.today],
    )
  }
}

# Accounts that have accepted the organisation invitation come under code by import.
import {
  for_each = local.accounts
  to       = aws_organizations_account.brownfield[each.key]
  id       = each.value.id
}

resource "aws_organizations_account" "brownfield" {
  for_each  = local.accounts
  name      = each.value.name
  email     = each.value.email
  parent_id = each.value.status == "moved" ? local.ou_ids[each.value.target] : local.ou_ids["transitional"]
  tags      = { owner = each.value.owner, migration-wave = each.value.wave, migration-status = each.value.status }

  lifecycle {
    prevent_destroy = true
    ignore_changes  = [name, email, role_name, iam_user_access_to_billing]

    # Moving into Workloads enrols the account in Control Tower and puts it under every preventive guardrail.
    precondition {
      condition     = each.value.status != "moved" || length(local.failures[each.key]) == 0
      error_message = "${each.key} can't leave Transitional yet: ${join("; ", local.failures[each.key])}."
    }
  }
}
