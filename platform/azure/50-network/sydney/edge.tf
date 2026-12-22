module "edge" {
  count                      = local.create_global ? 1 : 0
  source                     = "../../../../modules/azure/edge"
  resource_group_name        = "rg-lz-edge-syd"
  location                   = local.r.location
  reef_mg_id                 = local.mg_scope
  online_mg_id               = "/providers/Microsoft.Management/managementGroups/${module.config.management_groups.online}"
  log_analytics_workspace_id = data.terraform_remote_state.logging.outputs.ops_workspace_id
  tags                       = module.tags.tags
}
