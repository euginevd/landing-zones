# Readiness between DR tests (docs/standards/resilience.md): a failed scheduled backup of a critical or important
# workload misses its tier's recovery point, so it raises an alert. Plans per tier come from modules/gcp/backup.

locals {
  severity = { "tier-critical" = "CRITICAL", "tier-important" = "ERROR" }
  enabled  = contains(keys(local.severity), var.tier)
  # Backup and DR job log for vaulted backups (docs.cloud.google.com/backup-disaster-recovery, vault job logs).
  failed_backups = join(" AND ", [
    "logName=\"projects/${var.project_id}/logs/backupdr.googleapis.com%2Fbdr_backup_restore_jobs\"",
    "jsonPayload.jobCategory=\"SCHEDULED_BACKUP\"",
    "jsonPayload.jobStatus=\"FAILED\"",
  ])
}

resource "google_monitoring_alert_policy" "failed_backup" {
  count                 = local.enabled ? 1 : 0
  project               = var.project_id
  display_name          = "lz readiness ${var.name}: scheduled backup failed"
  combiner              = "OR"
  severity              = local.severity[var.tier]
  notification_channels = var.notification_channels
  user_labels           = merge(var.labels, { tier = var.tier })
  conditions {
    display_name = "Scheduled backup failed"
    condition_matched_log {
      filter = local.failed_backups
    }
  }
  alert_strategy {
    auto_close = "86400s"
    notification_rate_limit {
      period = "3600s"
    }
  }
  documentation {
    subject   = "${var.tier} backup failed for ${var.name}"
    content   = "A scheduled Backup and DR job failed, so the workload may miss its tier's RPO. Rerun the backup and check docs/runbooks/dr-test.md prerequisites."
    mime_type = "text/markdown"
  }
}
