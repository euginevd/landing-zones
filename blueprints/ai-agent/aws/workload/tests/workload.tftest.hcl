mock_provider "aws" {
  source = "../../../../tests/modules/mocks/aws"
}
mock_provider "github" {}

override_data {
  target = data.terraform_remote_state.bootstrap
  values = {
    outputs = { core_account_ids = { "sec-log-archive" = "200000000001" } }
  }
}

override_data {
  target = data.terraform_remote_state.network[0]
  values = {
    outputs = {
      core = {
        env_pool_ids     = { "sydney-prod" = "ipam-pool-0mockprod", "sydney-nonprod" = "ipam-pool-0mocknonprod" }
        core_network_id  = "core-network-0mock0000000000001"
        core_network_arn = "arn:aws:networkmanager::200000000011:core-network/core-network-0mock0000000000001"
      }
      hub = { dns_profile_id = "rp-mocksydney" }
    }
  }
}

variables {
  account_name  = "amla-prod"
  repo          = "amla"
  github_owner  = "bank"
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

# Done when: one request file produces an enrolled account and a repo the team can deploy from.
run "repo_team_can_deploy_from" {
  command = apply

  assert {
    condition     = contains(output.repo_files, ".github/workflows/deploy.yml")
    error_message = "The team repo must get the deploy workflow."
  }
  assert {
    condition     = module.repo[0].repository == "amla"
    error_message = "Repo must be named after the app."
  }
  assert {
    condition     = output.deploy_role_arn != null
    error_message = "The account must have a deploy role for the repo."
  }
  assert {
    condition     = aws_backup_vault.local.name == "lz-local" && aws_backup_vault.local.region == "ap-southeast-2"
    error_message = "Each region gets the lz-local vault the backup policy writes to."
  }
}

run "secondary_region" {
  command = plan
  variables {
    region        = "melbourne"
    account_level = false
    owns_repo     = false
  }
  assert {
    condition     = length(module.baseline) == 0 && length(module.repo) == 0 && aws_backup_vault.local.region == "ap-southeast-4"
    error_message = "Secondary region folders only add regional pieces."
  }
}

# Done when (part): the account calls an approved model privately, through its own profile, with logs in Log Archive.
run "private_approved_model" {
  command = apply

  assert {
    condition     = endswith(aws_bedrock_inference_profile.app.model_source[0].copy_from, "inference-profile/au.anthropic.claude-sonnet-5-5")
    error_message = "The app's profile must copy an approved Australian inference profile."
  }
  assert {
    condition     = aws_bedrock_model_invocation_logging_configuration.this.logging_config[0].s3_config[0].bucket_name == "lz-log-archive-syd-200000000001"
    error_message = "Model invocations must be logged to Log Archive."
  }
  assert {
    condition     = aws_bedrockagentcore_gateway.this.authorizer_type == "AWS_IAM"
    error_message = "The tool gateway only takes signed calls from the account's own agents."
  }
}

# Step 13 done when (part): a DR test for one critical workload passes.
run "critical_workload_dr" {
  command = plan

  assert {
    condition     = output.dr.pattern == "active-active" && join(",", output.dr.regions) == "sydney,melbourne"
    error_message = "A critical prod workload runs active-active across Sydney and Melbourne."
  }
  assert {
    condition     = length(output.dr.regions) >= output.dr.min_regions
    error_message = "It must run in at least the tier's number of regions."
  }
  assert {
    condition     = aws_resiliencehub_resiliency_policy.this[0].policy[0].region[0].rpo == "5m"
    error_message = "Critical RPO is five minutes."
  }
  assert {
    condition = (aws_resiliencehubv2_policy.this[0].multi_region[0].rpo_in_minutes == 5 && aws_resiliencehubv2_policy.this[0].multi_region[0].disaster_recovery_approach == "ACTIVE_ACTIVE"
    && aws_resiliencehubv2_service.this[0].regions == toset(["ap-southeast-2", "ap-southeast-4"]))
    error_message = "Resilience Hub assesses the critical workload against its tier's RTO and RPO in both regions."
  }
  assert {
    condition     = one(one(aws_resiliencehubv2_input_source.tagged[0].resource_configuration).resource_tag).values == toset(["amla"])
    error_message = "Readiness finds the workload's resources by their app-code tag."
  }
}

run "standard_workload_has_no_readiness_service" {
  command = plan
  variables {
    backup_tier = "tier-standard"
    regions     = ["sydney"]
  }
  assert {
    condition     = length(aws_resiliencehubv2_service.this) == 0
    error_message = "Only critical and important workloads are registered for readiness checks."
  }
}

run "critical_prod_in_one_region_fails" {
  command = plan
  variables {
    regions = ["sydney"]
  }
  expect_failures = [aws_resiliencehub_resiliency_policy.this]
}

# No network block, no network: existing requests don't change.
run "no_vpc_by_default" {
  command = plan

  assert {
    condition     = length(module.vpc) == 0 && output.vpc_id == null && length(output.subnet_ids) == 0
    error_message = "A VPC is only built when the request asks for one."
  }
  assert {
    condition     = !contains(module.repo[0].variables, "VPC_ID")
    error_message = "Without a VPC the repo gets no network variables."
  }
}

# The VPC itself is tested in modules/aws/team-vpc; these check what the blueprint passes it and hands on.
run "vpc_for_a_critical_prod_app" {
  command = apply
  variables {
    network = { vpc = true, on_prem = true }
  }
  assert {
    condition     = local.segment == "prod" && length(output.subnet_ids) == 3
    error_message = "Critical workloads get three availability zones, and prod joins the prod segment."
  }
  assert {
    condition     = contains(module.repo[0].variables, "VPC_ID") && contains(module.repo[0].variables, "SUBNET_IDS_JSON")
    error_message = "The team repo gets the VPC and subnet IDs."
  }
  assert {
    condition     = join(",", local.network_routes) == "10.64.0.0/11,10.0.0.0/12,10.16.0.0/12,172.16.0.0/12"
    error_message = "onPrem adds the on-premises ranges."
  }
}

run "vpc_for_a_nonprod_app" {
  command = apply
  variables {
    account_name = "amla-test"
    environment  = "test"
    regions      = ["sydney"]
    backup_tier  = "tier-important"
    network      = { vpc = true }
  }
  assert {
    condition     = local.segment == "nonprod" && length(output.subnet_ids) == 2
    error_message = "Test shares the nonprod segment, and non-critical workloads get two availability zones."
  }
  assert {
    condition     = join(",", local.network_routes) == "10.64.0.0/11"
    error_message = "Without onPrem the VPC only reaches the AWS block."
  }
}

run "no_vpc_in_sandbox" {
  command = plan
  variables {
    environment = "sbx"
    network     = { vpc = true }
  }
  expect_failures = [var.network]
}

run "on_prem_needs_a_vpc" {
  command = plan
  variables {
    network = { on_prem = true }
  }
  expect_failures = [var.network]
}

run "no_internet_option" {
  command = plan
  variables {
    network = { vpc = true, internet = "egress" }
  }
  expect_failures = [var.network]
}

# Decision aws/0021: the team makes its own roles, only inside the vended boundary.
run "app_roles_inside_boundary" {
  command = apply

  assert {
    condition     = aws_iam_policy.boundary[0].name == "amla-prod-boundary" && contains(output.repo.variables, "PERMISSIONS_BOUNDARY_ARN")
    error_message = "The boundary is vended and handed to the team repo as PERMISSIONS_BOUNDARY_ARN."
  }
  assert {
    condition     = !anytrue([for s in jsondecode(aws_iam_policy.boundary[0].policy).Statement : s.Effect == "Allow" && anytrue([for a in flatten([s.Action]) : startswith(a, "iam:") && a != "iam:PassRole" || startswith(a, "sts:")])])
    error_message = "App roles get no IAM changes and can't assume other roles."
  }
  assert {
    condition = (
      jsondecode(aws_iam_role_policy.deploy_app_roles[0].policy).Statement[0].Resource == "arn:aws:iam::111111111111:role/amla-prod-*" &&
      jsondecode(aws_iam_role_policy.deploy_app_roles[0].policy).Statement[0].Condition.StringEquals["iam:PermissionsBoundary"] == aws_iam_policy.boundary[0].arn &&
      contains(jsondecode(aws_iam_role_policy.deploy_app_roles[0].policy).Statement[0].Action, "iam:CreateRole")
    )
    error_message = "The deploy role creates only amla-prod-* roles, and only with the boundary attached."
  }
  assert {
    condition = (
      jsondecode(aws_iam_role_policy.deploy_app_roles[0].policy).Statement[3].Effect == "Deny" &&
      contains(jsondecode(aws_iam_role_policy.deploy_app_roles[0].policy).Statement[3].Resource, "arn:aws:iam::111111111111:role/amla-prod-deploy") &&
      contains(jsondecode(aws_iam_role_policy.deploy_app_roles[0].policy).Statement[3].Resource, "arn:aws:iam::111111111111:policy/amla-prod-boundary") &&
      jsondecode(aws_iam_role_policy.deploy_app_roles[0].policy).Statement[5].Action == "iam:DeleteRolePermissionsBoundary"
    )
    error_message = "The deploy role can't change the platform's roles or the boundary, or take a boundary off."
  }
  assert {
    condition = (
      jsondecode(aws_iam_role_policy.deploy_app_roles[0].policy).Statement[4].Effect == "Deny" &&
      contains(jsondecode(aws_iam_role_policy.deploy_app_roles[0].policy).Statement[4].Condition.ArnLike["iam:PolicyARN"], "arn:aws:iam::aws:policy/AdministratorAccess")
    )
    error_message = "The deploy role must not attach AdministratorAccess or other broad managed policies."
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
      length(aws_iam_role_policy.gateway_policy_engine) == 0 && length(aws_iam_role_policy.deploy_policy_engine) == 0
    )
    error_message = "Each region gets its own engine and Transaction Search; the role policies come from the primary folder."
  }
}

run "decommission_detaches_and_strips_roles" {
  command = apply
  variables {
    network      = { vpc = true }
    decommission = "2099-01-01"
  }
  assert {
    condition     = length(module.vpc) == 1 && module.vpc[0].attachment_state == null
    error_message = "Decommissioning keeps the VPC but detaches it from the core network."
  }
  assert {
    condition     = local.retiring && !local.closing
    error_message = "Before the hold ends the account is retiring, not closing; the baseline then strips the repo's roles."
  }
}

run "vpc_goes_after_the_hold" {
  command = apply
  variables {
    network      = { vpc = true }
    decommission = "2026-01-01"
  }
  assert {
    condition     = length(module.vpc) == 0 && !contains(module.repo[0].variables, "VPC_ID")
    error_message = "After the hold the VPC is deleted, which returns its range to the IPAM pool."
  }
}
