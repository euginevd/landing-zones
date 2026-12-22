mock_provider "google" {
  source = "../../../tests/modules/mocks/google"
}

variables {
  project_id    = "reef-sec-tf-seed"
  github_owners = ["euginevd"]
  service_accounts = {
    "sa-lz-deploy" = { description = "deploy", repository = "euginevd/landing-zones", subjects = ["environment:gcp-prod"] }
  }
}

run "exact_subjects" {
  command = apply
  assert {
    condition     = output.service_accounts["sa-lz-deploy"].subjects == ["repo:euginevd/landing-zones:environment:gcp-prod"]
    error_message = "The deploy SA trusts one exact subject."
  }
  assert {
    condition     = output.attribute_condition == "assertion.repository_owner in ['euginevd']"
    error_message = "Only the group's GitHub owners can use the pool."
  }
}

run "no_wildcards" {
  command = plan
  variables {
    service_accounts = { "sa-x" = { description = "x", repository = "euginevd/landing-zones", subjects = ["ref:refs/heads/*"] } }
  }
  expect_failures = [var.service_accounts]
}

run "pull_requests_only_plan" {
  command = plan
  variables {
    service_accounts = { "sa-lz-deploy" = { description = "deploy", repository = "euginevd/landing-zones", subjects = ["pull_request"] } }
  }
  expect_failures = [var.service_accounts]
}
