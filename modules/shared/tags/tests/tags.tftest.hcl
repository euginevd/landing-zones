variables {
  app         = "amla"
  owner       = "amla-owners"
  cost_centre = "cc-4521"
  environment = "prod"
  data_class  = "restricted"
  criticality = "critical"
}

run "builds_the_six_required_tags" {
  command = plan
  assert {
    condition     = length(output.keys) == 6 && length(output.tags) == 8
    error_message = "Expected six required tags, plus repo and commit."
  }
  assert {
    condition     = output.tags["cost-centre"] == "cc-4521" && output.tags["data-classification"] == "restricted" && output.tags["app-code"] == "amla"
    error_message = "Tag keys must be lowercase with dashes."
  }
}

run "adds_expiry_when_set" {
  command = plan
  variables {
    expiry = "2027-03-31"
  }
  assert {
    condition     = output.tags["expiry"] == "2027-03-31"
    error_message = "expiry tag missing."
  }
}

run "rejects_bad_data_class" {
  command = plan
  variables {
    data_class = "secret"
  }
  expect_failures = [var.data_class]
}

run "rejects_bad_cost_centre" {
  command = plan
  variables {
    cost_centre = "4521"
  }
  expect_failures = [var.cost_centre]
}

run "rejects_app_codes_that_are_not_four_letters" {
  command = plan
  variables {
    app = "aml1"
  }
  expect_failures = [var.app]
}
