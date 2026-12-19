output "audit_bucket" {
  description = "Locked audit log bucket."
  value = {
    id        = google_logging_project_bucket_config.audit.id
    retention = google_logging_project_bucket_config.audit.retention_days
    locked    = google_logging_project_bucket_config.audit.locked
  }
}

output "sinks" {
  description = "Org sinks: destination and whether they include every project."
  value       = { for k, s in { audit = google_logging_organization_sink.audit, sentinel = google_logging_organization_sink.sentinel } : k => { destination = s.destination, children = s.include_children } }
}

output "sentinel" {
  description = "What Sentinel's GCP connector reads."
  value = {
    subscriptions   = { for k, s in google_pubsub_subscription.sentinel : k => s.name }
    service_account = google_service_account.sentinel.email
    pool_provider   = google_iam_workload_identity_pool_provider.sentinel.name
  }
}

output "data_access_services" {
  description = "Services with Data Access audit logs on."
  value       = keys(google_organization_iam_audit_config.data_access)
}

output "protected_permissions" {
  description = "Logging permissions denied to everyone but the deploy SA."
  value       = google_iam_deny_policy.logging.rules[0].deny_rule[0].denied_permissions
}
