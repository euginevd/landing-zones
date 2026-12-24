mock_provider "aws" {
  source = "../../../../tests/modules/mocks/aws"
}
mock_provider "github" {}

override_data {
  target = module.base.data.terraform_remote_state.bootstrap
  values = {
    outputs = { core_account_ids = { "sec-log-archive" = "200000000001" } }
  }
}

override_data {
  target = module.base.data.terraform_remote_state.network[0]
  values = {
    outputs = {
      core = {
        env_pool_ids     = { "sydney-prod" = "ipam-pool-0mockprod", "sydney-nonprod" = "ipam-pool-0mocknonprod" }
        core_network_id  = "core-network-0mock0000000000001"
        core_network_arn = "arn:aws:networkmanager::200000000011:core-network/core-network-0mock0000000000001"
      }
      hub = { dns_profile_id = "rp-mocksydney", execute_api_id = "vpce-mocksydney" }
    }
  }
}

variables {
  account_name  = "amla-prod"
  repo          = "amla"
  github_owner  = "reef"
  environment   = "prod"
  region        = "sydney"
  regions       = ["sydney", "melbourne"]
  account_level = true
  owns_repo     = true
  environments  = ["dev", "prod"]
  backup_tier   = "tier-critical"
  team_slug     = "amla"
  tags = {
    app-code            = "amla", environment = "prod", owner = "amla-owners", cost-centre = "cc-4521"
    data-classification = "restricted", criticality = "critical", repo = "amla", commit = "abc123"
  }
  template_values = {
    repo  = "amla", app = "amla", ticket = "RITM0012345"
    cloud = "aws", environments = "dev, prod", cost_centre = "cc-4521", data_class = "restricted"
  }
}
run "base_wired_up" {
  command = apply
  assert {
    condition     = output.deploy_role_arn != null && contains(output.repo_files, ".github/workflows/deploy.yml") && output.backup_vault == "lz-local"
    error_message = "The shared base vends the deploy role, repo and backup vault."
  }
  assert {
    condition     = length(setsubtract(["dsql:*", "textract:*"], module.base.boundary_actions)) == 0 && !anytrue([for a in module.base.boundary_actions : startswith(a, "cognito-idp:")])
    error_message = "App roles in prod can use Aurora DSQL and Textract, and can't set anyone's password."
  }
}

# Decision aws/0026: the team makes its own model profiles, and only with the account's cost tags.
run "team_model_profiles_carry_cost_tags" {
  command = apply

  assert {
    condition = alltrue([for key, value in { app-code = "amla", cost-centre = "cc-4521", environment = "prod" } : anytrue([
      for s in jsondecode(aws_iam_role_policy.deploy_model_profiles[0].policy).Statement :
      s.Effect == "Deny" && s.Action == "bedrock:CreateInferenceProfile" && s.Resource == "*" && jsonencode(s.Condition) == jsonencode({ StringNotEquals = { "aws:RequestTag/${key}" = value } })
    ])])
    error_message = "A profile with a missing or wrong app-code, cost-centre or environment tag must be refused."
  }
  assert {
    condition = length([for s in jsondecode(aws_iam_role_policy.deploy_model_profiles[0].policy).Statement :
      s if s.Action == "bedrock:TagResource" && try(length(s.Condition.StringNotEquals), 0) == 1 && try(values(s.Condition.Null)[0], "") == "false"
    ]) == 3
    error_message = "Each cost tag keeps its value once the profile exists, and an update to another tag still works."
  }
  assert {
    condition = one([for s in jsondecode(aws_iam_role_policy.deploy_model_profiles[0].policy).Statement :
      join(",", s.Condition["ForAnyValue:StringEquals"]["aws:TagKeys"]) if s.Action == "bedrock:UntagResource"
    ]) == "app-code,cost-centre,environment"
    error_message = "The cost tags can't be taken off a profile."
  }
  assert {
    condition     = aws_iam_role_policy.deploy_model_profiles[0].role == "amla-prod-deploy"
    error_message = "The rule sits on the deploy role, the only role that can make a profile (GR-05)."
  }
}

# Done when (part): model calls are logged to Log Archive, and the tool gateway is private to the account.
run "logs_and_private_gateway" {
  command = apply

  assert {
    condition     = aws_bedrock_model_invocation_logging_configuration.this.logging_config[0].s3_config[0].bucket_name == "lz-log-archive-syd-200000000001"
    error_message = "Model invocations must be logged to Log Archive."
  }
  assert {
    condition     = aws_bedrockagentcore_gateway.this.authorizer_type == "AWS_IAM"
    error_message = "The tool gateway only takes signed calls from the account's own agents."
  }
}

# Decision 0084: Bedrock only logs in its own region, so Singapore's calls go through CloudWatch to Sydney.
run "singapore_model_calls_are_copied_to_sydney" {
  command = plan
  variables {
    account_name = "amla-dev"
    environment  = "dev"
    backup_tier  = "tier-standard"
    region       = "singapore"
    regions      = ["singapore"]
    tags = {
      app-code            = "amla", environment = "dev", owner = "amla-owners", cost-centre = "cc-4521"
      data-classification = "internal", criticality = "critical", repo = "amla", commit = "abc123"
    }
  }
  assert {
    condition     = length(aws_bedrock_model_invocation_logging_configuration.this.logging_config[0].s3_config) == 0 && aws_bedrock_model_invocation_logging_configuration.this.logging_config[0].cloudwatch_config[0].log_group_name == "/lz/bedrock/amla-dev"
    error_message = "Singapore has no archive bucket for Bedrock to write to."
  }
  assert {
    condition     = aws_cloudwatch_log_group.model_calls[0].retention_in_days == 1
    error_message = "The Singapore copy is kept for the shortest time CloudWatch allows."
  }
  assert {
    condition     = local.log_bucket == "lz-log-archive-syd-200000000001"
    error_message = "Everything else goes straight to Sydney's archive."
  }
}

