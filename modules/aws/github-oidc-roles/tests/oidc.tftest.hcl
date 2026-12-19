mock_provider "aws" {
  source = "../../../tests/modules/mocks/aws"
}

variables {
  github_repository = "euginevd/landing-zones"
  name_prefix       = "lz"
  state_bucket_arn  = "arn:aws:s3:::arcvault-tfstate-syd"
}

run "roles_trust_only_this_repo" {
  command = apply
  assert {
    condition     = jsondecode(aws_iam_role.plan.assume_role_policy).Statement[0].Condition.StringLike["token.actions.githubusercontent.com:sub"] == "repo:euginevd/landing-zones:*"
    error_message = "Plan role must trust only this repo."
  }
  assert {
    condition = alltrue([
      for s in jsondecode(aws_iam_role.deploy.assume_role_policy).Statement[0].Condition.StringEquals["token.actions.githubusercontent.com:sub"] :
      startswith(s, "repo:euginevd/landing-zones:")
    ])
    error_message = "Deploy role must trust only this repo."
  }
  assert {
    condition     = !contains(jsondecode(aws_iam_role.deploy.assume_role_policy).Statement[0].Condition.StringEquals["token.actions.githubusercontent.com:sub"], "repo:euginevd/landing-zones:pull_request")
    error_message = "Pull requests must not be able to deploy."
  }
  assert {
    condition     = jsondecode(aws_iam_role.plan.assume_role_policy).Statement[0].Condition.StringEquals["token.actions.githubusercontent.com:aud"] == "sts.amazonaws.com"
    error_message = "Audience must be sts.amazonaws.com."
  }
  assert {
    condition     = contains(keys(aws_iam_role_policy_attachment.plan), "arn:aws:iam::aws:policy/ReadOnlyAccess")
    error_message = "Plan role must be read-only."
  }
}

run "reuses_existing_provider" {
  command = plan
  variables {
    create_oidc_provider = false
    oidc_provider_arn    = "arn:aws:iam::111111111111:oidc-provider/token.actions.githubusercontent.com"
  }
  assert {
    condition     = length(aws_iam_openid_connect_provider.github) == 0
    error_message = "Should not create a second OIDC provider."
  }
}
