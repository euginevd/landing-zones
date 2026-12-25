mock_provider "aws" {
  source = "../../../../tests/modules/mocks/aws"
}

override_data {
  target = data.terraform_remote_state.network
  values = {
    outputs = {
      hub = { firewall_vendor = "native", destination_lists = { "microsoft-sign-in" = "pl-0mocksignin", "github" = "pl-0mockgithub" }, on_prem_list = "pl-0mockonprem" }
    }
  }
}

variables {
  account_name = "arch-dev"
  region       = "sydney"
  cidr         = "10.66.0.0/22"
  destinations = ["microsoft-sign-in"]
}

run "only_what_was_approved" {
  command = plan
  assert {
    condition     = jsonencode(output.lists) == jsonencode(["microsoft-sign-in"]) && aws_ec2_managed_prefix_list_entry.app["microsoft-sign-in"].prefix_list_id == "pl-0mocksignin"
    error_message = "The app's network joins the list for each destination it asked for, and no other."
  }
}

# Decision aws/0034: on-premises reaches an app only when its request asks.
run "on_premises_when_asked" {
  command = plan
  variables {
    destinations = []
    on_prem      = true
  }
  assert {
    condition     = jsonencode(output.lists) == jsonencode(["on-premises"]) && aws_ec2_managed_prefix_list_entry.app["on-premises"].prefix_list_id == "pl-0mockonprem"
    error_message = "An app that asks for on-premises joins that list, and no other."
  }
}

run "decommission_closes_the_route" {
  command = plan
  variables {
    on_prem      = true
    decommission = true
  }
  assert {
    condition     = length(output.lists) == 0
    error_message = "Decommissioning takes the app's network off every list."
  }
}
