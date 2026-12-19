# Backup and DR Service (docs/spec/gcp.md section 8): a vault in Melbourne with enforced retention, a plan per tier,
# and plans attached to resources by their backup-tier label.

locals {
  min_days = min([for t in values(var.tiers) : t.local_retention_days]...)
  schedule = {
    hourly = { recurrence = "HOURLY", hours = 6 } # Backup and DR's shortest interval; tighter RPOs use replication.
    daily  = { recurrence = "DAILY", hours = null }
    weekly = { recurrence = "WEEKLY", hours = null }
  }
}

resource "google_backup_dr_backup_vault" "this" {
  project                                    = var.project_id
  backup_vault_id                            = "bv-${var.name}"
  location                                   = var.vault_location
  description                                = "Backups held in Melbourne; can't be deleted before the minimum retention"
  backup_minimum_enforced_retention_duration = "${local.min_days * 86400}s"
  effective_time                             = var.enforced_from
  access_restriction                         = "WITHIN_ORGANIZATION"
  backup_retention_inheritance               = "INHERIT_VAULT_RETENTION"
  force_delete                               = false
  labels                                     = var.labels
}

resource "google_backup_dr_backup_plan" "tier" {
  for_each       = var.tiers
  project        = var.project_id
  backup_plan_id = "bp-${var.name}-${each.key}"
  location       = var.location
  resource_type  = "compute.googleapis.com/Instance"
  backup_vault   = google_backup_dr_backup_vault.this.id
  description    = "${each.key}: ${each.value.frequency}, kept ${each.value.local_retention_days} days, ${each.value.central_copy} kept ${each.value.central_retention_days} days"
  backup_rules {
    rule_id               = "frequent"
    backup_retention_days = each.value.local_retention_days
    standard_schedule {
      recurrence_type  = local.schedule[each.value.frequency].recurrence
      hourly_frequency = local.schedule[each.value.frequency].hours
      days_of_week     = each.value.frequency == "weekly" ? ["SUNDAY"] : null
      time_zone        = "Australia/Sydney"
      backup_window {
        start_hour_of_day = 1
        end_hour_of_day   = 6
      }
    }
  }
  backup_rules {
    rule_id               = "long-term"
    backup_retention_days = each.value.central_retention_days
    standard_schedule {
      recurrence_type = each.value.central_copy == "weekly" ? "WEEKLY" : "DAILY"
      days_of_week    = each.value.central_copy == "weekly" ? ["SUNDAY"] : null
      time_zone       = "Australia/Sydney"
      backup_window {
        start_hour_of_day = 1
        end_hour_of_day   = 6
      }
    }
  }
  compute_instance_backup_plan_properties {
    guest_flush = true
  }
  labels = var.labels
}

resource "google_backup_dr_backup_plan_association" "this" {
  for_each                   = var.protected
  project                    = var.project_id
  backup_plan_association_id = "bpa-${each.key}"
  location                   = var.location
  resource_type              = "compute.googleapis.com/Instance"
  resource                   = each.value.instance
  backup_plan                = google_backup_dr_backup_plan.tier[each.value.tier].id
}
