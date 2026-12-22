mock_provider "google" {
  source = "../../../tests/modules/mocks/google"
}

variables {
  project_id = "reef-frda-prod"
  name       = "frda-prod"
  tier       = "tier-critical"
}

run "critical_failed_backup_alerts" {
  command = apply
  assert {
    condition     = output.failed_backup_alert.severity == "CRITICAL"
    error_message = "A failed backup of a critical workload is a critical alert."
  }
  assert {
    condition = (strcontains(output.failed_backup_alert.filter, "projects/reef-frda-prod/logs/backupdr.googleapis.com%2Fbdr_backup_restore_jobs")
      && strcontains(output.failed_backup_alert.filter, "jsonPayload.jobStatus=\"FAILED\"")
    && strcontains(output.failed_backup_alert.filter, "jsonPayload.jobCategory=\"SCHEDULED_BACKUP\""))
    error_message = "The alert matches failed scheduled backup jobs from the workload's own vault log."
  }
}

run "important_failed_backup_alerts" {
  command = apply
  variables {
    tier                  = "tier-important"
    notification_channels = ["projects/reef-frda-prod/notificationChannels/1000000000000000001"]
  }
  assert {
    condition     = output.failed_backup_alert.severity == "ERROR" && length(output.failed_backup_alert.channels) == 1
    error_message = "Important workloads alert too, through the channels passed in."
  }
}

run "standard_registers_nothing" {
  command = apply
  variables {
    tier = "tier-standard"
  }
  assert {
    condition     = !output.enabled && output.failed_backup_alert == null
    error_message = "Standard workloads get no readiness alert."
  }
}

run "unknown_tier_fails" {
  command = plan
  variables {
    tier = "tier-gold"
  }
  expect_failures = [var.tier]
}
