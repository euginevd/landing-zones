# Disaster recovery by tier (docs/spec/aws.md section 13): the targets Resilience Hub assesses the app against.

locals {
  dr = {
    "tier-critical"  = { hub_tier = "MissionCritical", pattern = "active-active", rto = "15m", rpo = "5m", min_regions = 2, approach = "ACTIVE_ACTIVE", rto_min = 15, rpo_min = 5, backup_min = 60, slo = 99.99 }
    "tier-important" = { hub_tier = "Critical", pattern = "warm-standby", rto = "4h", rpo = "1h", min_regions = 1, approach = "WARM_STANDBY", rto_min = 240, rpo_min = 60, backup_min = 1440, slo = 99.9 }
    "tier-standard"  = { hub_tier = "CoreServices", pattern = "backup-restore", rto = "24h", rpo = "24h", min_regions = 1, approach = "BACKUP_AND_RESTORE", rto_min = 1440, rpo_min = 1440, backup_min = 1440, slo = 99.5 }
  }[var.backup_tier]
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

# Readiness between DR tests: Resilience Hub and recovery point checks for critical and important workloads.
module "readiness" {
  source   = "../../../../modules/aws/resilience-readiness"
  name     = var.account_name
  tier     = var.backup_tier
  app_code = var.tags["app-code"]
  region   = local.aws_region
  regions  = [for r in var.regions : local.aws_regions[r]]
  register = var.account_level
  tags     = var.tags
}

moved {
  from = aws_resiliencehubv2_policy.this
  to   = module.readiness.aws_resiliencehubv2_policy.this
}

moved {
  from = aws_iam_role.resiliencehub
  to   = module.readiness.aws_iam_role.resiliencehub
}

moved {
  from = aws_iam_role_policy_attachment.resiliencehub
  to   = module.readiness.aws_iam_role_policy_attachment.resiliencehub
}

moved {
  from = aws_resiliencehubv2_service.this
  to   = module.readiness.aws_resiliencehubv2_service.this
}

moved {
  from = aws_resiliencehubv2_input_source.tagged
  to   = module.readiness.aws_resiliencehubv2_input_source.tagged
}
