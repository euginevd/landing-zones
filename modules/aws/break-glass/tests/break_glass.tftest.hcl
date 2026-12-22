mock_provider "aws" {
  source = "../../../tests/modules/mocks/aws"
}

variables {
  target_ou_ids       = ["r-abcd"]
  regions             = ["ap-southeast-2", "ap-southeast-4", "ap-southeast-1"]
  security_account_id = "200000000002"
  alert_email         = "security-alerts@reef.example.com"
}

run "break_glass" {
  command = apply
  assert {
    condition     = length(aws_iam_user.break_glass) == 2
    error_message = "Two break-glass users."
  }
  assert {
    condition     = jsondecode(aws_cloudformation_stack_set.break_glass.template_body).Resources.BreakGlassRole.Properties.AssumeRolePolicyDocument.Statement[0].Condition.Bool["aws:MultiFactorAuthPresent"] == "true"
    error_message = "Break-glass role needs MFA."
  }
  assert {
    condition     = length(jsondecode(aws_cloudformation_stack_set.break_glass.template_body).Resources.BreakGlassRole.Properties.AssumeRolePolicyDocument.Statement[0].Principal.AWS) == 2
    error_message = "Only the two break-glass users may assume the role."
  }
  assert {
    condition = alltrue([for u in aws_iam_user_policy.break_glass : anytrue([for st in jsondecode(u.policy).Statement :
    st.Effect == "Deny" && st.Action == "*" && try(st.Condition.BoolIfExists["aws:MultiFactorAuthPresent"], "") == "false"])])
    error_message = "Break-glass users can do nothing without MFA."
  }
  assert {
    condition = alltrue([for u in aws_iam_user_policy.break_glass : anytrue([for st in jsondecode(u.policy).Statement :
    try(st.Effect == "Deny" && st.Condition == null, true) && try(length(setsubtract(["iam:CreateAccessKey", "iam:EnableMFADevice", "iam:DeactivateMFADevice"], st.Action)) == 0, false)])])
    error_message = "Break-glass users can't create access keys or change their own MFA keys."
  }
  assert {
    condition     = length(aws_cloudformation_stack_set_instance.break_glass) == 3
    error_message = "Alarms must cover all three regions."
  }
  assert {
    condition     = aws_sns_topic_subscription.alarm.endpoint == "security-alerts@reef.example.com"
    error_message = "Alarm goes to the security team."
  }
  assert {
    condition     = jsondecode(aws_sns_topic_policy.alarm.policy).Statement[0].Principal.Service == "events.amazonaws.com" && jsondecode(aws_kms_key.alarm.policy).Statement[1].Principal.Service == "events.amazonaws.com"
    error_message = "EventBridge must be able to publish to the encrypted alarm topic."
  }
}

run "exactly_two_users" {
  command = plan
  variables {
    user_names = ["only-one"]
  }
  expect_failures = [var.user_names]
}
