mock_provider "google" {
  source = "../../../tests/modules/mocks/google"
}

override_data {
  target = data.terraform_remote_state.org
  values = { outputs = { folders = {
    bootstrap      = "folders/200000000000", common = "folders/200000000001", network = "folders/200000000002", production = "folders/200000000003",
    nonproduction  = "folders/200000000004", development = "folders/200000000005", sandbox = "folders/200000000006",
    policy_staging = "folders/200000000007", transitional = "folders/200000000008", decommissioned = "folders/200000000009"
  } } }
}

override_resource {
  target          = google_project.brownfield
  override_during = plan
  values          = { number = "300000000001" }
}

# Done when: a sample existing project moves from Transitional to Production with no policy failures.
run "ready_project_moves_to_production" {
  command = plan
  assert {
    condition     = output.placement["legacy-payments-api-prod"] == "folders/200000000003"
    error_message = "A ready project moves to Production."
  }
  assert {
    condition     = output.placement["legacy-analytics-dev"] == "folders/200000000008"
    error_message = "A project still remediating stays in Transitional."
  }
  assert {
    condition     = alltrue([for k, p in output.transitional_dry_run : !p.enforced]) && output.transitional_dry_run["gcp.resourceLocations"].gr == "GR-01" && contains(keys(output.transitional_dry_run), "custom.lzSslPolicyModernTls")
    error_message = "Org guardrails and custom constraints run in dry-run on Transitional."
  }
  assert {
    condition     = length(output.blockers["legacy-payments-api-prod"]) == 0 && length(output.blockers["legacy-analytics-dev"]) == 3
    error_message = "Blockers are listed per project."
  }
}

run "unready_project_cannot_move" {
  command = plan
  variables { migrations_dir = "tests/fixtures/premature" }
  expect_failures = [google_project.brownfield]
}

run "exposed_or_overlapping_project_cannot_move" {
  command = plan
  variables { migrations_dir = "tests/fixtures/exposed" }
  expect_failures = [google_project.brownfield]
}
