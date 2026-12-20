module "config" {
  source = "../../../modules/azure/platform-config"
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

locals {
  mg_scope = { for k, v in module.config.management_groups : k => "/providers/Microsoft.Management/managementGroups/${v}" }

  # Platform groups are PIM for Groups groups (platform/shared/entra), so each role is held only while a member has activated.
  # cld-platform-admin's Owner grant is in 00-bootstrap, applied by a person, so the pipeline never grants Owner (#220).
  platform_roles = {
    sre_platform      = { group = "cld-sre", scope = local.mg_scope.platform, role = "Contributor" }
    sre_reader        = { group = "cld-sre", scope = local.mg_scope.root, role = "Reader" }
    cloudops_cost     = { group = "cld-cloudops", scope = local.mg_scope.root, role = "Cost Management Contributor" }
    cloudops_support  = { group = "cld-cloudops", scope = local.mg_scope.root, role = "Support Request Contributor" }
    cloudops_reader   = { group = "cld-cloudops", scope = local.mg_scope.root, role = "Reader" }
    security_admin    = { group = "cld-security", scope = local.mg_scope.root, role = "Security Admin" }
    security_sentinel = { group = "cld-security", scope = "/subscriptions/${module.config.subscriptions.security}", role = "Microsoft Sentinel Contributor" }
    auditors_reader   = { group = "cld-auditors", scope = local.mg_scope.root, role = "Reader" }
    auditors_sec_read = { group = "cld-auditors", scope = local.mg_scope.root, role = "Security Reader" }
  }
}

data "azuread_group" "platform" {
  for_each         = toset([for r in local.platform_roles : r.group])
  display_name     = each.key
  security_enabled = true
}

resource "azurerm_role_assignment" "platform" {
  for_each             = local.platform_roles
  scope                = each.value.scope
  role_definition_name = each.value.role
  principal_id         = data.azuread_group.platform[each.value.group].object_id
  principal_type       = "Group"
  description          = "Held only while PIM membership of ${each.value.group} is active."
}

