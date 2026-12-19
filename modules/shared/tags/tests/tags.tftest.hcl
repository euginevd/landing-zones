variables {
  app         = "aml-agents"
  owner       = "aml-agents"
  cost_centre = "cc-4521"
  environment = "prod"
  data_class  = "restricted"
  criticality = "critical"
}

run "builds_all_eight_tags" {
  command = plan
  assert {
    condition     = length(output.tags) == 8
    error_message = "Expected exactly eight required tags."
  }
  assert {
    condition     = output.tags["cost-centre"] == "cc-4521" && output.tags["data-class"] == "restricted"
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
