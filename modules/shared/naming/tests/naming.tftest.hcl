variables {
  app         = "amla"
  environment = "prod"
  region      = "sydney"
}

run "names_follow_standard" {
  command = plan
  assert {
    condition     = output.account == "amla-prod"
    error_message = "Account name must be app-env."
  }
  assert {
    condition     = output.prefix == "amla-prod-syd"
    error_message = "Resource prefix must be app-env-region."
  }
  assert {
    condition     = output.repo == "amla" && output.group_prefix == "cld-amla-prod"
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
    condition     = output.account == "fincrime-amla-prod" && output.repo == "fincrime-amla"
    error_message = "A business unit code must prefix every name."
  }
}

run "long_names_are_cut_with_a_hash" {
  command = plan
  variables {
    business_unit = "fincrime"
    max_length    = 12
  }
  assert {
    condition     = length(output.account) <= 12 && can(regex("-[0-9a-f]{4}$", output.account))
    error_message = "Long names must be cut to max_length and end in a 4-character hash."
  }
}

run "rejects_app_codes_that_are_not_four_letters" {
  command = plan
  variables {
    app = "aml-agents"
  }
  expect_failures = [var.app]
}

run "rejects_unknown_region" {
  command = plan
  variables {
    region = "perth"
  }
  expect_failures = [var.region]
}
