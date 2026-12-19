# Layer 00: run once by hand from the management account (docs/spec/aws.md section 1).
# Creates the organisation, the Control Tower landing zone 4.0 and its shared accounts,
# the state bucket, and the plan and deploy roles trusted through GitHub OIDC.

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

locals {
  # Every policy type AWS Organizations offers as of December 2026 (docs/spec/aws.md 5.1).
  policy_types = [
    "SERVICE_CONTROL_POLICY",
    "RESOURCE_CONTROL_POLICY",
    "DECLARATIVE_POLICY_EC2",
    "TAG_POLICY",
    "BACKUP_POLICY",
    "AISERVICES_OPT_OUT_POLICY",
    "SECURITYHUB_POLICY",
    "INSPECTOR_POLICY",
    "BEDROCK_POLICY",
    "S3_POLICY",
    "UPGRADE_ROLLOUT_POLICY",
    "CHATBOT_POLICY",
  ]
  service_principals = [
    "account.amazonaws.com",
    "backup.amazonaws.com",
    "bedrock.amazonaws.com",
    "cloudtrail.amazonaws.com",
    "config.amazonaws.com",
    "config-multiaccountsetup.amazonaws.com",
    "controltower.amazonaws.com",
    "detective.amazonaws.com",
    "fms.amazonaws.com",
    "guardduty.amazonaws.com",
    "iam.amazonaws.com",
    "inspector2.amazonaws.com",
    "ipam.amazonaws.com",
    "macie.amazonaws.com",
    "malware-protection.guardduty.amazonaws.com",
    "member.org.stacksets.cloudformation.amazonaws.com",
    "networkmanager.amazonaws.com",
    "ram.amazonaws.com",
    "securityhub.amazonaws.com",
    "securitylake.amazonaws.com",
    "servicecatalog.amazonaws.com",
    "sso.amazonaws.com",
    "ssm.amazonaws.com",
    "access-analyzer.amazonaws.com",
    "auditmanager.amazonaws.com",
    "reporting.trustedadvisor.amazonaws.com",
    "tagpolicies.tag.amazonaws.com",
  ]
  # Shared accounts Control Tower needs before the landing zone exists.
  core_accounts = {
    "sec-log-archive"      = "Log Archive: org CloudTrail, Config, flow logs, Security Lake"
    "sec-security-tooling" = "Audit: delegated admin for every security service"
    "sec-backup-vault"     = "Central backup vaults with Vault Lock"
    "sec-backup-admin"     = "AWS Backup delegated admin"
  }
}

resource "aws_organizations_organization" "this" {
  feature_set                   = "ALL"
  aws_service_access_principals = local.service_principals
  enabled_policy_types          = local.policy_types
}

# The Security OU is created here, not in layer 10, because Control Tower needs it (and the
# accounts in it) before the landing zone exists. Control Tower adopts it by name.
resource "aws_organizations_organizational_unit" "security" {
  name      = "Security"
  parent_id = aws_organizations_organization.this.roots[0].id
}

resource "aws_organizations_account" "core" {
  for_each                   = local.core_accounts
  name                       = each.key
  parent_id                  = aws_organizations_organizational_unit.security.id
  email                      = "aws+${each.key}@${var.email_domain}"
  iam_user_access_to_billing = "DENY"
  close_on_deletion          = false
  tags                       = { "purpose" = lower(replace(each.value, "/[^A-Za-z0-9 -]/", "")) }

  lifecycle {
    prevent_destroy = true
    ignore_changes  = [role_name]
  }
  depends_on = [aws_organizations_organization.this]
}

module "state" {
  source                 = "../../../modules/aws/state-backend"
  bucket_name            = var.state_bucket_name
  admin_role_arns        = [module.pipeline.deploy_role_arn]
  state_reader_role_arns = [module.pipeline.plan_role_arn, module.pipeline.deploy_role_arn]
}

module "pipeline" {
  source            = "../../../modules/aws/github-oidc-roles"
  github_repository = var.github_repository
  name_prefix       = "lz"
  state_bucket_arn  = "arn:aws:s3:::${var.state_bucket_name}"
  plan_policy_arns = [
    "arn:aws:iam::aws:policy/ReadOnlyAccess",
    "arn:aws:iam::aws:policy/AWSOrganizationsReadOnlyAccess",
  ]
}
