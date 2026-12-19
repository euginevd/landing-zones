variables {
  app         = "aml-agents"
  environment = "prod"
  region      = "sydney"
}

run "names_follow_standard" {
  command = plan
  assert {
    condition     = output.account == "aml-agents-prod"
    error_message = "Account name must be app-env."
  }
  assert {
    condition     = output.prefix == "aml-agents-prod-syd"
    error_message = "Resource prefix must be app-env-region."
  }
  assert {
    condition     = output.repo == "aml-agents" && output.group_prefix == "cld-aml-agents-prod"
    error_message = "Repo and group names are wrong."
  }
  assert {
    condition     = output.cloud_regions.aws.melbourne == "ap-southeast-4" && output.cloud_regions.gcp.singapore == "asia-southeast1"
    error_message = "Region map is wrong."
  }
}

run "business_unit_prefix_is_optional" {
  command = plan
  variables {
    business_unit = "fincrime"
  }
  assert {
    condition     = output.account == "fincrime-aml-agents-prod" && output.repo == "fincrime-aml-agents"
    error_message = "A business unit code must prefix every name."
  }
}

run "long_names_are_cut_with_a_hash" {
  command = plan
  variables {
    app        = "transaction-risk"
    max_length = 20
  }
  assert {
    condition     = length(output.account) <= 20 && can(regex("-[0-9a-f]{4}$", output.account))
    error_message = "Long names must be cut to max_length and end in a 4-character hash."
  }
}

run "rejects_unknown_region" {
  command = plan
  variables {
    region = "perth"
  }
  expect_failures = [var.region]
}
