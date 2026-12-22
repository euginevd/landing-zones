module "ip_plan" {
  source = "../../shared/ip-plan"
}

locals {
  # Fictional tenant and subscription IDs. Replace when adopting (docs/guides/production.md).
  tenant_id = "00000000-0000-0000-0000-00000000a7e0"

  subscriptions = {
    management    = "00000000-0000-0000-0000-000000000101"
    connectivity  = "00000000-0000-0000-0000-000000000102"
    identity      = "00000000-0000-0000-0000-000000000103"
    security      = "00000000-0000-0000-0000-000000000104"
    forensics     = "00000000-0000-0000-0000-000000000105"
    ai_platform   = "00000000-0000-0000-0000-000000000106"
    canary_corp   = "00000000-0000-0000-0000-000000000107"
    recovery      = "00000000-0000-0000-0000-000000000108"
    billing_scope = "/providers/Microsoft.Billing/billingAccounts/0000000/enrollmentAccounts/000000"
  }

  subscription_names = {
    management   = "infra-management"
    connectivity = "infra-connectivity"
    identity     = "infra-identity"
    security     = "sec-security-tooling"
    forensics    = "sec-forensics"
    ai_platform  = "infra-ai-platform"
    canary_corp  = "infra-canary-corp"
    recovery     = "sec-recovery"
  }

  regions = {
    sydney    = { location = "australiaeast", code = "syd", pair = "australiasoutheast" }
    melbourne = { location = "australiasoutheast", code = "mel", pair = "australiaeast" }
    singapore = { location = "southeastasia", code = "sin", pair = "eastasia" }
  }

  # Platform VNets carved from each region's shared /15 (docs/spec/network.md section 1).
  shared_networks = { for r, v in module.ip_plan.plan.azure : r => {
    hub         = cidrsubnet(v.environments.shared, 8, 0)
    dns         = cidrsubnet(v.environments.shared, 9, 2)
    identity    = cidrsubnet(v.environments.shared, 9, 3)
    ai_platform = cidrsubnet(v.environments.shared, 7, 1)
    edge        = cidrsubnet(v.environments.shared, 9, 4)
    management  = cidrsubnet(v.environments.shared, 7, 2)
  } }

  root = var.canary ? "reef-canary" : "reef"

  # ALZ ids with the group prefix; keys match the ALZ Library archetypes.
  management_groups = {
    root           = local.root
    platform       = "${local.root}-platform"
    management     = "${local.root}-management"
    connectivity   = "${local.root}-connectivity"
    identity       = "${local.root}-identity"
    security       = "${local.root}-security"
    landing_zones  = "${local.root}-landingzones"
    corp           = "${local.root}-corp"
    online         = "${local.root}-online"
    sandbox        = "${local.root}-sandbox"
    decommissioned = "${local.root}-decommissioned"
    transitional   = "${local.root}-transitional"
  }

  # Names shared by the network layer and the ALZ policy defaults that point at it.
  connectivity = {
    resource_group = "rg-lz-connectivity-syd"
    dns_rg         = "rg-lz-dns-syd"
    ddos_plan_id   = "/subscriptions/${local.subscriptions.connectivity}/resourceGroups/rg-lz-connectivity-syd/providers/Microsoft.Network/ddosProtectionPlans/ddos-lz-syd"
  }

  state = {
    resource_group_name  = "rg-lz-tfstate-syd"
    storage_account_name = "reeflztfstatesyd"
    container_name       = "tfstate"
    subscription_id      = local.subscriptions.management
    tenant_id            = local.tenant_id
    use_azuread_auth     = true
    use_oidc             = true
  }
}
