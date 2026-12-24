# Microsoft Sentinel's AWS S3 connector (decision 0040): S3 notifies one SQS queue per log type, and
# Sentinel assumes an OIDC_ role through Entra federation to read the queue and fetch the objects.
# Steps and IDs from learn.microsoft.com/azure/sentinel/connect-aws-configure-environment (commercial cloud).
locals {
  sentinel_on       = var.sentinel != null
  sentinel_issuer   = "sts.windows.net/33e01921-4d64-4f8c-a055-5bdaffd5e33d/"
  sentinel_audience = "api://1462b192-27f7-4cb9-8523-0f4ecb54b47e"
  sentinel_prefix_defaults = {
    vpc_flow  = "vpcflowlogs/"
    guardduty = "guardduty/"
  }

  # Log type => the bucket and prefix its queue is notified from. CloudTrail is opt-in and lives in
  # Control Tower's bucket, whose notifications this module doesn't own.
  sentinel_feeds = !local.sentinel_on ? {} : merge(
    { for t in var.sentinel.log_types : t => {
      bucket_arn = aws_s3_bucket.logs.arn
      prefix     = lookup(var.sentinel.prefixes, t, local.sentinel_prefix_defaults[t])
      local      = true
    } },
    var.sentinel.cloudtrail == null ? {} : { cloudtrail = {
      bucket_arn = var.sentinel.cloudtrail.bucket_arn
      prefix     = var.sentinel.cloudtrail.prefix
      local      = false
    } }
  )

  sentinel_provider_arn = !local.sentinel_on ? null : (
    var.sentinel.oidc_provider_arn != null ? var.sentinel.oidc_provider_arn : aws_iam_openid_connect_provider.sentinel[0].arn
  )

  # S3 needs the archive key to write to the encrypted queues; the connector's role decrypts through its own policy.
  sentinel_key_statements = !local.sentinel_on ? [] : [{
    Sid       = "S3NotificationsToEncryptedQueues"
    Effect    = "Allow"
    Principal = { Service = "s3.amazonaws.com" }
    Action    = ["kms:GenerateDataKey", "kms:Decrypt"]
    Resource  = "*"
    Condition = { StringEquals = { "aws:SourceAccount" = var.account_id } }
  }]

  # Detectors in this region, and in the regions this archive stands in for.
  guardduty_detectors = [for r in concat([var.region], var.central_for_regions) : "arn:aws:guardduty:${r}:${var.guardduty_account_id == null ? "" : var.guardduty_account_id}:detector/*"]

  guardduty_key_statements = var.guardduty_account_id == null ? [] : [{
    Sid       = "GuardDutyFindingsExport"
    Effect    = "Allow"
    Principal = { Service = "guardduty.amazonaws.com" }
    Action    = "kms:GenerateDataKey"
    Resource  = "*"
    Condition = {
      StringEquals = { "aws:SourceAccount" = var.guardduty_account_id }
      ArnLike      = { "aws:SourceArn" = local.guardduty_detectors }
    }
  }]

  guardduty_bucket_statements = var.guardduty_account_id == null ? [] : [
    {
      Sid       = "GuardDutyGetBucketLocation"
      Effect    = "Allow"
      Principal = { Service = "guardduty.amazonaws.com" }
      Action    = "s3:GetBucketLocation"
      Resource  = aws_s3_bucket.logs.arn
      Condition = {
        StringEquals = { "aws:SourceAccount" = var.guardduty_account_id }
        ArnLike      = { "aws:SourceArn" = local.guardduty_detectors }
      }
    },
    {
      Sid       = "GuardDutyPutFindings"
      Effect    = "Allow"
      Principal = { Service = "guardduty.amazonaws.com" }
      Action    = "s3:PutObject"
      Resource  = "${aws_s3_bucket.logs.arn}/guardduty/*"
      Condition = {
        StringEquals = { "aws:SourceAccount" = var.guardduty_account_id }
        ArnLike      = { "aws:SourceArn" = local.guardduty_detectors }
      }
    }
  ]
}

# One provider per account: pass oidc_provider_arn in other regions, or where Defender for Cloud already made one
# (then add the Sentinel audience to it rather than creating a second, as Microsoft's guide says).
resource "aws_iam_openid_connect_provider" "sentinel" {
  count           = local.sentinel_on && try(var.sentinel.oidc_provider_arn, null) == null ? 1 : 0
  url             = "https://${local.sentinel_issuer}"
  client_id_list  = [local.sentinel_audience]
  thumbprint_list = ["626d44e704d1ceabe3bf0d53397464ac8080142c"]
}

