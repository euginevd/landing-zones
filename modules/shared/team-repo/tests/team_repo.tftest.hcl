mock_provider "github" {}

variables {
  name        = "aml-agents"
  create      = true
  team_slug   = "aml-agents"
  environment = "prod"
  template_values = {
    repo  = "aml-agents", app = "aml-agents", ticket = "RITM0012345"
    cloud = "aws", environments = "dev, prod", cost_centre = "cc-4521", data_class = "restricted"
  }
  variables = {
    AWS_DEPLOY_ROLE_ARN = "arn:aws:iam::300000000001:role/aml-agents-prod-deploy"
    AWS_REGION          = "ap-southeast-2"
  }
  prod_reviewer_team_ids = [101]
}

run "owner_creates_repo" {
  command = plan

  assert {
    condition     = github_repository.this[0].visibility == "private"
    error_message = "Team repos are private."
  }
  assert {
    condition     = contains(output.files, ".github/workflows/deploy.yml") && contains(output.files, "README.md") && contains(output.files, "evals/README.md") && !contains(output.files, "TEMPLATE.md")
    error_message = "The repo must get the starter files, with templates rendered."
  }
  assert {
    condition     = strcontains(github_repository_file.this["README.md"].content, "RITM0012345")
    error_message = "README must carry the request's values."
  }
  assert {
    condition     = github_repository_environment.this.prevent_self_review
    error_message = "Prod deployments need someone else's approval."
  }
}

run "only_main_deploys" {
  command = plan

  assert {
    condition     = github_repository_environment_deployment_policy.main.branch_pattern == "main" && github_repository_environment_deployment_policy.main.environment == "prod"
    error_message = "Deploys must come from main."
  }
  assert {
    condition     = github_repository_environment.this.deployment_branch_policy[0].custom_branch_policies && !github_repository_environment.this.deployment_branch_policy[0].protected_branches
    error_message = "The limit must name main, because a ruleset may not count as a protected branch."
  }
}

run "other_folder_adds_environment" {
  command = plan
  variables {
    create      = false
    environment = "dev"
  }
  assert {
    condition     = github_repository_environment_deployment_policy.main.environment == "dev"
    error_message = "Every environment only deploys from main."
  }
  assert {
    condition     = length(github_repository.this) == 0 && length(github_repository_file.this) == 0
    error_message = "Only the owning folder creates the repo."
  }
}
