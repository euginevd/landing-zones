# Patching by ring (docs/spec/gcp.md section 12): dev Tuesday, test Wednesday, prod the following Sunday, Sydney time.

locals {
  patch_day = { sbx = "TUESDAY", dev = "TUESDAY", test = "WEDNESDAY", prod = "SUNDAY" }[var.environment]
}

resource "google_os_config_patch_deployment" "weekly" {
  project             = var.project_id
  patch_deployment_id = "lz-weekly-${var.environment}"
  description         = "Weekly OS patching, ring ${var.environment}"
  duration            = "10800s"
  instance_filter {
    all = true
  }
  patch_config {
    reboot_config = "DEFAULT"
    apt {
      type = "DIST"
    }
    yum {
      security = true
    }
    windows_update {
      classifications = ["CRITICAL", "SECURITY", "UPDATE"]
    }
  }
  recurring_schedule {
    time_zone {
      id = "Australia/Sydney"
    }
    time_of_day {
      hours = 2
    }
    weekly {
      day_of_week = local.patch_day
    }
  }
  rollout {
    mode = "ZONE_BY_ZONE"
    disruption_budget {
      percentage = 25
    }
  }
}

output "patching" {
  description = "Patch ring day and rollout."
  value       = { day = local.patch_day, rollout = one(google_os_config_patch_deployment.weekly.rollout).mode }
}
