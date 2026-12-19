mock_provider "google" {
  source = "../../../tests/modules/mocks/google"
}

variables {
  org_id = "100000000001"
  connectors = {
    wiz = { member = "serviceAccount:wiz-connector@wiz-prod-0001.iam.gserviceaccount.com", roles = ["roles/viewer", "roles/iam.securityReviewer"] }
  }
  server_agents = { cortex-xdr = { linux = "cortex-agent", windows = "cortex-xdr" } }
  agent_folders = ["folders/200000000003"]
}

run "connectors" {
  command = apply
  assert {
    condition     = length(google_organization_iam_member.tool) == 2 && one(output.agents) == "cortex-xdr"
    error_message = "Wiz gets only its read roles, and every server gets the EDR agent."
  }
}

run "editor_refused" {
  command = plan
  variables {
    connectors = { rogue = { member = "serviceAccount:x@y.iam.gserviceaccount.com", roles = ["roles/editor"] } }
  }
  expect_failures = [var.connectors]
}
