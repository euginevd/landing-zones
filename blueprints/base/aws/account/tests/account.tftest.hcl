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
    outputs = { policy_ids = { "lz-scp-data-residency" = "p-gr08mock", "lz-scp-ai-kill-switch" = "p-gr13mock" }, budget_action_role_arn = "arn:aws:iam::111122223333:role/lz-budget-action" }
  }
}

variables {
  app                = "amla"
  environment        = "prod"
  company            = "bank"
  cost_centre        = "cc-4521"
  data_class         = "restricted"
  criticality        = "critical"
  customer_data      = true
  ticket             = "RITM0012345"
  monthly_budget_usd = 10000
  budget_emails      = ["amla@reef.example.com"]
  contacts           = { security = "amla@reef.example.com", billing = "amla@reef.example.com", operations = "amla@reef.example.com", phone = "+61 2 5550 1234" }
}

run "prod_account" {
  command = plan

  assert {
    condition     = output.account_name == "amla-prod"
    error_message = "Account name must follow app-env."
  }
  assert {
    condition     = module.account.account_name == "amla-prod" && output.readonly_group == "cld-amla-prod-readonly"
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
    condition     = output.account_name == "amla-dev"
    error_message = "Dev account name."
  }
  assert {
    condition     = local.in_australia
    error_message = "A confidential account gets GR-08, with or without customer data."
  }
}

run "internal_account_can_use_singapore" {
  command = plan
  variables {
    customer_data = false
    data_class    = "internal"
  }
  assert {
    condition     = !local.in_australia
    error_message = "GR-08 is only for confidential and restricted accounts."
  }
}

run "decommissioned_account_suspended" {
  command = plan
  variables {
    decommission = "2099-01-01"
  }
  assert {
    condition     = output.parent_id == "ou-abcd-susp0001"
    error_message = "A decommissioned account moves to Suspended."
  }
}
