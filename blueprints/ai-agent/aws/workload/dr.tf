# Disaster recovery by tier (docs/spec/aws.md section 13): the targets Resilience Hub assesses the app against.

locals {
  dr = {
    "tier-critical"  = { hub_tier = "MissionCritical", pattern = "active-active", rto = "15m", rpo = "5m", min_regions = 2, approach = "ACTIVE_ACTIVE", rto_min = 15, rpo_min = 5, backup_min = 60, slo = 99.99 }
    "tier-important" = { hub_tier = "Critical", pattern = "warm-standby", rto = "4h", rpo = "1h", min_regions = 1, approach = "WARM_STANDBY", rto_min = 240, rpo_min = 60, backup_min = 1440, slo = 99.9 }
    "tier-standard"  = { hub_tier = "CoreServices", pattern = "backup-restore", rto = "24h", rpo = "24h", min_regions = 1, approach = "BACKUP_AND_RESTORE", rto_min = 1440, rpo_min = 1440, backup_min = 1440, slo = 99.5 }
  }[var.backup_tier]
  readiness = var.account_level && contains(["tier-critical", "tier-important"], var.backup_tier)
}

resource "aws_resiliencehub_resiliency_policy" "this" {
  count                    = var.account_level ? 1 : 0
  name                     = "${var.account_name}-dr"
  description              = "${local.dr.pattern}: RTO ${local.dr.rto}, RPO ${local.dr.rpo}"
  tier                     = local.dr.hub_tier
  data_location_constraint = "AnyLocation"
  policy {
    az {
      rto = local.dr.rto
      rpo = local.dr.rpo
    }
    hardware {
      rto = local.dr.rto
      rpo = local.dr.rpo
    }
    software {
      rto = local.dr.rto
      rpo = local.dr.rpo
    }
    region {
      rto = local.dr.rto
      rpo = local.dr.rpo
    }
  }

  lifecycle {
    precondition {
      condition     = var.environment != "prod" || length(var.regions) >= local.dr.min_regions
      error_message = "${var.backup_tier} prod workloads need ${local.dr.min_regions} regions (${local.dr.pattern})."
    }
  }
}

# Readiness between DR tests: Resilience Hub assesses critical and important workloads, found by their app-code tag.
resource "aws_resiliencehubv2_policy" "this" {
  count       = local.readiness ? 1 : 0
  name        = "${var.account_name}-readiness"
  description = "${local.dr.pattern}: RTO ${local.dr.rto}, RPO ${local.dr.rpo}"
  multi_region {
    disaster_recovery_approach = local.dr.approach
    rto_in_minutes             = local.dr.rto_min
    rpo_in_minutes             = local.dr.rpo_min
  }
  multi_az {
    disaster_recovery_approach = "ACTIVE_ACTIVE"
    rto_in_minutes             = local.dr.rto_min
    rpo_in_minutes             = local.dr.rpo_min
  }
  data_recovery {
    time_between_backups_in_minutes = local.dr.backup_min
  }
  availability_slo {
    target = local.dr.slo
  }
  tags = var.tags
}

resource "aws_iam_role" "resiliencehub" {
  count = local.readiness ? 1 : 0
  name  = "resiliencehub-assessment"
  assume_role_policy = jsonencode({
    Version   = "2012-10-17"
    Statement = [{ Effect = "Allow", Principal = { Service = "resiliencehub.amazonaws.com" }, Action = "sts:AssumeRole" }]
  })
  tags = var.tags
}

resource "aws_iam_role_policy_attachment" "resiliencehub" {
  count      = local.readiness ? 1 : 0
  role       = aws_iam_role.resiliencehub[0].name
  policy_arn = "arn:aws:iam::aws:policy/AWSResilienceHubAsssessmentExecutionPolicy"
}

resource "aws_resiliencehubv2_service" "this" {
  count       = local.readiness ? 1 : 0
  name        = var.account_name
  description = "${var.backup_tier} workload ${var.account_name}"
  regions     = [for r in var.regions : local.aws_regions[r]]
  policy_arn  = aws_resiliencehubv2_policy.this[0].arn
  permission_model {
    invoker_role_name = aws_iam_role.resiliencehub[0].name
  }
  tags = var.tags
}

resource "aws_resiliencehubv2_input_source" "tagged" {
  count       = local.readiness ? 1 : 0
  service_arn = aws_resiliencehubv2_service.this[0].arn
  resource_configuration {
    resource_tag {
      key    = "app-code"
      values = [var.tags["app-code"]]
    }
  }
}
