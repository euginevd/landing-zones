# One region's slice of the log archive in sec-log-archive: a locked bucket for VPC flow logs,
# DNS query logs and load balancer and CloudFront access logs, and Amazon Security Lake
# collecting logs and findings in OCSF so Sentinel and Wiz can read AWS next to Azure and GCP.
locals {
  bucket_name = "lz-log-archive-${var.region_code}-${var.account_id}"

  # Log groups CloudWatch copies here from regions with no archive of their own (decision 0084).
  central_log_group_prefix = "/lz/central"
  central_key_statements = length(var.central_for_regions) == 0 ? [] : [{
    Sid       = "CentralLogGroups"
    Effect    = "Allow"
    Principal = { Service = "logs.${var.region}.amazonaws.com" }
    Action    = ["kms:Encrypt", "kms:Decrypt", "kms:ReEncrypt*", "kms:GenerateDataKey*", "kms:DescribeKey"]
    Resource  = "*"
    Condition = { ArnLike = { "kms:EncryptionContext:aws:logs:arn" = "arn:aws:logs:${var.region}:${var.account_id}:log-group:${local.central_log_group_prefix}/*" } }
  }]
}

resource "aws_kms_key" "logs" {
  region                  = var.region
  description             = "Log archive (${var.region_code})"
  enable_key_rotation     = true
  deletion_window_in_days = 30
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = concat([
      {
        Sid       = "Root"
        Effect    = "Allow"
        Principal = { AWS = "arn:aws:iam::${var.account_id}:root" }
        Action    = "kms:*"
        Resource  = "*"
      },
      {
        Sid       = "LogDelivery"
        Effect    = "Allow"
        Principal = { Service = ["delivery.logs.amazonaws.com", "route53.amazonaws.com", "cloudfront.amazonaws.com", "bedrock.amazonaws.com"] }
        Action    = ["kms:GenerateDataKey*", "kms:Decrypt", "kms:Encrypt"]
        Resource  = "*"
        Condition = { StringEquals = { "aws:SourceOrgID" = var.org_id } }
      }
    ], local.central_key_statements, local.guardduty_key_statements, local.sentinel_key_statements)
  })
  # CloudWatch Logs only uses a customer key for its copies when the key carries this tag.
  tags = length(var.central_for_regions) == 0 ? null : { LogsManaged = "true" }
}

resource "aws_s3_bucket" "logs" {
  region              = var.region
  bucket              = local.bucket_name
  object_lock_enabled = true
  force_destroy       = false
}

resource "aws_s3_bucket_object_lock_configuration" "logs" {
  region = var.region
  bucket = aws_s3_bucket.logs.bucket
  rule {
    default_retention {
      mode  = "COMPLIANCE"
      years = var.retention_years
    }
  }
}

resource "aws_s3_bucket_versioning" "logs" {
  region = var.region
  bucket = aws_s3_bucket.logs.bucket
  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "logs" {
  region = var.region
  bucket = aws_s3_bucket.logs.bucket
  rule {
    bucket_key_enabled = true
    apply_server_side_encryption_by_default {
      sse_algorithm     = "aws:kms"
      kms_master_key_id = aws_kms_key.logs.arn
    }
  }
}

resource "aws_s3_bucket_public_access_block" "logs" {
  region                  = var.region
  bucket                  = aws_s3_bucket.logs.bucket
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_lifecycle_configuration" "logs" {
  region = var.region
  bucket = aws_s3_bucket.logs.bucket
  rule {
    id     = "archive"
    status = "Enabled"
    filter {}
    abort_incomplete_multipart_upload {
      days_after_initiation = 7
    }
    transition {
      days          = 90
      storage_class = "GLACIER_IR"
    }
    transition {
      days          = 365
      storage_class = "DEEP_ARCHIVE"
    }
    expiration {
      days = 365 * var.retention_years + 2
    }
  }
}

resource "aws_s3_bucket_policy" "logs" {
  region = var.region
  bucket = aws_s3_bucket.logs.bucket
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = concat([
      {
        Sid       = "LogDeliveryWrite"
        Effect    = "Allow"
        Principal = { Service = ["delivery.logs.amazonaws.com", "logging.s3.amazonaws.com", "bedrock.amazonaws.com"] }
        Action    = "s3:PutObject"
        Resource  = "${aws_s3_bucket.logs.arn}/*"
        Condition = { StringEquals = { "aws:SourceOrgID" = var.org_id } }
      },
      {
        Sid       = "LogDeliveryAclCheck"
        Effect    = "Allow"
        Principal = { Service = "delivery.logs.amazonaws.com" }
        Action    = ["s3:GetBucketAcl", "s3:ListBucket"]
        Resource  = aws_s3_bucket.logs.arn
        Condition = { StringEquals = { "aws:SourceOrgID" = var.org_id } }
      },
      {
        Sid       = "DenyInsecureTransport"
        Effect    = "Deny"
        Principal = "*"
        Action    = "s3:*"
        Resource  = [aws_s3_bucket.logs.arn, "${aws_s3_bucket.logs.arn}/*"]
        Condition = { Bool = { "aws:SecureTransport" = "false" } }
      }
    ], local.guardduty_bucket_statements)
  })
}

resource "aws_securitylake_data_lake" "this" {
  region                      = var.region
  meta_store_manager_role_arn = var.meta_store_manager_role_arn
  configuration {
    region                   = var.region
    encryption_configuration = [{ kms_key_id = aws_kms_key.logs.arn }]
    lifecycle_configuration {
      transition {
        days          = 90
        storage_class = "GLACIER_IR"
      }
      expiration {
        days = var.security_lake_retention_days
      }
    }
    dynamic "replication_configuration" {
      for_each = length(var.replicate_to) > 0 ? [1] : []
      content {
        regions  = var.replicate_to
        role_arn = var.replication_role_arn
      }
    }
  }
}

# Accounts left unset means every account in the org, including ones vended later.
resource "aws_securitylake_aws_log_source" "this" {
  for_each = toset(var.security_lake_sources)
  region   = var.region
  source {
    source_name    = each.value
    source_version = var.security_lake_source_version
    regions        = [var.region]
  }
  depends_on = [aws_securitylake_data_lake.this]
}
