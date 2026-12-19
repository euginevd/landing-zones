# Layer 20: IAM Identity Center federated with Entra ID, permission sets per platform group,
# centralised root access management, break-glass and (phase two) Managed Microsoft AD.
# docs/spec/aws.md section 3 and docs/spec/identity.md.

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

data "terraform_remote_state" "org" {
  backend = "s3"
  config = {
    bucket       = var.state_bucket
    key          = "platform/aws/10-org.tfstate"
    region       = var.home_region
    use_lockfile = true
  }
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
  account_ids = data.terraform_remote_state.org.outputs.account_ids
  ou_ids      = data.terraform_remote_state.org.outputs.ou_ids
  root_id     = data.terraform_remote_state.bootstrap.outputs.root_id

  # Permission set per platform group. Writes outside Sandbox are still blocked by the GR-05 SCP:
  # these sets give people visibility and support actions, never click ops.
  permission_sets = {
    "lz-platform-admin" = { group = "cld-platform-admin", session = var.admin_session, policies = ["AdministratorAccess"], description = "Platform engineers, just in time through PIM" }
    "lz-sre"            = { group = "cld-sre", session = var.admin_session, policies = ["ReadOnlyAccess", "AWSSupportAccess"], description = "SREs: operate and handle incidents" }
    "lz-cloudops"       = { group = "cld-cloudops", session = var.human_session, policies = ["ViewOnlyAccess", "AWSBillingReadOnlyAccess", "AWSSupportAccess"], description = "CloudOps: access, cost and support" }
    "lz-security"       = { group = "cld-security", session = var.admin_session, policies = ["SecurityAudit", "ReadOnlyAccess"], description = "Security engineering and SecOps" }
    "lz-auditor"        = { group = "cld-auditors", session = var.human_session, policies = ["SecurityAudit", "ViewOnlyAccess"], description = "Auditors and risk" }
    "lz-readonly"       = { group = null, session = var.human_session, policies = ["ViewOnlyAccess"], description = "Team members in their own accounts (assigned at vending)" }
  }
  # AWS managed policies under a path.
  policy_paths = {
    ViewOnlyAccess = "job-function/"
    SecurityAudit  = "job-function/"
  }
  attachments = merge([
    for ps, v in local.permission_sets : { for p in v.policies : "${ps}|${p}" => { ps = ps, policy = p } }
  ]...)
  # Platform groups get their permission set in every platform account.
  platform_assignments = merge([
    for ps, v in local.permission_sets : {
      for name, id in local.account_ids : "${ps}|${name}" => { ps = ps, group = v.group, account = id }
    } if v.group != null
  ]...)
}

# --- IAM Identity Center (in infra-identity, its delegated admin) ---

data "aws_ssoadmin_instances" "this" {
  provider = aws.identity
}

locals {
  instance_arn      = one(data.aws_ssoadmin_instances.this.arns)
  identity_store_id = one(data.aws_ssoadmin_instances.this.identity_store_ids)
}

# Replicated to Melbourne (Identity Center multi-Region), so people can sign in if Sydney is out.
resource "aws_ssoadmin_region" "melbourne" {
  provider     = aws.identity
  instance_arn = local.instance_arn
  region_name  = var.replica_region
}

# Multi-Region customer-managed key for Identity Center, replicated to Melbourne.
resource "aws_kms_key" "identity_center" {
  provider                = aws.identity
  description             = "IAM Identity Center customer-managed key"
  multi_region            = true
  enable_key_rotation     = true
  deletion_window_in_days = 30
}

resource "aws_kms_replica_key" "identity_center" {
  provider        = aws.identity
  region          = var.replica_region
  primary_key_arn = aws_kms_key.identity_center.arn
  description     = "IAM Identity Center key, Melbourne replica"
}

# Groups arrive from Entra through SCIM; look them up by name.
data "aws_identitystore_group" "platform" {
  provider          = aws.identity
  for_each          = toset([for v in local.permission_sets : v.group if v.group != null])
  identity_store_id = local.identity_store_id
  alternate_identifier {
    unique_attribute {
      attribute_path  = "DisplayName"
      attribute_value = each.value
    }
  }
}

resource "aws_ssoadmin_permission_set" "this" {
  provider         = aws.identity
  for_each         = local.permission_sets
  name             = each.key
  description      = each.value.description
  instance_arn     = local.instance_arn
  session_duration = each.value.session
}

resource "aws_ssoadmin_managed_policy_attachment" "this" {
  provider           = aws.identity
  for_each           = local.attachments
  instance_arn       = local.instance_arn
  permission_set_arn = aws_ssoadmin_permission_set.this[each.value.ps].arn
  managed_policy_arn = "arn:aws:iam::aws:policy/${lookup(local.policy_paths, each.value.policy, "")}${each.value.policy}"
}

resource "aws_ssoadmin_account_assignment" "platform" {
  provider           = aws.identity
  for_each           = local.platform_assignments
  instance_arn       = local.instance_arn
  permission_set_arn = aws_ssoadmin_permission_set.this[each.value.ps].arn
  principal_id       = data.aws_identitystore_group.platform[each.value.group].group_id
  principal_type     = "GROUP"
  target_id          = each.value.account
  target_type        = "AWS_ACCOUNT"
}

# --- Centralised root access management (management account) ---
# Member accounts hold no root credentials; privileged root tasks run as short root sessions
# from sec-security-tooling, the IAM delegated admin (set in layer 10).
resource "aws_iam_organizations_features" "root_access" {
  enabled_features = ["RootCredentialsManagement", "RootSessions"]
}

# --- Break-glass ---
module "break_glass" {
  source              = "../../../modules/aws/break-glass"
  target_ou_ids       = [local.root_id]
  regions             = var.governed_regions
  security_account_id = local.account_ids["sec-security-tooling"]
  alert_email         = var.security_alert_email
}
