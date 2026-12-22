mock_provider "aws" {
  source = "../../../tests/modules/mocks/aws"
}

variables {
  name                     = "amla-prod"
  ou_id                    = "ou-abcd-prod0001"
  suspended_ou_id          = "ou-abcd-susp0001"
  backup_tier              = "tier-critical"
  monthly_budget_usd       = 15000
  budget_emails            = ["amla@bank.example.com"]
  data_residency_policy_id = "p-gr08mock"
  contacts = {
    security   = "amla@bank.example.com"
    billing    = "cc-4521-owner@bank.example.com"
    operations = "amla@bank.example.com"
    phone      = "+61 2 5550 1234"
  }
  tags = {
    app-code            = "amla", environment = "prod", owner = "amla-owners", cost-centre = "cc-4521"
    data-classification = "restricted", criticality = "critical", repo = "amla", commit = "abc123"
  }
}

run "create" {
  command = plan

  assert {
    condition     = aws_organizations_account.this[0].parent_id == "ou-abcd-prod0001"
    error_message = "The account must land in its registered OU, which enrols it."
  }
  assert {
    condition     = aws_organizations_account.this[0].tags.backup == "tier-critical"
    error_message = "Backup tag must follow criticality."
  }
  assert {
    condition     = length(aws_organizations_policy_attachment.data_residency) == 1
    error_message = "Customer-data accounts get GR-08."
  }
  assert {
    condition     = toset([for n in aws_budgets_budget.this[0].notification : n.threshold]) == toset([80, 100])
    error_message = "Budget alerts at 80% and 100%."
  }
  assert {
    condition     = toset(keys(aws_account_alternate_contact.this)) == toset(["SECURITY", "BILLING", "OPERATIONS"])
    error_message = "All three alternate contacts are set."
  }
  assert {
    condition     = aws_account_alternate_contact.this["BILLING"].email_address == "cc-4521-owner@bank.example.com" && aws_account_alternate_contact.this["SECURITY"].name == "amla-owners"
    error_message = "Contacts come from the request and are named after the owning team."
  }
}

run "decommission" {
  command = plan
  variables {
    decommission = "2099-01-01"
  }
  assert {
    condition     = aws_organizations_account.this[0].parent_id == "ou-abcd-susp0001"
    error_message = "Decommission moves the account to Suspended."
  }
  assert {
    condition     = aws_organizations_account.this[0].close_on_deletion
    error_message = "A decommissioned account closes when it's dropped."
  }
}

run "ai_cap_waits_for_a_person_in_prod" {
  command = plan
  variables {
    ai_cap = { policy_id = "p-gr13mock", role_arn = "arn:aws:iam::111122223333:role/lz-budget-action", automatic = false }
  }
  assert {
    condition     = aws_budgets_budget_action.ai_cap[0].approval_model == "MANUAL" && aws_budgets_budget_action.ai_cap[0].action_threshold[0].action_threshold_value == 100
    error_message = "At 100% of the budget, a person approves before AI calls stop."
  }
  assert {
    condition     = aws_budgets_budget_action.ai_cap[0].definition[0].scp_action_definition[0].policy_id == "p-gr13mock"
    error_message = "The cap uses the AI kill switch."
  }
}

run "ai_cap_is_automatic_elsewhere" {
  command = plan
  variables {
    ai_cap = { policy_id = "p-gr13mock", role_arn = "arn:aws:iam::111122223333:role/lz-budget-action", automatic = true }
  }
  assert {
    condition     = aws_budgets_budget_action.ai_cap[0].approval_model == "AUTOMATIC"
    error_message = "Outside prod, AI calls stop without anyone acting."
  }
}

run "closed_after_hold" {
  command = plan
  variables {
    decommission = "2026-01-01"
  }
  assert {
    condition     = length(aws_organizations_account.this) == 0 && length(aws_budgets_budget.this) == 0 && length(aws_account_alternate_contact.this) == 0
    error_message = "After the hold the account, its budget and contacts go, which closes the account."
  }
}

run "bad_decommission_date" {
  command = plan
  variables {
    decommission = "soon"
  }
  expect_failures = [var.decommission]
}

run "bad_tier" {
  command = plan
  variables {
    backup_tier = "gold"
  }
  expect_failures = [var.backup_tier]
}

run "bad_contact" {
  command = plan
  variables {
    contacts = { security = "not-an-email", billing = "b@bank.example.com", operations = "o@bank.example.com", phone = "5550 1234" }
  }
  expect_failures = [var.contacts]
}
