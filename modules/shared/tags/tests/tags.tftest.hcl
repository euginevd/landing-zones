variables {
  app         = "amla"
  owner       = "amla-owners"
  company     = "bank"
  cost_centre = "cc-4521"
  environment = "prod"
  data_class  = "restricted"
  criticality = "critical"
}

run "builds_the_seven_required_tags" {
  command = plan
  assert {
    condition     = length(output.keys) == 7 && length(output.tags) == 9
    error_message = "Expected seven required tags, plus repo and commit."
  }
  assert {
    condition     = output.tags["cost-centre"] == "cc-4521" && output.tags["data-classification"] == "restricted" && output.tags["app-code"] == "amla"
    error_message = "Tag keys must be lowercase with dashes."
  }
}

run "company_split" {
  command = plan
  assert {
    condition     = output.tags["company"] == "bank"
    error_message = "The company tag must carry the owning company."
  }
}

run "rejects_bad_company" {
  command = plan
  variables {
    company = "Bank Co"
  }
  expect_failures = [var.company]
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
