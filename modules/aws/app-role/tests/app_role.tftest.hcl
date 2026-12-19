mock_provider "aws" {
  source = "../../../tests/modules/mocks/aws"
}

variables {
  prefix                   = "amla-dev"
  name                     = "agent-triage"
  assume_role_policy       = "{\"Version\":\"2012-10-17\",\"Statement\":[{\"Effect\":\"Allow\",\"Principal\":{\"Service\":\"bedrock-agentcore.amazonaws.com\"},\"Action\":\"sts:AssumeRole\"}]}"
  permissions_boundary_arn = "arn:aws:iam::111111111111:policy/amla-dev-boundary"
  inline_policies          = { invoke = "{\"Version\":\"2012-10-17\",\"Statement\":[]}" }
}

run "named_and_bounded" {
  command = apply

  assert {
    condition     = aws_iam_role.this.name == "amla-dev-agent-triage"
    error_message = "Roles are named prefix-name."
  }
  assert {
    condition     = aws_iam_role.this.permissions_boundary == "arn:aws:iam::111111111111:policy/amla-dev-boundary"
    error_message = "Every app role carries the vended boundary."
  }
  assert {
    condition     = aws_iam_role_policy.this["invoke"].role == "amla-dev-agent-triage"
    error_message = "Inline policies go on the role."
  }
}

run "no_boundary_is_refused" {
  command = plan
  variables {
    permissions_boundary_arn = ""
  }
  expect_failures = [var.permissions_boundary_arn]
}

run "another_accounts_boundary_is_refused" {
  command = plan
  variables {
    permissions_boundary_arn = "arn:aws:iam::111111111111:policy/doca-dev-boundary"
  }
  expect_failures = [aws_iam_role.this]
}

run "platform_role_names_are_refused" {
  command = plan
  variables {
    name = "deploy"
  }
  expect_failures = [var.name]
}

run "admin_managed_policies_are_refused" {
  command = plan
  variables {
    managed_policy_arns = ["arn:aws:iam::aws:policy/AdministratorAccess"]
  }
  expect_failures = [var.managed_policy_arns]
}

run "star_on_star_is_refused" {
  command = plan
  variables {
    inline_policies = { everything = "{\"Version\":\"2012-10-17\",\"Statement\":[{\"Effect\":\"Allow\",\"Action\":\"*\",\"Resource\":\"*\"}]}" }
  }
  expect_failures = [var.inline_policies]
}

run "narrow_policies_are_fine" {
  command = plan
  variables {
    managed_policy_arns = ["arn:aws:iam::aws:policy/service-role/AWSLambdaVPCAccessExecutionRole"]
    inline_policies     = { read = "{\"Version\":\"2012-10-17\",\"Statement\":[{\"Effect\":\"Allow\",\"Action\":[\"s3:GetObject\"],\"Resource\":\"*\"}]}" }
  }
}
