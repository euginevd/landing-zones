mock_provider "azuread" {
  source = "../../../tests/modules/mocks/azuread"
}

variables {
  group_prefix = "cld-fincrime-aml-agents-prod"
}

run "creates_empty_readonly_group" {
  command = apply
  assert {
    condition     = output.groups["readonly"].display_name == "cld-fincrime-aml-agents-prod-readonly"
    error_message = "Group name must follow cld-team-app-env-role."
  }
  assert {
    condition     = length(azuread_group.this["readonly"].members) == 0
    error_message = "Groups start empty; SailPoint adds members."
  }
}

run "rejects_unknown_role" {
  command = plan
  variables {
    roles = ["owner"]
  }
  expect_failures = [var.roles]
}
