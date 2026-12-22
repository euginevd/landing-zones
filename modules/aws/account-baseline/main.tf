# First baseline inside a new account: pipeline roles, state bucket, KMS key, API Gateway logging, and account-wide encryption and S3 defaults.

data "aws_caller_identity" "current" {}

locals {
  account_id = data.aws_caller_identity.current.account_id

  # IAM policies decide who in the account uses the key. CloudWatch Logs and Aurora DSQL call KMS as themselves, so the key names them, for this account's resources only.
  key_policy = { for r in var.regions : r => jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid       = "AccountRoot"
        Effect    = "Allow"
        Principal = { AWS = "arn:aws:iam::${local.account_id}:root" }
        Action    = "kms:*"
        Resource  = "*"
      },
      {
        Sid       = "LogGroups"
        Effect    = "Allow"
        Principal = { Service = "logs.${r}.amazonaws.com" }
        Action    = ["kms:Encrypt", "kms:Decrypt", "kms:ReEncrypt*", "kms:GenerateDataKey*", "kms:DescribeKey"]
        Resource  = "*"
        Condition = { ArnLike = { "kms:EncryptionContext:aws:logs:arn" = "arn:aws:logs:${r}:${local.account_id}:log-group:*" } }
      },
      {
        Sid       = "DsqlClusters"
        Effect    = "Allow"
        Principal = { Service = "dsql.amazonaws.com" }
        Action    = ["kms:Encrypt", "kms:Decrypt", "kms:ReEncrypt*", "kms:GenerateDataKey"]
        Resource  = "*"
        Condition = {
          StringLike = {
            "kms:EncryptionContext:aws:dsql:ClusterId" = "*"
            "aws:SourceArn"                            = "arn:aws:dsql:${r}:${local.account_id}:cluster/*"
          }
        }
      },
      {
        Sid       = "DsqlDescribe"
        Effect    = "Allow"
        Principal = { Service = "dsql.amazonaws.com" }
        Action    = "kms:DescribeKey"
        Resource  = "*"
        Condition = { StringLike = { "aws:SourceArn" = "arn:aws:dsql:${r}:${local.account_id}:cluster/*" } }
      },
    ]
  }) }
}

module "pipeline_roles" {
  source               = "../github-oidc-roles"
  github_repository    = var.github_repository
  name_prefix          = var.name
  create_oidc_provider = true
  deploy_subjects      = ["repo:${var.github_repository}:environment:${var.environment}"]
  deploy_policy_arns   = var.retired ? [] : var.deploy_policy_arns
  plan_policy_arns     = var.retired ? [] : ["arn:aws:iam::aws:policy/ReadOnlyAccess"]
  deploy_role_tags     = { lz-role-prefix = var.name }
  state_bucket_arn     = "arn:aws:s3:::${var.name}-tfstate"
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
  policy                  = local.key_policy[var.regions[0]]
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
  policy                  = local.key_policy[each.value]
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

# API Gateway writes access logs as one role per account and region, so a stage with logging fails until it's set.
resource "aws_iam_role" "api_gateway_logs" {
  name = "lz-apigateway-logs"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { Service = "apigateway.amazonaws.com" }
      Action    = "sts:AssumeRole"
    }]
  })
}

resource "aws_iam_role_policy_attachment" "api_gateway_logs" {
  role       = aws_iam_role.api_gateway_logs.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AmazonAPIGatewayPushToCloudWatchLogs"
}

resource "aws_api_gateway_account" "this" {
  for_each            = toset(var.regions)
  region              = each.value
  cloudwatch_role_arn = aws_iam_role.api_gateway_logs.arn
  depends_on          = [aws_iam_role_policy_attachment.api_gateway_logs]
}