# Decision aws/0023: Cedar at the gateway in a platform-owned engine, and spans for online evaluation.
run "gateway_policy_engine" {
  command = apply

  assert {
    condition     = aws_bedrockagentcore_policy_engine.tools.name == "amla_prod_syd_tools_policy" && output.policy_engine_arn == aws_bedrockagentcore_policy_engine.tools.policy_engine_arn
    error_message = "The engine is named <app>_<env>_<region>_tools_policy, the name team repos look it up by."
  }
  assert {
    condition = (
      aws_bedrockagentcore_gateway.this.policy_engine_configuration[0].arn == aws_bedrockagentcore_policy_engine.tools.policy_engine_arn &&
      aws_bedrockagentcore_gateway.this.policy_engine_configuration[0].mode == "ENFORCE"
    )
    error_message = "The prod gateway uses the engine and refuses calls its policies don't permit."
  }
  assert {
    condition = (
      contains(jsondecode(aws_iam_role_policy.gateway_policy_engine[0].policy).Statement[1].Action, "bedrock-agentcore:AuthorizeAction") &&
      contains(jsondecode(aws_iam_role_policy.gateway_policy_engine[0].policy).Statement[1].Resource, "arn:aws:bedrock-agentcore:*:111111111111:policy-engine/amla_prod_*_tools_policy-*")
    )
    error_message = "The gateway role can ask this account's tools engines to authorise a call."
  }
  assert {
    condition = (
      jsondecode(aws_iam_role_policy.deploy_policy_engine[0].policy).Statement[0].Effect == "Deny" &&
      contains(jsondecode(aws_iam_role_policy.deploy_policy_engine[0].policy).Statement[0].Action, "bedrock-agentcore:UpdateGateway") &&
      contains(jsondecode(aws_iam_role_policy.deploy_policy_engine[0].policy).Statement[0].Resource, "arn:aws:bedrock-agentcore:*:111111111111:gateway/amla-prod-*-tools-*")
    )
    error_message = "The deploy role can't detach the engine from the gateway or relax its mode."
  }
}

run "gateway_policy_logs_outside_prod" {
  command = plan
  variables {
    account_name = "amla-dev"
    environment  = "dev"
  }
  assert {
    condition     = aws_bedrockagentcore_gateway.this.policy_engine_configuration[0].mode == "LOG_ONLY"
    error_message = "Dev and test log denials until the team has checked them."
  }
  assert {
    condition     = contains(module.base.boundary_actions, "cognito-idp:AdminSetUserPassword")
    error_message = "Test sign-in can set a password in dev and test."
  }
}

run "gateway_policy_mode_override" {
  command = plan
  variables {
    account_name        = "amla-dev"
    environment         = "dev"
    gateway_policy_mode = "ENFORCE"
  }
  assert {
    condition     = aws_bedrockagentcore_gateway.this.policy_engine_configuration[0].mode == "ENFORCE"
    error_message = "A tenant can enforce outside prod once dev shows no unexpected denials."
  }
}

run "gateway_policy_mode_checked" {
  command = plan
  variables {
    gateway_policy_mode = "OFF"
  }
  expect_failures = [var.gateway_policy_mode]
}

run "transaction_search" {
  command = apply

  assert {
    condition     = aws_xray_trace_segment_destination.this.destination == "CloudWatchLogs" && aws_xray_trace_segment_destination.this.region == "ap-southeast-2"
    error_message = "X-Ray sends spans to CloudWatch Logs, which is Transaction Search."
  }
  assert {
    condition = (
      jsondecode(aws_cloudwatch_log_resource_policy.transaction_search.policy_document).Statement[0].Principal.Service == "xray.amazonaws.com" &&
      contains(jsondecode(aws_cloudwatch_log_resource_policy.transaction_search.policy_document).Statement[0].Resource, "arn:aws:logs:ap-southeast-2:111111111111:log-group:aws/spans:*") &&
      jsondecode(aws_cloudwatch_log_resource_policy.transaction_search.policy_document).Statement[0].Condition.StringEquals["aws:SourceAccount"] == "111111111111"
    )
    error_message = "Only this account's X-Ray may write to aws/spans."
  }
  assert {
    condition     = aws_xray_indexing_rule.default.name == "Default" && aws_xray_indexing_rule.default.rule[0].probabilistic[0].desired_sampling_percentage == 1
    error_message = "Index 1% of spans by default, the free share."
  }
}

run "secondary_region_gets_its_own_engine_and_spans" {
  command = plan
  variables {
    region        = "melbourne"
    account_level = false
    owns_repo     = false
  }
  assert {
    condition = (
      aws_bedrockagentcore_policy_engine.tools.name == "amla_prod_mel_tools_policy" &&
      aws_xray_trace_segment_destination.this.region == "ap-southeast-4" &&
      length(aws_iam_role_policy.gateway_policy_engine) == 0 && length(aws_iam_role_policy.deploy_policy_engine) == 0 &&
      length(aws_iam_role_policy.deploy_model_profiles) == 0
    )
    error_message = "Each region gets its own engine and Transaction Search; the role policies come from the primary folder."
  }
}
