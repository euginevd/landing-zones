# First baseline inside a new account: pipeline roles, state bucket, KMS key, and account-wide encryption and S3 defaults.

module "pipeline_roles" {
  source               = "../github-oidc-roles"
  github_repository    = var.github_repository
  name_prefix          = var.name
  create_oidc_provider = true
  deploy_subjects      = ["repo:${var.github_repository}:environment:${var.environment}"]
  deploy_policy_arns   = var.retired ? [] : var.deploy_policy_arns
  plan_policy_arns     = var.retired ? [] : ["arn:aws:iam::aws:policy/ReadOnlyAccess"]
  deploy_role_tags     = { lz-role-prefix = var.name }
}

module "state" {
  source                 = "../state-backend"
  bucket_name            = "${var.name}-tfstate"
  state_reader_role_arns = [module.pipeline_roles.plan_role_arn, module.pipeline_roles.deploy_role_arn]
}

resource "aws_kms_key" "this" {
  region                  = var.regions[0]
  description             = "${var.name} workload key"
  multi_region            = length(var.regions) > 1
  enable_key_rotation     = true
  rotation_period_in_days = 365
  deletion_window_in_days = 30
}

resource "aws_kms_alias" "this" {
  region        = var.regions[0]
  name          = "alias/${var.name}"
  target_key_id = aws_kms_key.this.key_id
}

resource "aws_kms_replica_key" "this" {
  for_each                = toset(slice(var.regions, 1, length(var.regions)))
  region                  = each.value
  description             = "${var.name} workload key replica"
  primary_key_arn         = aws_kms_key.this.arn
  deletion_window_in_days = 30
}

resource "aws_kms_alias" "replica" {
  for_each      = aws_kms_replica_key.this
  region        = each.key
  name          = "alias/${var.name}"
  target_key_id = each.value.key_id
}

resource "aws_ebs_encryption_by_default" "this" {
  for_each = toset(var.regions)
  region   = each.value
  enabled  = true
}

resource "aws_ebs_default_kms_key" "this" {
  for_each = toset(var.regions)
  region   = each.value
  key_arn  = each.value == var.regions[0] ? aws_kms_key.this.arn : aws_kms_replica_key.this[each.value].arn
}

resource "aws_s3_account_public_access_block" "this" {
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}
