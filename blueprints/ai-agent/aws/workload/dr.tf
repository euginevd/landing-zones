# Disaster recovery by tier (docs/spec/aws.md section 13): the targets Resilience Hub assesses the app against.

locals {
  dr = {
    "tier-critical"  = { hub_tier = "MissionCritical", pattern = "active-active", rto = "15m", rpo = "5m", min_regions = 2 }
    "tier-important" = { hub_tier = "Critical", pattern = "warm-standby", rto = "4h", rpo = "1h", min_regions = 1 }
    "tier-standard"  = { hub_tier = "CoreServices", pattern = "backup-restore", rto = "24h", rpo = "24h", min_regions = 1 }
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
