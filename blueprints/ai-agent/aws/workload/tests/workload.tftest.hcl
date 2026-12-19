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

variables {
  account_name  = "fincrime-aml-agents-prod"
  repo          = "fincrime-aml-agents"
  github_owner  = "arcvault"
  environment   = "prod"
  region        = "sydney"
  regions       = ["sydney", "melbourne"]
  account_level = true
  owns_repo     = true
  environments  = ["dev", "prod"]
  backup_tier   = "tier-critical"
  agents        = ["triage", "smr-drafter"]
  team_slug     = "fincrime-aml-agents"
  tags = {
    app        = "aml-agents", owner = "fincrime", cost-centre = "cc-4521", environment = "prod"
    data-class = "restricted", criticality = "critical", repo = "fincrime-aml-agents", commit = "abc123"
  }
  template_values = {
    repo  = "fincrime-aml-agents", app = "aml-agents", team = "fincrime", ticket = "RITM0012345"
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
    condition     = module.repo[0].repository == "fincrime-aml-agents"
    error_message = "Repo must be named team-app."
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
    condition     = endswith(aws_bedrock_inference_profile.app.model_source[0].copy_from, "inference-profile/au.anthropic.claude-sonnet-5-5-v1:0")
    error_message = "The app's profile must copy an approved Australian inference profile."
  }
  assert {
    condition     = length(output.agent_role_arns) == 2
    error_message = "Each agent gets its own role."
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
}

run "critical_prod_in_one_region_fails" {
  command = plan
  variables {
    regions = ["sydney"]
  }
  expect_failures = [aws_resiliencehub_resiliency_policy.this]
}
