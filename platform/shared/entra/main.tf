# Cross-cloud identity hooks in Entra ID (docs/spec/identity.md):
#  - the fixed platform groups, as PIM for Groups privileged access groups, so admin access is
#    just in time, approved, time-boxed and logged;
#  - an "eligible" group per platform group, whose membership SailPoint manages;
#  - the pipeline's group-management app, which can only create and manage groups.

locals {
  platform_groups = {
    "cld-platform-admin" = "Platform engineers: admin in every cloud, just in time"
    "cld-sre"            = "Site reliability engineers: operate and handle incidents"
    "cld-cloudops"       = "CloudOps: day-to-day changes, access and cost"
    "cld-security"       = "Security engineering and SecOps"
    "cld-auditors"       = "Auditors and risk: read-only everywhere"
  }
  # Microsoft Graph and its Group.Create application role.
  graph_app_id      = "00000003-0000-0000-c000-000000000000"
  group_create_role = "bf7b1a76-6e77-406b-b258-bf5c7720e98f"
}

resource "azuread_group" "privileged" {
  for_each                = local.platform_groups
  display_name            = each.key
  description             = "${each.value}. Members only through PIM activation."
  security_enabled        = true
  assignable_to_role      = true
  prevent_duplicate_names = true
}

resource "azuread_group" "eligible" {
  for_each                = local.platform_groups
  display_name            = "${each.key}-eligible"
  description             = "Eligible to activate ${each.key}. Membership from SailPoint."
  security_enabled        = true
  prevent_duplicate_names = true
  lifecycle {
    ignore_changes = [members]
  }
}

# The eligible group can activate membership of the privileged group; nobody holds it permanently.
resource "azuread_privileged_access_group_eligibility_schedule" "this" {
  for_each        = local.platform_groups
  group_id        = azuread_group.privileged[each.key].object_id
  principal_id    = azuread_group.eligible[each.key].object_id
  assignment_type = "member"
  duration        = "P365D"
  justification   = "Platform access, renewed yearly after access review"
}

resource "azuread_group_role_management_policy" "this" {
  for_each = local.platform_groups
  group_id = azuread_group.privileged[each.key].object_id
  role_id  = "member"

  activation_rules {
    maximum_duration                   = var.max_activation
    require_approval                   = each.key != "cld-auditors"
    require_justification              = true
    require_multifactor_authentication = true
    require_ticket_info                = true
    dynamic "approval_stage" {
      for_each = each.key != "cld-auditors" ? [1] : []
      content {
        primary_approver {
          object_id = var.pim_approver_object_ids[each.key]
          type      = "groupMembers"
        }
      }
    }
  }
  active_assignment_rules {
    expiration_required = true
    expire_after        = "P15D"
  }
  eligible_assignment_rules {
    expiration_required = true
    expire_after        = "P365D"
  }
}

# Group-management app for the vending pipeline: federated with GitHub OIDC, no secret,
# and only the Group.Create permission (it owns the groups it creates).
resource "azuread_application" "groups" {
  display_name     = "lz-entra-group-management"
  sign_in_audience = "AzureADMyOrg"
  required_resource_access {
    resource_app_id = local.graph_app_id
    resource_access {
      id   = local.group_create_role
      type = "Role"
    }
  }
}

resource "azuread_service_principal" "groups" {
  client_id = azuread_application.groups.client_id
}

resource "azuread_application_federated_identity_credential" "main" {
  application_id = azuread_application.groups.id
  display_name   = "github-main"
  description    = "Vending pipeline on main"
  audiences      = ["api://AzureADTokenExchange"]
  issuer         = "https://token.actions.githubusercontent.com"
  subject        = "repo:${var.github_repository}:ref:refs/heads/main"
}

data "azuread_service_principal" "graph" {
  client_id = local.graph_app_id
}

resource "azuread_app_role_assignment" "group_create" {
  app_role_id         = local.group_create_role
  principal_object_id = azuread_service_principal.groups.object_id
  resource_object_id  = data.azuread_service_principal.graph.object_id
}
