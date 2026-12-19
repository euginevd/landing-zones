# Layer 10: OUs, platform accounts and delegated administrators (docs/spec/aws.md section 2).
# OUs split by guardrails, not by environment, except Workloads, which splits into Prod and NonProd.

module "tags" {
  source      = "../../../modules/shared/tags"
  app         = "landing-zone"
  owner       = "platform"
  cost_centre = "cc-1000"
  environment = "prod"
  data_class  = "internal"
  criticality = "critical"
  commit      = var.commit
}

data "terraform_remote_state" "bootstrap" {
  backend = "s3"
  config = {
    bucket       = var.state_bucket
    key          = "platform/aws/00-bootstrap.tfstate"
    region       = var.home_region
    use_lockfile = true
  }
}

locals {
  root_id        = data.terraform_remote_state.bootstrap.outputs.root_id
  security_ou_id = data.terraform_remote_state.bootstrap.outputs.security_ou_id
  core_accounts  = data.terraform_remote_state.bootstrap.outputs.core_account_ids

  # Top-level OUs under the root. Security comes from bootstrap (Control Tower needs it first).
  top_ous = {
    infrastructure = "Infrastructure"
    workloads      = "Workloads"
    sandbox        = "Sandbox"
    policy_staging = "Policy Staging"
    exceptions     = "Exceptions"
    transitional   = "Transitional"
    suspended      = "Suspended"
  }
  workload_ous = {
    prod    = "Prod"
    nonprod = "NonProd"
  }

  # Platform accounts created here; the four core accounts come from bootstrap.
  platform_accounts = {
    "sec-forensics"         = { ou = "security", purpose = "isolated investigations" }
    "infra-identity"        = { ou = "infrastructure", purpose = "identity center and managed ad" }
    "infra-network"         = { ou = "infrastructure", purpose = "cloud wan, inspection, edge, dns" }
    "infra-shared-services" = { ou = "infrastructure", purpose = "private ca, golden images, patching" }
    "infra-ai-platform"     = { ou = "infrastructure", purpose = "inference gateway and agent templates" }
    "infra-observability"   = { ou = "infrastructure", purpose = "cross-account monitoring" }
  }
}

resource "aws_organizations_organizational_unit" "top" {
  for_each  = local.top_ous
  name      = each.value
  parent_id = local.root_id
}

resource "aws_organizations_organizational_unit" "workloads" {
  for_each  = local.workload_ous
  name      = each.value
  parent_id = aws_organizations_organizational_unit.top["workloads"].id
}

locals {
  ou_ids = merge(
    { security = local.security_ou_id },
    { for k, ou in aws_organizations_organizational_unit.top : k => ou.id },
    { for k, ou in aws_organizations_organizational_unit.workloads : "workloads_${k}" => ou.id },
  )
  ou_arns = merge(
    { for k, ou in aws_organizations_organizational_unit.top : k => ou.arn },
    { for k, ou in aws_organizations_organizational_unit.workloads : "workloads_${k}" => ou.arn },
  )
}

resource "aws_organizations_account" "platform" {
  for_each                   = local.platform_accounts
  name                       = each.key
  email                      = "aws+${each.key}@${var.email_domain}"
  parent_id                  = local.ou_ids[each.value.ou]
  iam_user_access_to_billing = "DENY"
  close_on_deletion          = false
  tags                       = { "purpose" = each.value.purpose }

  lifecycle {
    prevent_destroy = true
    ignore_changes  = [role_name]
  }
}

locals {
  account_ids = merge(local.core_accounts, { for k, a in aws_organizations_account.platform : k => a.id })

  # Delegated administrators, as in the account table in docs/spec/aws.md section 2.
  # Security services all go to sec-security-tooling (AWS SRA).
  delegated_admins = {
    "securityhub.amazonaws.com"                  = "sec-security-tooling"
    "guardduty.amazonaws.com"                    = "sec-security-tooling"
    "malware-protection.guardduty.amazonaws.com" = "sec-security-tooling"
    "inspector2.amazonaws.com"                   = "sec-security-tooling"
    "macie.amazonaws.com"                        = "sec-security-tooling"
    "detective.amazonaws.com"                    = "sec-security-tooling"
    "access-analyzer.amazonaws.com"              = "sec-security-tooling"
    "config.amazonaws.com"                       = "sec-security-tooling"
    "config-multiaccountsetup.amazonaws.com"     = "sec-security-tooling"
    "cloudtrail.amazonaws.com"                   = "sec-security-tooling"
    "fms.amazonaws.com"                          = "sec-security-tooling"
    "auditmanager.amazonaws.com"                 = "sec-security-tooling"
    "iam.amazonaws.com"                          = "sec-security-tooling"
    "securitylake.amazonaws.com"                 = "sec-log-archive"
    "backup.amazonaws.com"                       = "sec-backup-admin"
    "sso.amazonaws.com"                          = "infra-identity"
    "ipam.amazonaws.com"                         = "infra-network"
    "networkmanager.amazonaws.com"               = "infra-network"
    "ssm.amazonaws.com"                          = "infra-shared-services"
  }
}

resource "aws_organizations_delegated_administrator" "this" {
  for_each          = local.delegated_admins
  service_principal = each.key
  account_id        = local.account_ids[each.value]
}
