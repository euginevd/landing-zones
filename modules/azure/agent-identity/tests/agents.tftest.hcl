mock_provider "msgraph" {
  source = "../../../tests/modules/mocks/msgraph"
}

variables {
  blueprint_name                = "fincrime-aml-agents-prod"
  agents                        = ["triage", "smr-drafter"]
  sponsor_group_ids             = ["00000000-0000-0000-0000-000000000031"]
  tenant_id                     = "00000000-0000-0000-0000-00000000a7e0"
  runtime_identity_principal_id = "00000000-0000-0000-0000-0000000000b1"
}

run "one_identity_per_agent" {
  command = apply
  assert {
    condition     = length(output.agent_ids) == 2 && output.agent_names.triage == "fincrime-aml-agents-prod-triage"
    error_message = "Each agent needs its own Agent ID."
  }
  assert {
    condition     = output.credential_subject == "00000000-0000-0000-0000-0000000000b1"
    error_message = "The blueprint must trust only the runtime managed identity."
  }
}

run "needs_sponsor" {
  command = plan
  variables { sponsor_group_ids = [] }
  expect_failures = [var.sponsor_group_ids]
}
