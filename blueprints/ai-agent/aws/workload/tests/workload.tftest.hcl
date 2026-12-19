mock_provider "aws" {
  source = "../../../../tests/modules/mocks/aws"
}
mock_provider "github" {}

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
