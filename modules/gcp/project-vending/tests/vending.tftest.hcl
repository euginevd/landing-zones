mock_provider "google" {
  source = "../../../tests/modules/mocks/google"
}
mock_provider "google-beta" {}

override_module {
  target  = module.project
  outputs = { project_id = "reef-amla-prod", project_number = "300000000001" }
}

variables {
  name            = "amla-prod"
  prefix          = "reef"
  org_id          = "100000000001"
  billing_account = "0A0A0A-0B0B0B-0C0C0C"
  folders         = { environment = "folders/200000000003", decommissioned = "folders/200000000009" }
  network = {
    host_project = "reef-infra-vpc-prod"
    vpc          = "projects/reef-infra-vpc-prod/global/networks/vpc-prod"
    region       = "australia-southeast1"
    parent_range = "projects/reef-infra-vpc-prod/locations/global/internalRanges/ir-prod-sydney"
  }
  github     = { owner = "reef", repository = "amla", environment = "prod", pool = "projects/100000000101/locations/global/workloadIdentityPools/github" }
  team_group = "cld-amla-prod-readonly@reef.example.com"
  budget     = { amount = 10000, contacts = ["amla@reef.example.com", "cc-4521-owner@reef.example.com"] }
  contacts   = { security = "amla-security@reef.example.com", billing = "cc-4521-owner@reef.example.com", operations = "amla@reef.example.com", phone = "+61 2 5550 1234" }
  labels     = { app = "amla", "backup-tier" = "tier-critical" }
}

run "vend" {
  command = apply
  assert {
    condition     = output.project_id == "reef-amla-prod" && output.folder == "folders/200000000003" && output.subnet.attached
    error_message = "One request gives a project in Production on the prod Shared VPC."
  }
  assert {
    condition     = one(output.deploy_identity.subjects) == "repo:reef/amla:environment:prod"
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

run "contacts" {
  command = plan
  assert {
    condition = jsonencode(output.essential_contacts) == jsonencode({
      "amla-security@reef.example.com" = ["LEGAL", "SECURITY"]
      "amla@reef.example.com"          = ["BILLING", "SUSPENSION", "TECHNICAL", "TECHNICAL_INCIDENTS"]
      "cc-4521-owner@reef.example.com" = ["BILLING"]
    })
    error_message = "Security, operations and billing notices reach the right team mailboxes, one entry per mailbox."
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
  assert {
    condition     = length(google_compute_subnetwork.team) == 0 && length(google_network_connectivity_internal_range.team) == 0
    error_message = "The subnet and its internal range go with the project, returning the block to the environment range."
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
