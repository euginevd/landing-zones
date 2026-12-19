mock_provider "google" {
  source = "../../../tests/modules/mocks/google"
}
mock_provider "google-beta" {}

override_module {
  target  = module.project
  outputs = { project_id = "arcv-fincrime-aml-agents-prod", project_number = "300000000001" }
}

variables {
  name            = "fincrime-aml-agents-prod"
  prefix          = "arcv"
  org_id          = "100000000001"
  billing_account = "0A0A0A-0B0B0B-0C0C0C"
  folders         = { environment = "folders/200000000003", decommissioned = "folders/200000000009" }
  network = {
    host_project = "arcv-infra-vpc-prod"
    vpc          = "projects/arcv-infra-vpc-prod/global/networks/vpc-prod"
    region       = "australia-southeast1"
    parent_range = "projects/arcv-infra-vpc-prod/locations/global/internalRanges/ir-prod-sydney"
  }
  github     = { owner = "arcvault", repository = "fincrime-aml-agents", environment = "prod", pool = "projects/100000000101/locations/global/workloadIdentityPools/github" }
  team_group = "cld-fincrime-aml-agents-prod-readonly@arcvault.com.au"
  budget     = { amount = 10000, contacts = ["fincrime-aml-agents@arcvault.com.au"] }
  labels     = { app = "aml-agents", "backup-tier" = "tier-critical" }
}

run "vend" {
  command = apply
  assert {
    condition     = output.project_id == "arcv-fincrime-aml-agents-prod" && output.folder == "folders/200000000003" && output.subnet.attached
    error_message = "One request gives a project in Production on the prod Shared VPC."
  }
  assert {
    condition     = one(output.deploy_identity.subjects) == "repo:arcvault/fincrime-aml-agents:environment:prod"
    error_message = "The deploy SA trusts only the team repo's environment."
  }
  assert {
    condition     = !strcontains(output.grant_condition, "roles/owner") && contains(output.deploy_identity.roles, "roles/resourcemanager.projectIamAdmin")
    error_message = "The deploy SA can grant only approved roles."
  }
  assert {
    condition     = google_network_connectivity_internal_range.team[0].prefix_length == 22 && google_project_iam_member.team[0].role == "roles/viewer"
    error_message = "A /22 from the reserved range, and Viewer for the team."
  }
}

run "decommission" {
  command = plan
  variables {
    decommission = "2026-10-01"
  }
  assert {
    condition     = output.lifecycle.deleted && output.deploy_identity == null
    error_message = "After the hold the project is deleted."
  }
}

run "decommissioning" {
  command = plan
  variables {
    decommission = "2099-01-01"
  }
  assert {
    condition     = !output.lifecycle.attached && !output.lifecycle.team_access && output.folder == "folders/200000000009" && length(output.deploy_identity.roles) == 0
    error_message = "Decommissioning moves the project, detaches it and removes access."
  }
}
