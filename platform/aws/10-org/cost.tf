# Cost (docs/spec/aws.md section 12): tags active for billing, spend split by cost centre, anomaly alerts and CUR 2.0.

data "aws_caller_identity" "this" {}

locals {
  cost_tags  = ["app-code", "environment", "owner", "company", "cost-centre", "data-classification", "criticality"]
  cur_bucket = "reef-lz-cur-${data.aws_caller_identity.this.account_id}"
}

resource "aws_ce_cost_allocation_tag" "this" {
  for_each = toset(local.cost_tags)
  tag_key  = each.value
  status   = "Active"
}

resource "aws_ce_cost_category" "cost_centre" {
  name          = "cost-centre"
  rule_version  = "CostCategoryExpression.v1"
  default_value = "unallocated"
  rule {
    type = "INHERITED_VALUE"
    inherited_value {
      dimension_name = "TAG"
      dimension_key  = "cost-centre"
    }
  }
  depends_on = [aws_ce_cost_allocation_tag.this]
}

# Spend per company in the group (decision 0068); platform accounts land under group.
resource "aws_ce_cost_category" "company" {
  name          = "company"
  rule_version  = "CostCategoryExpression.v1"
  default_value = "unallocated"
  rule {
    type = "INHERITED_VALUE"
    inherited_value {
      dimension_name = "TAG"
      dimension_key  = "company"
    }
  }
  depends_on = [aws_ce_cost_allocation_tag.this]
}

resource "aws_ce_anomaly_monitor" "services" {
  name              = "lz-services"
  monitor_type      = "DIMENSIONAL"
  monitor_dimension = "SERVICE"
}

resource "aws_ce_anomaly_subscription" "finops" {
  name             = "lz-finops"
  frequency        = "DAILY"
  monitor_arn_list = [aws_ce_anomaly_monitor.services.arn]
  subscriber {
    type    = "EMAIL"
    address = var.finops_email
  }
  threshold_expression {
    dimension {
      key           = "ANOMALY_TOTAL_IMPACT_ABSOLUTE"
      match_options = ["GREATER_THAN_OR_EQUAL"]
      values        = ["500"]
    }
  }
}

resource "aws_budgets_budget" "org" {
  name         = "lz-organisation-monthly"
  budget_type  = "COST"
  limit_amount = tostring(var.org_monthly_budget_usd)
  limit_unit   = "USD"
  time_unit    = "MONTHLY"
  dynamic "notification" {
    for_each = { forecast-80 = { t = 80, type = "FORECASTED" }, actual-100 = { t = 100, type = "ACTUAL" } }
    content {
      comparison_operator        = "GREATER_THAN"
      threshold                  = notification.value.t
      threshold_type             = "PERCENTAGE"
      notification_type          = notification.value.type
      subscriber_email_addresses = [var.finops_email]
    }
  }
}

resource "aws_s3_bucket" "cur" {
  bucket = local.cur_bucket
}

resource "aws_s3_bucket_versioning" "cur" {
  bucket = aws_s3_bucket.cur.bucket
  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_public_access_block" "cur" {
  bucket                  = aws_s3_bucket.cur.bucket
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_policy" "cur" {
  bucket = aws_s3_bucket.cur.bucket
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid       = "DataExportsWrite"
        Effect    = "Allow"
        Principal = { Service = ["bcm-data-exports.amazonaws.com", "billingreports.amazonaws.com"] }
        Action    = ["s3:PutObject", "s3:GetBucketPolicy"]
        Resource  = [aws_s3_bucket.cur.arn, "${aws_s3_bucket.cur.arn}/*"]
        Condition = { StringLike = { "aws:SourceAccount" = data.aws_caller_identity.this.account_id } }
      },
      {
        Sid       = "DenyInsecureTransport"
        Effect    = "Deny"
        Principal = "*"
        Action    = "s3:*"
        Resource  = [aws_s3_bucket.cur.arn, "${aws_s3_bucket.cur.arn}/*"]
        Condition = { Bool = { "aws:SecureTransport" = "false" } }
      },
    ]
  })
}

resource "aws_bcmdataexports_export" "cur" {
  export {
    name        = "lz-cur2"
    description = "Cost and usage report 2.0, hourly, with resource IDs and cost-centre split"
    data_query {
      query_statement = "SELECT * FROM COST_AND_USAGE_REPORT"
      table_configurations = {
        COST_AND_USAGE_REPORT = {
          TIME_GRANULARITY                      = "HOURLY"
          INCLUDE_RESOURCES                     = "TRUE"
          INCLUDE_MANUAL_DISCOUNT_COMPATIBILITY = "FALSE"
          INCLUDE_SPLIT_COST_ALLOCATION_DATA    = "TRUE"
        }
      }
    }
    destination_configurations {
      s3_destination {
        s3_bucket = aws_s3_bucket.cur.bucket
        s3_prefix = "cur2"
        s3_region = var.home_region
        s3_output_configurations {
          overwrite   = "OVERWRITE_REPORT"
          format      = "PARQUET"
          compression = "PARQUET"
          output_type = "CUSTOM"
        }
      }
    }
    refresh_cadence {
      frequency = "SYNCHRONOUS"
    }
  }
  depends_on = [aws_s3_bucket_policy.cur]
}
