# Disaster recovery by tier (docs/standards/resilience.md), on the Australia East and Southeast pair.

variable "regions" {
  description = "Every region the app runs in, primary first: Sydney, then Melbourne for recovery."
  type        = list(string)
  default     = ["sydney"]
}

locals {
  tier = lookup(var.tags, "backup-tier", "tier-standard")
  dr = {
    "tier-critical"  = { pattern = "active-active", rto = "15m", rpo = "5m", min_regions = 2, test = "twice yearly" }
    "tier-important" = { pattern = "warm-standby", rto = "4h", rpo = "1h", min_regions = 1, test = "yearly" }
    "tier-standard"  = { pattern = "backup-restore", rto = "24h", rpo = "24h", min_regions = 1, test = "yearly" }
  }[local.tier]
  # Recovery stays in Australia for confidential and restricted data.
  recovery_locations = [for r in slice(var.regions, 1, length(var.regions)) : module.config.regions[r].location]
}

resource "terraform_data" "dr_guard" {
  lifecycle {
    precondition {
      condition     = var.environment != "prod" || length(var.regions) >= local.dr.min_regions
      error_message = "${local.tier} prod workloads need ${local.dr.min_regions} regions (${local.dr.pattern})."
    }
    precondition {
      condition     = alltrue([for r in var.regions : contains(["sydney", "melbourne"], r)])
      error_message = "Recovery stays in Australia: Sydney and Melbourne only."
    }
  }
}

# Readiness between DR tests, once per subscription from the primary region folder.
module "readiness" {
  count           = var.region == var.regions[0] ? 1 : 0
  source          = "../../../../modules/azure/resilience-readiness"
  name            = module.naming.account
  tier            = local.tier
  subscription_id = var.subscription_id
  tenant_id       = module.config.tenant_id
  location        = local.location
  tags            = var.tags
}

output "readiness" {
  description = "Readiness checks for the tier: service group with its zonal goal, and the zone resilience audit (primary folder only)."
  value       = one([for m in module.readiness : { enabled = m.enabled, service_group = m.service_group, zone_resilience_audit = m.zone_resilience_audit }])
}

output "dr" {
  description = "DR pattern and targets for this workload's tier."
  value       = merge(local.dr, { tier = local.tier, regions = var.regions, recovery_locations = local.recovery_locations })
}
