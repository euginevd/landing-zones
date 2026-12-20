# Data platform blueprint, workload part: the shared base plus an S3 lake, Glue catalog and Athena workgroup, under the account's key.

locals {
  lake       = var.account_level
  bucket     = { for z in var.zones : z => "${var.account_name}-${z}-${module.base.account_id}" }
  databases  = { for z in var.zones : z => replace("${var.account_name}_${z}", "-", "_") }
  results    = "s3://${local.bucket[var.zones[length(var.zones) - 1]]}/athena-results/"
  repo_extra = local.lake ? { LAKE_BUCKETS_JSON = jsonencode(local.bucket), GLUE_DATABASES_JSON = jsonencode(local.databases), ATHENA_WORKGROUP = var.account_name } : {}
}

module "base" {
  source                 = "../../../base/aws/workload"
  account_name           = var.account_name
  repo                   = var.repo
  github_owner           = var.github_owner
  environment            = var.environment
  region                 = var.region
  regions                = var.regions
  account_level          = var.account_level
  owns_repo              = var.owns_repo
  first_environment      = var.first_environment
  environments           = var.environments
  tags                   = var.tags
  backup_tier            = var.backup_tier
  team_slug              = var.team_slug
  prod_reviewer_team_ids = var.prod_reviewer_team_ids
  template_values        = var.template_values
  state_bucket           = var.state_bucket
  home_region            = var.home_region
  network                = var.network
  decommission           = var.decommission
  hold_days              = var.hold_days
  boundary_actions       = ["s3:*", "glue:*", "athena:*", "lakeformation:GetDataAccess", "states:*", "lambda:*", "events:*", "sqs:*", "sns:*", "dynamodb:*", "kinesis:*", "firehose:*", "emr-serverless:*"]
  extra_repo_variables   = local.repo_extra
}

resource "aws_s3_bucket" "zone" {
  for_each = local.lake ? local.bucket : {}
  bucket   = each.value
  tags     = merge(var.tags, { zone = each.key, backup = var.backup_tier })
}

resource "aws_s3_bucket_ownership_controls" "zone" {
  for_each = aws_s3_bucket.zone
  bucket   = each.value.id
  rule {
    object_ownership = "BucketOwnerEnforced"
  }
}

resource "aws_s3_bucket_public_access_block" "zone" {
  for_each                = aws_s3_bucket.zone
  bucket                  = each.value.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_versioning" "zone" {
  for_each = aws_s3_bucket.zone
  bucket   = each.value.id
  versioning_configuration {
    status = "Enabled"
  }
}

# GR-04: the account's own key, with S3 Bucket Keys to keep KMS calls down.
resource "aws_s3_bucket_server_side_encryption_configuration" "zone" {
  for_each = aws_s3_bucket.zone
  bucket   = each.value.id
  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm     = "aws:kms"
      kms_master_key_id = module.base.kms_key_arn
    }
    bucket_key_enabled = true
  }
}

resource "aws_s3_bucket_policy" "zone" {
  for_each = aws_s3_bucket.zone
  bucket   = each.value.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid       = "TlsOnly"
        Effect    = "Deny"
        Principal = "*"
        Action    = "s3:*"
        Resource  = [each.value.arn, "${each.value.arn}/*"]
        Condition = { Bool = { "aws:SecureTransport" = "false" } }
      },
      {
        Sid       = "AccountKeyOnly"
        Effect    = "Deny"
        Principal = "*"
        Action    = "s3:PutObject"
        Resource  = "${each.value.arn}/*"
        Condition = { StringNotEqualsIfExists = { "s3:x-amz-server-side-encryption-aws-kms-key-id" = module.base.kms_key_arn } }
      },
    ]
  })
  depends_on = [aws_s3_bucket_public_access_block.zone]
}

resource "aws_glue_catalog_database" "zone" {
  for_each     = local.lake ? local.databases : {}
  name         = each.value
  location_uri = "s3://${local.bucket[each.key]}/"
  tags         = var.tags
}

resource "aws_athena_workgroup" "this" {
  count = local.lake ? 1 : 0
  name  = var.account_name
  configuration {
    enforce_workgroup_configuration    = true
    publish_cloudwatch_metrics_enabled = true
    result_configuration {
      output_location = local.results
      encryption_configuration {
        encryption_option = "SSE_KMS"
        kms_key_arn       = module.base.kms_key_arn
      }
    }
  }
  tags = var.tags
}
