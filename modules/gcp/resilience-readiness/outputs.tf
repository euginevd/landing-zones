output "enabled" {
  description = "True when the tier is checked: critical and important."
  value       = local.enabled
}

output "failed_backup_alert" {
  description = "Alert on failed scheduled backups: severity, log filter and channels (null for lower tiers)."
  value = local.enabled ? {
    severity = google_monitoring_alert_policy.failed_backup[0].severity
    filter   = one(one(google_monitoring_alert_policy.failed_backup[0].conditions).condition_matched_log).filter
    channels = google_monitoring_alert_policy.failed_backup[0].notification_channels
  } : null
}