resource "aws_sqs_queue" "sentinel_dlq" {
  for_each                          = local.sentinel_feeds
  region                            = var.region
  name                              = "lz-sentinel-${var.region_code}-${replace(each.key, "_", "-")}-dlq"
  kms_master_key_id                 = aws_kms_key.logs.arn
  kms_data_key_reuse_period_seconds = 300
  message_retention_seconds         = 1209600
}

resource "aws_sqs_queue" "sentinel" {
  for_each                          = local.sentinel_feeds
  region                            = var.region
  name                              = "lz-sentinel-${var.region_code}-${replace(each.key, "_", "-")}"
  kms_master_key_id                 = aws_kms_key.logs.arn
  kms_data_key_reuse_period_seconds = 300
  message_retention_seconds         = 345600
  redrive_policy = jsonencode({
    deadLetterTargetArn = aws_sqs_queue.sentinel_dlq[each.key].arn
    maxReceiveCount     = 5
  })
}

resource "aws_sqs_queue_redrive_allow_policy" "sentinel_dlq" {
  for_each  = local.sentinel_feeds
  region    = var.region
  queue_url = aws_sqs_queue.sentinel_dlq[each.key].id
  redrive_allow_policy = jsonencode({
    redrivePermission = "byQueue"
    sourceQueueArns   = [aws_sqs_queue.sentinel[each.key].arn]
  })
}

# Only the feed's own bucket, in this account, may send.
resource "aws_sqs_queue_policy" "sentinel" {
  for_each  = local.sentinel_feeds
  region    = var.region
  queue_url = aws_sqs_queue.sentinel[each.key].id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid       = "S3Notifications"
        Effect    = "Allow"
        Principal = { Service = "s3.amazonaws.com" }
        Action    = "sqs:SendMessage"
        Resource  = aws_sqs_queue.sentinel[each.key].arn
        Condition = {
          ArnEquals    = { "aws:SourceArn" = each.value.bucket_arn }
          StringEquals = { "aws:SourceAccount" = var.account_id }
        }
      },
      {
        Sid       = "DenyInsecureTransport"
        Effect    = "Deny"
        Principal = "*"
        Action    = "sqs:*"
        Resource  = aws_sqs_queue.sentinel[each.key].arn
        Condition = { Bool = { "aws:SecureTransport" = "false" } }
      }
    ]
  })
}

resource "aws_s3_bucket_notification" "logs" {
  count  = length([for f in values(local.sentinel_feeds) : f if f.local]) > 0 ? 1 : 0
  region = var.region
  bucket = aws_s3_bucket.logs.bucket
  dynamic "queue" {
    for_each = { for k, f in local.sentinel_feeds : k => f if f.local }
    content {
      id            = "sentinel-${queue.key}"
      queue_arn     = aws_sqs_queue.sentinel[queue.key].arn
      events        = ["s3:ObjectCreated:*"]
      filter_prefix = queue.value.prefix
    }
  }
  depends_on = [aws_sqs_queue_policy.sentinel]
}

resource "aws_iam_role" "sentinel" {
  count       = local.sentinel_on ? 1 : 0
  name        = "OIDC_lz-sentinel-${var.region_code}"
  description = "Microsoft Sentinel AWS S3 connector, ${var.region_code}: reads the Sentinel queues and their log prefixes"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { Federated = local.sentinel_provider_arn }
      Action    = "sts:AssumeRoleWithWebIdentity"
      Condition = {
        StringEquals = {
          "${local.sentinel_issuer}:aud" = local.sentinel_audience
          "sts:RoleSessionName"          = "MicrosoftSentinel_${var.sentinel.workspace_id}"
        }
      }
    }]
  })
}

resource "aws_iam_role_policy" "sentinel" {
  count = local.sentinel_on ? 1 : 0
  name  = "sentinel-read"
  role  = aws_iam_role.sentinel[0].id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid      = "ReadFeedPrefixes"
        Effect   = "Allow"
        Action   = "s3:GetObject"
        Resource = [for f in values(local.sentinel_feeds) : "${f.bucket_arn}/${f.prefix}*"]
      },
      {
        Sid      = "DecryptFeeds"
        Effect   = "Allow"
        Action   = "kms:Decrypt"
        Resource = concat([aws_kms_key.logs.arn], var.sentinel.cloudtrail == null ? [] : [var.sentinel.cloudtrail.kms_key_arn])
      },
      {
        Sid      = "ReadFeedQueues"
        Effect   = "Allow"
        Action   = ["sqs:ReceiveMessage", "sqs:DeleteMessage", "sqs:ChangeMessageVisibility", "sqs:GetQueueUrl"]
        Resource = [for q in values(aws_sqs_queue.sentinel) : q.arn]
      }
    ]
  })
}
