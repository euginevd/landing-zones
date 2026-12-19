output "org_policies" {
  description = "Policy key (parent/constraint) => GR, stage and whether dry-run."
  value       = { for k, p in local.policies : k => { gr = p.gr, stage = p.stage, dry_run = p.dry } }
}

output "custom_constraints" {
  description = "Custom constraint => GR."
  value       = { for k, c in local.customs : "custom.${k}" => c.gr }
}

output "pipeline_only" {
  description = "Folders under GR-05, and who is exempt."
  value       = { folders = keys(google_iam_deny_policy.pipeline_only), exceptions = local.exceptions }
}
