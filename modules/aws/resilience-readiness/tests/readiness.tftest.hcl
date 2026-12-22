mock_provider "aws" {
  source = "../../../tests/modules/mocks/aws"
}

variables {
  name     = "amla-prod"
  tier     = "tier-critical"
  app_code = "amla"
  region   = "ap-southeast-2"
  regions  = ["ap-southeast-2", "ap-southeast-4"]
}

run "critical_registers_with_its_targets" {
  command = apply
  assert {
    condition = (output.resilience_hub.approach == "ACTIVE_ACTIVE" && output.resilience_hub.rto_min == 15 && output.resilience_hub.rpo_min == 5
    && output.resilience_hub.backup_min == 60 && output.resilience_hub.regions == toset(["ap-southeast-2", "ap-southeast-4"]))
    error_message = "A critical workload is assessed active-active against a 15-minute RTO, 5-minute RPO and hourly backups, in both regions."
  }
  assert {
    condition     = output.resilience_hub.tag.key == "app-code" && output.resilience_hub.tag.values == toset(["amla"])
    error_message = "Resilience Hub finds the workload's resources by their app-code tag."
  }
}

run "critical_recovery_points_checked_hourly" {
  command = apply
  assert {
    condition     = length(output.recovery_point_rules) == 7 && alltrue([for r in values(output.recovery_point_rules) : r.parameters.recoveryPointAgeValue == "2" && r.parameters.recoveryPointAgeUnit == "hours" && r.frequency == "One_Hour"])
    error_message = "Every backed-up resource type is checked each hour for a recovery point in the last two hours."
  }
  assert {
    condition     = alltrue([for r in values(output.recovery_point_rules) : jsondecode(r.parameters.resourceTags).backup == "tier-critical"])
    error_message = "The checks cover resources tagged into the critical backup tier."
  }
  assert {
    condition     = output.recovery_point_rules["lz-readiness-ebs-recovery-point"].source == "EBS_LAST_BACKUP_RECOVERY_POINT_CREATED"
    error_message = "Each rule is the AWS managed last-recovery-point rule for its type."
  }
}

run "important_registers_with_its_targets" {
  command = apply
  variables {
    tier = "tier-important"
  }
  assert {
    condition     = output.resilience_hub.approach == "WARM_STANDBY" && output.resilience_hub.rto_min == 240 && output.resilience_hub.rpo_min == 60 && output.resilience_hub.backup_min == 1440
    error_message = "An important workload is assessed as warm standby against a 4-hour RTO, 1-hour RPO and daily backups."
  }
  assert {
    condition     = alltrue([for r in values(output.recovery_point_rules) : r.parameters.recoveryPointAgeValue == "25" && r.frequency == "Six_Hours"])
    error_message = "Important resources need a recovery point in the last 25 hours."
  }
}

run "standard_registers_nothing" {
  command = apply
  variables {
    tier = "tier-standard"
  }
  assert {
    condition     = !output.enabled && output.resilience_hub == null && length(output.recovery_point_rules) == 0
    error_message = "Standard workloads get no readiness registration or checks."
  }
}

run "secondary_region_checks_without_registering" {
  command = apply
  variables {
    region   = "ap-southeast-4"
    register = false
  }
  assert {
    condition     = output.resilience_hub == null && length(output.recovery_point_rules) == 7
    error_message = "A secondary region folder adds its own Config checks; the account is registered once, from the primary."
  }
}

run "unknown_tier_fails" {
  command = plan
  variables {
    tier = "tier-gold"
  }
  expect_failures = [var.tier]
}
