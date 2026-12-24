# Shared blueprint base, account part: Entra group, the account in the right OU, budget and SCPs.

module "naming" {
  source      = "../../../../modules/shared/naming"
  app         = var.app
  environment = var.environment
}

module "tags" {
  source      = "../../../../modules/shared/tags"
  app         = var.app
  owner       = coalesce(var.owner, "${var.app}-owners")
  company     = var.company
  cost_centre = var.cost_centre
  environment = var.environment
  data_class  = var.data_class
  criticality = var.criticality
  repo        = module.naming.repo
  commit      = var.commit
}

data "terraform_remote_state" "platform" {
  for_each = toset(["10-org", "40-security"])
  backend  = "s3"
  config = {
    bucket       = var.state_bucket
    key          = "platform/aws/${each.key}.tfstate"
    region       = var.home_region
    use_lockfile = true
  }
}

locals {
  org      = data.terraform_remote_state.platform["10-org"].outputs
  security = data.terraform_remote_state.platform["40-security"].outputs

  ou_key       = { prod = "workloads_prod", test = "workloads_nonprod", dev = "workloads_nonprod", sbx = "sandbox" }[var.environment]
  in_australia = var.customer_data || contains(["confidential", "restricted"], var.data_class) # GR-08
  readonly_grp = "${module.naming.group_prefix}-readonly"
}

module "groups" {
  source       = "../../../../modules/shared/entra-groups"
  group_prefix = module.naming.group_prefix
  roles        = ["readonly"]
  description  = "Vended from ${var.ticket}"
}

module "account" {
  source                   = "../../../../modules/aws/account-vending"
  name                     = module.naming.account
  ou_id                    = local.org.ou_ids[local.ou_key]
  suspended_ou_id          = local.org.ou_ids["suspended"]
  tags                     = module.tags.tags
  backup_tier              = "tier-${var.criticality}"
  monthly_budget_usd       = var.monthly_budget_usd
  budget_emails            = var.budget_emails
  contacts                 = var.contacts
  data_residency_policy_id = local.in_australia ? local.security.policy_ids["lz-scp-data-residency"] : null
  decommission             = var.decommission
  ai_cap = {
    policy_id = local.security.policy_ids["lz-scp-ai-kill-switch"]
    role_arn  = local.security.budget_action_role_arn
    automatic = var.environment != "prod"
  }
}
