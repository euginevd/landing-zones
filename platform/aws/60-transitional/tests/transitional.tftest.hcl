mock_provider "aws" {
  source = "../../../tests/modules/mocks/aws"
}

override_data {
  target = data.terraform_remote_state.org
  values = {
    outputs = {
      ou_ids = {
        transitional      = "ou-abcd-tran0001"
        workloads_prod    = "ou-abcd-prod0001"
        workloads_nonprod = "ou-abcd-nonp0001"
      }
    }
  }
}

# Mock providers can't import, so the imported accounts are overridden.
override_resource {
  target          = aws_organizations_account.brownfield
  override_during = plan
  values          = { arn = "arn:aws:organizations::111111111111:account/o-reef000001/400000000001" }
}

# Done when: a sample existing account moves from Transitional to Workloads with no guardrail failures.
run "ready_account_moves_to_workloads" {
  command = plan

  assert {
    condition     = output.accounts["legacy-payments-prod"].ou == "ou-abcd-prod0001" && length(output.accounts["legacy-payments-prod"].blockers) == 0
    error_message = "A ready account must move to Workloads with nothing blocking it."
  }
  assert {
    condition     = output.accounts["legacy-cards-dev"].ou == "ou-abcd-tran0001" && length(output.accounts["legacy-cards-dev"].blockers) == 4
    error_message = "An account still being fixed stays in Transitional, with each blocker named."
  }
}

run "unready_account_cannot_move" {
  command = plan

  variables {
    migrations_dir = "tests/fixtures/premature"
  }

  expect_failures = [aws_organizations_account.brownfield]
}

run "exposed_or_overlapping_account_cannot_move" {
  command = plan
  variables { migrations_dir = "tests/fixtures/exposed" }
  expect_failures = [aws_organizations_account.brownfield]
}
