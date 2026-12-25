mock_provider "aws" {
  source = "../../../../tests/modules/mocks/aws"
}

override_data {
  target = data.terraform_remote_state.network
  values = {
    outputs = {
      hub = { firewall_vendor = "native", destination_lists = { "microsoft-sign-in" = "pl-0mocksignin", "github" = "pl-0mockgithub" } }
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
    condition     = jsonencode(output.destinations) == jsonencode(["microsoft-sign-in"]) && aws_ec2_managed_prefix_list_entry.app["microsoft-sign-in"].prefix_list_id == "pl-0mocksignin"
    error_message = "The app's network joins the list for each destination it asked for, and no other."
  }
}

run "decommission_closes_the_route" {
  command = plan
  variables {
    decommission = true
  }
  assert {
    condition     = length(output.destinations) == 0
    error_message = "Decommissioning takes the app's network off every list."
  }
}
