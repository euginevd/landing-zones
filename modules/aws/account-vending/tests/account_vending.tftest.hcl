mock_provider "aws" {
  source = "../../../tests/modules/mocks/aws"
}

variables {
  name                     = "fincrime-aml-agents-prod"
  ou_id                    = "ou-abcd-prod0001"
  suspended_ou_id          = "ou-abcd-susp0001"
  backup_tier              = "tier-critical"
  monthly_budget_usd       = 15000
  budget_emails            = ["fincrime-aml-agents@bank.example.com"]
  data_residency_policy_id = "p-gr08mock"
  tags = {
    app        = "aml-agents", owner = "fincrime", cost-centre = "cc-4521", environment = "prod"
    data-class = "restricted", criticality = "critical", repo = "fincrime-aml-agents", commit = "abc123"
  }
}

run "create" {
  command = plan

  assert {
    condition     = aws_organizations_account.this.parent_id == "ou-abcd-prod0001"
    error_message = "The account must land in its registered OU, which enrols it."
  }
  assert {
    condition     = aws_organizations_account.this.tags.backup == "tier-critical"
    error_message = "Backup tag must follow criticality."
  }
  assert {
    condition     = length(aws_organizations_policy_attachment.data_residency) == 1
    error_message = "Customer-data accounts get GR-08."
  }
  assert {
    condition     = toset([for n in aws_budgets_budget.this.notification : n.threshold]) == toset([80, 100])
    error_message = "Budget alerts at 80% and 100%."
  }
}

run "decommission" {
  command = plan
  variables {
    decommission = true
  }
  assert {
    condition     = aws_organizations_account.this.parent_id == "ou-abcd-susp0001"
    error_message = "Decommission moves the account to Suspended."
  }
}

run "bad_tier" {
  command = plan
  variables {
    backup_tier = "gold"
  }
  expect_failures = [var.backup_tier]
}
