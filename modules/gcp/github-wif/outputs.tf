output "provider_name" {
  description = "Full provider name for google-github-actions/auth workload_identity_provider."
  value       = google_iam_workload_identity_pool_provider.github.name
}

output "service_accounts" {
  description = "Service account ID => email and the subjects it trusts."
  value = { for k, sa in google_service_account.this : k => {
    email    = sa.email
    member   = "serviceAccount:${sa.email}"
    subjects = [for b in local.bindings : b.subject if b.sa == k]
  } }
}

output "attribute_condition" {
  description = "The pool provider's condition."
  value       = google_iam_workload_identity_pool_provider.github.attribute_condition
}
