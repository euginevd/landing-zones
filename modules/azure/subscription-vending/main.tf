# Subscription vending on Microsoft's sub-vending module (docs/spec/azure.md section 9).
locals {
  decommissioning = var.decommission != null
  cancel_after    = local.decommissioning ? timeadd("${var.decommission}T00:00:00Z", "${var.hold_days * 24}h") : null
  cancel_now      = local.decommissioning ? timecmp(plantimestamp(), local.cancel_after) >= 0 : false
  management_group = local.decommissioning ? var.management_groups.decommissioned : (
    var.internet_facing ? var.management_groups.online : var.management_groups.corp
  )

  subjects = { for e in var.github.environments : e => "environment:${e}" }

  # The deploy identity may only grant the listed roles, and only to service principals.
  role_ids = join(", ", var.assignable_roles)
  rbac_condition = join(" AND ", [for op in ["write", "delete"] : format(
    "((!(ActionMatches{'Microsoft.Authorization/roleAssignments/%s'})) OR (@%s[Microsoft.Authorization/roleAssignments:RoleDefinitionId] ForAnyOfAnyValues:GuidEquals {%s} AND @%s[Microsoft.Authorization/roleAssignments:PrincipalType] ForAnyOfAnyValues:StringEqualsIgnoreCase {'ServicePrincipal'}))",
    op, op == "write" ? "Request" : "Resource", local.role_ids, op == "write" ? "Request" : "Resource"
  )])

  # Step 2 of decommissioning removes every role assignment except the platform's.
  team_roles = local.decommissioning ? {} : {
    team_reader = { principal_id = var.team_group_object_id, definition = "Reader", principal_type = "Group" }
  }
  deploy_roles = local.decommissioning ? {} : {
    contributor = { definition = "Contributor" }
    rbac_admin  = { definition = "Role Based Access Control Administrator", condition = local.rbac_condition, condition_version = "2.0" }
  }
}

module "sub" {
  source  = "Azure/avm-ptn-alz-sub-vending/azure"
  version = "0.4.1"

  location         = var.location
  enable_telemetry = false

  subscription_alias_enabled                        = true
  subscription_alias_name                           = var.name
  subscription_display_name                         = var.name
  subscription_billing_scope                        = var.billing_scope
  subscription_workload                             = var.workload
  subscription_tags                                 = var.tags
  subscription_management_group_association_enabled = true
  subscription_management_group_id                  = local.management_group

  resource_group_creation_enabled = true
  resource_groups = {
    network = { name = "rg-${var.name}-network", location = var.location, tags = var.tags }
    deploy  = { name = "rg-${var.name}-deploy", location = var.location, tags = var.tags }
  }

  # Step 4 also deletes the VNet, which returns its block to the IPAM pool.
  virtual_network_enabled = !local.cancel_now
  virtual_networks = {
    main = {
      name               = "vnet-${var.name}"
      resource_group_key = "network"
      ipam_pools         = [{ id = var.network.ipam_pool_id, prefix_length = var.network.prefix_length }]
      dns_servers        = var.network.dns_servers
      # Step 2 of decommissioning disconnects the VNet from the hub.
      vwan_connection_enabled = !local.decommissioning
      vwan_hub_resource_id    = var.network.hub_id
      vwan_security_configuration = {
        secure_internet_traffic = true
        secure_private_traffic  = true
        routing_intent_enabled  = true
      }
      tags = var.tags
    }
  }

  umi_enabled = true
  user_managed_identities = {
    deploy = {
      name               = "id-${var.name}-deploy"
      resource_group_key = "deploy"
      tags               = var.tags
      role_assignments   = local.deploy_roles
      federated_credentials_github = { for k, s in local.subjects : k => {
        organization = var.github.owner
        repository   = var.github.repository
        entity       = "environment"
        value        = k
      } }
    }
  }

  role_assignment_enabled = true
  role_assignments        = local.team_roles

  budget_enabled = true
  budgets = {
    monthly = {
      name              = "budget-${var.name}"
      amount            = var.budget.amount
      time_grain        = "Monthly"
      time_period_start = "2027-01-01T00:00:00Z"
      time_period_end   = "2036-12-31T00:00:00Z"
      notifications = {
        actual80  = { enabled = true, operator = "GreaterThan", threshold = 80, contact_emails = var.budget.contacts }
        actual100 = { enabled = true, operator = "GreaterThan", threshold = 100, contact_emails = var.budget.contacts }
        forecast  = { enabled = true, operator = "GreaterThan", threshold = 100, threshold_type = "Forecasted", contact_emails = var.budget.contacts }
      }
    }
  }
}

# Step 4: after the hold, cancel. Azure keeps the subscription disabled for about 90 days, then deletes it.
resource "azapi_resource_action" "cancel" {
  count       = local.cancel_now ? 1 : 0
  type        = "Microsoft.Subscription@2021-10-01"
  resource_id = "/subscriptions/${module.sub.subscription_id}"
  action      = "providers/Microsoft.Subscription/cancel"
  method      = "POST"
}

# Defender for Cloud mails the team as well as the SOC; the SOC address stays so the ALZ Deploy-MDFC-Config policy finds it.
resource "azapi_resource" "security_contact" {
  type      = "Microsoft.Security/securityContacts@2023-12-01-preview"
  name      = "default"
  parent_id = "/subscriptions/${module.sub.subscription_id}"
  body = {
    properties = {
      isEnabled           = true
      emails              = join(";", distinct([var.contacts.security, var.contacts.operations, var.soc_contact]))
      phone               = var.contacts.phone
      notificationsByRole = { state = "On", roles = ["Owner"] }
      notificationsSources = [
        { sourceType = "Alert", minimalSeverity = "Medium" },
        { sourceType = "AttackPath", minimalRiskLevel = "Critical" },
      ]
    }
  }
}

# Defender CSPM, set here rather than by the ALZ policy, whose remediation needs Owner (#220).
resource "azapi_resource" "cspm" {
  type      = "Microsoft.Security/pricings@2024-01-01"
  name      = "CloudPosture"
  parent_id = "/subscriptions/${module.sub.subscription_id}"
  body = {
    properties = {
      pricingTier = "Standard"
      extensions  = [for e in ["SensitiveDataDiscovery", "ContainerRegistriesVulnerabilityAssessments", "AgentlessDiscoveryForKubernetes", "AgentlessVmScanning", "EntraPermissionsManagement"] : { name = e, isEnabled = "True" }]
    }
  }
}
