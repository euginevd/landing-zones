mock_provider "aws" {
  source = "../../../../tests/modules/mocks/aws"
}
mock_provider "azuread" {
  source = "../../../../tests/modules/mocks/azuread"
}

override_data {
  target = data.terraform_remote_state.platform["10-org"]
  values = {
    outputs = {
      ou_ids = {
        workloads_prod = "ou-abcd-prod0001", workloads_nonprod = "ou-abcd-nonp0001"
        sandbox        = "ou-abcd-sand0001", suspended = "ou-abcd-susp0001"
      }
    }
  }
}
override_data {
  target = data.terraform_remote_state.platform["40-security"]
  values = {
    outputs = { policy_ids = { "lz-scp-data-residency" = "p-gr08mock" } }
  }
}

variables {
  team               = "fincrime"
  app                = "aml-agents"
  environment        = "prod"
  cost_centre        = "cc-4521"
  data_class         = "restricted"
  criticality        = "critical"
  customer_data      = true
  ticket             = "RITM0012345"
  monthly_budget_usd = 10000
  budget_emails      = ["fincrime-aml-agents@bank.example.com"]
}

run "prod_account" {
  command = plan

  assert {
    condition     = output.account_name == "fincrime-aml-agents-prod"
    error_message = "Account name must follow team-app-env."
  }
  assert {
    condition     = module.account.account_name == "fincrime-aml-agents-prod" && output.readonly_group == "cld-fincrime-aml-agents-prod-readonly"
    error_message = "Group must follow the naming standard."
  }
}

run "dev_goes_to_nonprod" {
  command = plan
  variables {
    environment   = "dev"
    customer_data = false
    data_class    = "confidential"
  }
  assert {
    condition     = output.account_name == "fincrime-aml-agents-dev"
    error_message = "Dev account name."
  }
}
