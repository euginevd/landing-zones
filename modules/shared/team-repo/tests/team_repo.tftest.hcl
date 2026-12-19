mock_provider "github" {}

variables {
  name        = "fincrime-aml-agents"
  create      = true
  team_slug   = "fincrime-aml-agents"
  environment = "prod"
  template_values = {
    repo  = "fincrime-aml-agents", app = "aml-agents", team = "fincrime", ticket = "RITM0012345"
    cloud = "aws", environments = "dev, prod", cost_centre = "cc-4521", data_class = "restricted"
  }
  variables = {
    AWS_DEPLOY_ROLE_ARN = "arn:aws:iam::300000000001:role/fincrime-aml-agents-prod-deploy"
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
    condition     = contains(output.files, ".github/workflows/deploy.yml") && contains(output.files, "README.md") && !contains(output.files, "TEMPLATE.md")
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

run "other_folder_adds_environment" {
  command = plan
  variables {
    create      = false
    environment = "dev"
  }
  assert {
    condition     = length(github_repository.this) == 0 && length(github_repository_file.this) == 0
    error_message = "Only the owning folder creates the repo."
  }
}
