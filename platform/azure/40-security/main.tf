module "config" {
  source = "../../../modules/azure/platform-config"
}

module "canary_config" {
  source = "../../../modules/azure/platform-config"
  canary = true
}

module "tags" {
  source      = "../../../modules/shared/tags"
  app         = "plat"
  owner       = "plat-owners"
  cost_centre = "cc-1000"
  environment = "prod"
  data_class  = "internal"
  criticality = "critical"
  commit      = var.commit
}

data "terraform_remote_state" "logging" {
  backend = "azurerm"
  config  = merge(module.config.state, { key = "${module.config.state_key}/30-logging.tfstate" })
}

locals {
  logging = data.terraform_remote_state.logging.outputs
  mg      = module.config.management_groups
  canary  = module.canary_config.management_groups
  mg_id   = { for k, v in local.mg : k => "/providers/Microsoft.Management/managementGroups/${v}" }
  cmg_id  = { for k, v in local.canary : k => "/providers/Microsoft.Management/managementGroups/${v}" }

  # Defaults the ALZ policies need, from the logging layer and the network layer's fixed names.
  policy_default_values = {
    log_analytics_workspace_id                  = jsonencode({ value = local.logging.ops_workspace_id })
    ama_user_assigned_managed_identity_id       = jsonencode({ value = local.logging.ama_identity_id })
    ama_user_assigned_managed_identity_name     = jsonencode({ value = "id-lz-ama-syd" })
    ama_vm_insights_data_collection_rule_id     = jsonencode({ value = local.logging.data_collection_rule_ids.vm_insights })
    ama_change_tracking_data_collection_rule_id = jsonencode({ value = local.logging.data_collection_rule_ids.change_tracking })
    ama_mdfc_sql_data_collection_rule_id        = jsonencode({ value = local.logging.data_collection_rule_ids.defender_sql })
    private_dns_zone_subscription_id            = jsonencode({ value = module.config.subscriptions.connectivity })
    private_dns_zone_resource_group_name        = jsonencode({ value = module.config.connectivity.dns_rg })
    private_dns_zone_region                     = jsonencode({ value = var.location })
    ddos_protection_plan_id                     = jsonencode({ value = module.config.connectivity.ddos_plan_id })
    resource_group_location                     = jsonencode({ value = var.location })
    email_security_contact                      = jsonencode({ value = var.security_contact })
  }

  # Defender for Cloud: Servers, Containers, Storage, Key Vault, databases and AI threat protection on every subscription.
  # CSPM is set per subscription in code (defender.tf), because its built-in remediation needs Owner (#220).
  defender_plans = {
    for p in ["enableAscForServers", "enableAscForServersVulnerabilityAssessments", "enableAscForSql", "enableAscForSqlOnVm", "enableAscForStorage",
    "enableAscForContainers", "enableAscForKeyVault", "enableAscForArm", "enableAscForOssDb", "enableAscForCosmosDbs", "enableAscForAppServices", "enableAscForAI"] :
    p => jsonencode({ value = "DeployIfNotExists" })
  }

  # Cortex XDR is the EDR, so the Defender for Endpoint deployments stay off.
  assignments_to_modify = {
    root = {
      policy_assignments = {
        "Deploy-MDFC-Reef"      = { parameters = local.defender_plans }
        "Deploy-MDEndpoints"    = { creation_enabled = false }
        "Deploy-MDEndpointsAMA" = { creation_enabled = false }
        # Every subscription's activity log goes to Sentinel; the export there copies it to the archive (decision azure/0021).
        "Deploy-AzActivity-Log" = { parameters = { logAnalytics = jsonencode({ value = local.logging.sentinel_workspace_id }) } }
      }
    }
  }
}

# ALZ default archetypes on the groups 10-org created.
module "alz" {
  source  = "Azure/avm-ptn-alz/azurerm"
  version = "0.24.0"

  architecture_name     = "reef"
  parent_resource_id    = module.config.tenant_id
  location              = var.location
  enable_telemetry      = var.enable_telemetry
  policy_default_values = local.policy_default_values
  policy_assignments_to_modify = {
    (local.mg.root) = local.assignments_to_modify.root
  }
}

# Same archetypes on the canary hierarchy, so library upgrades are tried there first.
module "alz_canary" {
  source  = "Azure/avm-ptn-alz/azurerm"
  version = "0.24.0"

  architecture_name     = "reef-canary"
  parent_resource_id    = module.config.tenant_id
  location              = var.location
  enable_telemetry      = var.enable_telemetry
  policy_default_values = local.policy_default_values
  policy_assignments_to_modify = {
    (local.canary.root) = local.assignments_to_modify.root
  }
}
