module "config" {
  source = "../../../modules/azure/platform-config"
}

module "canary_config" {
  source = "../../../modules/azure/platform-config"
  canary = true
}

locals {
  mg       = module.config.management_groups
  canary   = module.canary_config.management_groups
  subs     = module.config.subscriptions
  lib_path = "${path.module}/../lib"

  # Platform subscriptions and where they sit (docs/spec/azure.md section 2).
  placement = {
    management   = { subscription_id = local.subs.management, management_group_name = local.mg.management }
    connectivity = { subscription_id = local.subs.connectivity, management_group_name = local.mg.connectivity }
    identity     = { subscription_id = local.subs.identity, management_group_name = local.mg.identity }
    security     = { subscription_id = local.subs.security, management_group_name = local.mg.security }
    forensics    = { subscription_id = local.subs.forensics, management_group_name = local.mg.security }
    recovery     = { subscription_id = local.subs.recovery, management_group_name = local.mg.security }
    ai_platform  = { subscription_id = local.subs.ai_platform, management_group_name = local.mg.corp }
  }

  live_architecture   = jsondecode(file("${local.lib_path}/bank-hierarchy.alz_architecture_definition.json"))
  canary_architecture = jsondecode(file("${local.lib_path}/bank-canary-hierarchy.alz_architecture_definition.json"))
}

# Hierarchy only here; ALZ policy archetypes are assigned in 40-security once logging and network exist.
module "alz" {
  source  = "Azure/avm-ptn-alz/azurerm"
  version = "0.24.0"

  architecture_name  = "bank-hierarchy"
  parent_resource_id = module.config.tenant_id
  location           = var.location
  enable_telemetry   = var.enable_telemetry

  subscription_placement = local.placement

  # Only the deploy identity (Owner at tenant root) can create management groups; strays land in Decommissioned.
  management_group_hierarchy_settings = {
    default_management_group_name            = local.mg.decommissioned
    require_authorization_for_group_creation = true
  }
}

# Canary copy for policy testing, with one test subscription in its Corp.
module "canary" {
  source  = "Azure/avm-ptn-alz/azurerm"
  version = "0.24.0"

  architecture_name  = "bank-canary-hierarchy"
  parent_resource_id = module.config.tenant_id
  location           = var.location
  enable_telemetry   = var.enable_telemetry

  subscription_placement = {
    canary_corp = { subscription_id = local.subs.canary_corp, management_group_name = local.canary.corp }
  }
}
