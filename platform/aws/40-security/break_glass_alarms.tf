# Break-glass alarms (docs/spec/identity.md section 5): every account forwards use of the break-glass role to the
# break-glass event bus here (modules/aws/break-glass), in each region, and each bus emails the security team.

locals {
  alarm_regions = toset(var.regions)
}

resource "aws_cloudwatch_event_bus" "break_glass" {
  provider = aws.security
  for_each = local.alarm_regions
  region   = each.value
  name     = "break-glass"
}

resource "aws_cloudwatch_event_bus_policy" "break_glass" {
  provider       = aws.security
  for_each       = local.alarm_regions
  region         = each.value
  event_bus_name = aws_cloudwatch_event_bus.break_glass[each.value].name
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Sid       = "OrgForwardsBreakGlassUse"
      Effect    = "Allow"
      Principal = { AWS = "*" }
      Action    = "events:PutEvents"
      Resource  = aws_cloudwatch_event_bus.break_glass[each.value].arn
      Condition = { StringEquals = { "aws:PrincipalOrgID" = local.org_id } }
    }]
  })
}

resource "aws_cloudwatch_event_rule" "break_glass" {
  provider       = aws.security
  for_each       = local.alarm_regions
  region         = each.value
  name           = "lz-break-glass-role-used"
  description    = "Break-glass role assumed in any account"
  event_bus_name = aws_cloudwatch_event_bus.break_glass[each.value].name
  event_pattern  = jsonencode({ source = ["aws.sts"], "detail-type" = ["AWS API Call via CloudTrail"] })
}

resource "aws_cloudwatch_event_target" "break_glass" {
  provider       = aws.security
  for_each       = local.alarm_regions
  region         = each.value
  event_bus_name = aws_cloudwatch_event_bus.break_glass[each.value].name
  rule           = aws_cloudwatch_event_rule.break_glass[each.value].name
  arn            = aws_sns_topic.break_glass[each.value].arn
}

# EventBridge can't publish to a topic on the AWS-managed key, so the topics use a key that lets it in.
resource "aws_kms_key" "break_glass" {
  provider                = aws.security
  for_each                = local.alarm_regions
  region                  = each.value
  description             = "Break-glass alarm topic"
  enable_key_rotation     = true
  deletion_window_in_days = 30
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      { Sid = "Root", Effect = "Allow", Principal = { AWS = "arn:aws:iam::${local.account_ids["sec-security-tooling"]}:root" }, Action = "kms:*", Resource = "*" },
      { Sid = "EventBridge", Effect = "Allow", Principal = { Service = "events.amazonaws.com" }, Action = ["kms:Decrypt", "kms:GenerateDataKey*"], Resource = "*", Condition = { StringEquals = { "aws:SourceAccount" = local.account_ids["sec-security-tooling"] } } },
    ]
  })
}

resource "aws_sns_topic" "break_glass" {
  provider          = aws.security
  for_each          = local.alarm_regions
  region            = each.value
  name              = "lz-break-glass-alarm"
  kms_master_key_id = aws_kms_key.break_glass[each.value].arn
}

resource "aws_sns_topic_policy" "break_glass" {
  provider = aws.security
  for_each = local.alarm_regions
  region   = each.value
  arn      = aws_sns_topic.break_glass[each.value].arn
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Sid       = "EventBridgePublishes"
      Effect    = "Allow"
      Principal = { Service = "events.amazonaws.com" }
      Action    = "sns:Publish"
      Resource  = aws_sns_topic.break_glass[each.value].arn
      Condition = { ArnEquals = { "aws:SourceArn" = aws_cloudwatch_event_rule.break_glass[each.value].arn } }
    }]
  })
}

resource "aws_sns_topic_subscription" "break_glass" {
  provider  = aws.security
  for_each  = local.alarm_regions
  region    = each.value
  topic_arn = aws_sns_topic.break_glass[each.value].arn
  protocol  = "email"
  endpoint  = var.break_glass_alert_email
}
