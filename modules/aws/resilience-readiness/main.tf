# Readiness between DR tests (docs/standards/resilience.md): Resilience Hub assesses critical and important workloads
# against their tier, and Config flags tier-tagged resources whose last recovery point is older than the tier allows.

locals {
  targets = {
    "tier-critical"  = { approach = "ACTIVE_ACTIVE", rto_min = 15, rpo_min = 5, backup_min = 60, slo = 99.99, check = "One_Hour" }
    "tier-important" = { approach = "WARM_STANDBY", rto_min = 240, rpo_min = 60, backup_min = 1440, slo = 99.9, check = "Six_Hours" }
  }
  enabled = contains(keys(local.targets), var.tier)
  target  = local.enabled ? local.targets[var.tier] : null
  # One backup interval plus an hour for the backup job to finish.
  recovery_point_hours = local.enabled ? local.target.backup_min / 60 + 1 : null
  backed_up_types      = local.enabled ? toset(["EC2", "EBS", "RDS", "AURORA", "DYNAMODB", "EFS", "S3"]) : toset([])
}

resource "aws_resiliencehubv2_policy" "this" {
  count       = local.enabled && var.register ? 1 : 0
  name        = "${var.name}-readiness"
  description = "${var.tier}: RTO ${local.target.rto_min} minutes, RPO ${local.target.rpo_min} minutes"
  multi_region {
    disaster_recovery_approach = local.target.approach
    rto_in_minutes             = local.target.rto_min
    rpo_in_minutes             = local.target.rpo_min
  }
  multi_az {
    disaster_recovery_approach = "ACTIVE_ACTIVE"
    rto_in_minutes             = local.target.rto_min
    rpo_in_minutes             = local.target.rpo_min
  }
  data_recovery {
    time_between_backups_in_minutes = local.target.backup_min
  }
  availability_slo {
    target = local.target.slo
  }
  tags = var.tags
}

resource "aws_iam_role" "resiliencehub" {
  count = local.enabled && var.register ? 1 : 0
  name  = "resiliencehub-assessment"
  assume_role_policy = jsonencode({
    Version   = "2012-10-17"
    Statement = [{ Effect = "Allow", Principal = { Service = "resiliencehub.amazonaws.com" }, Action = "sts:AssumeRole" }]
  })
  tags = var.tags
}

resource "aws_iam_role_policy_attachment" "resiliencehub" {
  count      = local.enabled && var.register ? 1 : 0
  role       = aws_iam_role.resiliencehub[0].name
  policy_arn = "arn:aws:iam::aws:policy/AWSResilienceHubAsssessmentExecutionPolicy"
}

resource "aws_resiliencehubv2_service" "this" {
  count       = local.enabled && var.register ? 1 : 0
  name        = var.name
  description = "${var.tier} workload ${var.name}"
  regions     = var.regions
  policy_arn  = aws_resiliencehubv2_policy.this[0].arn
  permission_model {
    invoker_role_name = aws_iam_role.resiliencehub[0].name
  }
  tags = var.tags
}

resource "aws_resiliencehubv2_input_source" "tagged" {
  count       = local.enabled && var.register ? 1 : 0
  service_arn = aws_resiliencehubv2_service.this[0].arn
  resource_configuration {
    resource_tag {
      key    = "app-code"
      values = [var.app_code]
    }
  }
}

# Detective: NON_COMPLIANT results reach Security Hub CSPM through its built-in AWS Config integration.
resource "aws_config_config_rule" "recovery_point" {
  for_each                    = local.backed_up_types
  region                      = var.region
  name                        = "lz-readiness-${lower(each.key)}-recovery-point"
  description                 = "${var.tier} ${lower(each.key)} resources need a recovery point in the last ${local.recovery_point_hours} hours"
  maximum_execution_frequency = local.target.check
  input_parameters = jsonencode({
    resourceTags          = jsonencode({ backup = var.tier })
    recoveryPointAgeUnit  = "hours"
    recoveryPointAgeValue = tostring(local.recovery_point_hours)
  })
  source {
    owner             = "AWS"
    source_identifier = "${each.key}_LAST_BACKUP_RECOVERY_POINT_CREATED"
  }
  tags = var.tags
}
