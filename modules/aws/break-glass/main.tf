# Two emergency users that don't depend on Entra, and a break-glass role in every account that
# only they can assume, with MFA. Any use raises an alarm to the security team (docs/spec/identity.md 5).
data "aws_caller_identity" "current" {}
data "aws_partition" "current" {}

locals {
  mgmt_account = data.aws_caller_identity.current.account_id
  user_arns    = [for u in var.user_names : "arn:${data.aws_partition.current.partition}:iam::${local.mgmt_account}:user/${u}"]

  template = {
    AWSTemplateFormatVersion = "2010-09-09"
    Description              = "Break-glass role and alarm forwarding (landing-zones)"
    Resources = {
      BreakGlassRole = {
        Type = "AWS::IAM::Role"
        Properties = {
          RoleName           = var.role_name
          MaxSessionDuration = var.max_session_seconds
          ManagedPolicyArns  = ["arn:${data.aws_partition.current.partition}:iam::aws:policy/AdministratorAccess"]
          AssumeRolePolicyDocument = {
            Version = "2012-10-17"
            Statement = [{
              Effect    = "Allow"
              Principal = { AWS = local.user_arns }
              Action    = "sts:AssumeRole"
              Condition = { Bool = { "aws:MultiFactorAuthPresent" = "true" } }
            }]
          }
        }
      }
      ForwardRole = {
        Type = "AWS::IAM::Role"
        Properties = {
          AssumeRolePolicyDocument = {
            Version   = "2012-10-17"
            Statement = [{ Effect = "Allow", Principal = { Service = "events.amazonaws.com" }, Action = "sts:AssumeRole" }]
          }
          Policies = [{
            PolicyName = "put-events"
            PolicyDocument = {
              Version   = "2012-10-17"
              Statement = [{ Effect = "Allow", Action = "events:PutEvents", Resource = "arn:${data.aws_partition.current.partition}:events:*:${var.security_account_id}:event-bus/break-glass" }]
            }
          }]
        }
      }
      BreakGlassUse = {
        Type = "AWS::Events::Rule"
        Properties = {
          Description  = "Forward break-glass role use to sec-security-tooling"
          EventPattern = local.assume_pattern
          Targets = [{
            Id      = "security"
            Arn     = { "Fn::Sub" = "arn:$${AWS::Partition}:events:$${AWS::Region}:${var.security_account_id}:event-bus/break-glass" }
            RoleArn = { "Fn::GetAtt" = ["ForwardRole", "Arn"] }
          }]
        }
      }
    }
  }

  assume_pattern = {
    source        = ["aws.sts"]
    "detail-type" = ["AWS API Call via CloudTrail"]
    detail = {
      eventName         = ["AssumeRole"]
      requestParameters = { roleArn = [{ wildcard = "*:role/${var.role_name}" }] }
    }
  }
  login_pattern = {
    source        = ["aws.signin"]
    "detail-type" = ["AWS Console Sign In via CloudTrail"]
    detail        = { userIdentity = { userName = var.user_names } }
  }
}

resource "aws_iam_user" "break_glass" {
  for_each      = toset(var.user_names)
  name          = each.value
  force_destroy = false
  tags          = { "break-glass" = "true" }
}

# Users may only assume the break-glass role, and only with MFA. No access keys are created. The FIDO2 keys are
# registered by hand in the console (the IAM API can't), so the users can't change their own MFA devices.
resource "aws_iam_user_policy" "break_glass" {
  for_each = aws_iam_user.break_glass
  name     = "assume-break-glass-only"
  user     = each.value.name
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid       = "AssumeBreakGlassWithMfa"
        Effect    = "Allow"
        Action    = "sts:AssumeRole"
        Resource  = "arn:${data.aws_partition.current.partition}:iam::*:role/${var.role_name}"
        Condition = { Bool = { "aws:MultiFactorAuthPresent" = "true" } }
      },
      {
        Sid       = "DenyEverythingWithoutMfa"
        Effect    = "Deny"
        Action    = "*"
        Resource  = "*"
        Condition = { BoolIfExists = { "aws:MultiFactorAuthPresent" = "false" } }
      },
      {
        Sid      = "NoKeysOrMfaChanges"
        Effect   = "Deny"
        Action   = ["iam:CreateAccessKey", "iam:UpdateAccessKey", "iam:CreateVirtualMFADevice", "iam:EnableMFADevice", "iam:DeactivateMFADevice", "iam:DeleteVirtualMFADevice", "iam:ResyncMFADevice"]
        Resource = "*"
      }
    ]
  })
}

resource "aws_cloudformation_stack_set" "break_glass" {
  name             = "lz-break-glass"
  description      = "Break-glass role in every account, alarmed"
  permission_model = "SERVICE_MANAGED"
  call_as          = "SELF"
  capabilities     = ["CAPABILITY_NAMED_IAM"]
  template_body    = jsonencode(local.template)

  auto_deployment {
    enabled                          = true
    retain_stacks_on_account_removal = false
  }
  managed_execution {
    active = true
  }
  lifecycle {
    ignore_changes = [administration_role_arn]
  }
}

resource "aws_cloudformation_stack_set_instance" "break_glass" {
  for_each                  = toset(var.regions)
  stack_set_name            = aws_cloudformation_stack_set.break_glass.name
  stack_set_instance_region = each.value
  deployment_targets {
    organizational_unit_ids = var.target_ou_ids
  }
}

# Sign-ins by the break-glass users in the management account alarm too.
resource "aws_cloudwatch_event_rule" "login" {
  name          = "lz-break-glass-console-login"
  description   = "Break-glass user signed in"
  event_pattern = jsonencode(local.login_pattern)
}

# EventBridge can't publish to a topic on the AWS-managed key, so the topic uses a key that lets it in.
resource "aws_kms_key" "alarm" {
  description             = "Break-glass alarm topic"
  enable_key_rotation     = true
  deletion_window_in_days = 30
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      { Sid = "Root", Effect = "Allow", Principal = { AWS = "arn:${data.aws_partition.current.partition}:iam::${local.mgmt_account}:root" }, Action = "kms:*", Resource = "*" },
      { Sid = "EventBridge", Effect = "Allow", Principal = { Service = "events.amazonaws.com" }, Action = ["kms:Decrypt", "kms:GenerateDataKey*"], Resource = "*", Condition = { StringEquals = { "aws:SourceAccount" = local.mgmt_account } } },
    ]
  })
}

resource "aws_sns_topic" "alarm" {
  name              = "lz-break-glass-alarm"
  kms_master_key_id = aws_kms_key.alarm.arn
}

resource "aws_sns_topic_policy" "alarm" {
  arn = aws_sns_topic.alarm.arn
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Sid       = "EventBridgePublishes"
      Effect    = "Allow"
      Principal = { Service = "events.amazonaws.com" }
      Action    = "sns:Publish"
      Resource  = aws_sns_topic.alarm.arn
      Condition = { ArnEquals = { "aws:SourceArn" = aws_cloudwatch_event_rule.login.arn } }
    }]
  })
}

resource "aws_sns_topic_subscription" "alarm" {
  topic_arn = aws_sns_topic.alarm.arn
  protocol  = "email"
  endpoint  = var.alert_email
}

resource "aws_cloudwatch_event_target" "login" {
  rule = aws_cloudwatch_event_rule.login.name
  arn  = aws_sns_topic.alarm.arn
}
