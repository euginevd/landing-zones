run "no_overlaps_across_all_four_places" {
  command = plan
  assert {
    condition     = length(output.overlaps) == 0
    error_message = "The IP plan has overlaps: ${join(", ", output.overlaps)}"
  }
  assert {
    condition     = output.plan.aws.sydney.block == "10.64.0.0/13" && output.plan.aws.sydney.environments.prod == "10.64.0.0/15"
    error_message = "AWS Sydney must start at 10.64.0.0/13."
  }
  assert {
    condition     = output.plan.azure.melbourne.block == "10.104.0.0/13" && output.plan.gcp.singapore.block == "10.144.0.0/13"
    error_message = "Region blocks are wrong."
  }
}

run "catches_an_overlap" {
  command = plan
  variables {
    onprem_ranges = ["10.64.10.0/24"]
  }
  assert {
    condition     = length(output.overlaps) == 1
    error_message = "An on-premises range inside the AWS block must be caught."
  }
}
