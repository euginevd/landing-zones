mock_provider "google" {
  source = "../../../tests/modules/mocks/google"
}
mock_provider "google-beta" {
  source = "../../../tests/modules/mocks/google"
}

variables {
  project_id = "bank-infra-ai-platform"
  org_id     = "100000000001"
  network = {
    project  = "bank-infra-network"
    vpc      = "projects/bank-infra-network/global/networks/vpc-hub"
    ai_range = { sydney = "10.132.2.0/23", melbourne = "10.140.2.0/23" }
    dns_zone = "gcp-bank-internal"
    dns_name = "gcp.bank.internal."
  }
  approved_models = ["publishers/google/models/gemini-3.5-flash"]
  teams           = { aml-agents = { models = ["publishers/google/models/gemini-3.5-flash"], tokens_per_minute = 200000 } }
  labels          = { app = "landing-zone", owner = "platform" }
}

run "gateway" {
  command = apply
  assert {
    condition     = !output.protection.vpc_peering && output.protection.cmek && toset(output.protection.locations) == toset(["australia-southeast1", "australia-southeast2"])
    error_message = "Apigee is PSC-only, on bank keys, in Sydney and Melbourne."
  }
  assert {
    condition     = toset(output.protection.targets) == toset(["australia-southeast1-aiplatform.googleapis.com", "australia-southeast2-aiplatform.googleapis.com"])
    error_message = "Models are reached only through Australian regional endpoints."
  }
  assert {
    condition     = output.model_armor.floor_enforced && length(output.model_armor.templates) == 2
    error_message = "Model Armor screens every prompt and response."
  }
  assert {
    condition     = length(output.agent_gateways) == 4 && output.url == "https://ai.gcp.bank.internal"
    error_message = "Agent Gateway governs both paths in both regions."
  }
}

run "unapproved_model_refused" {
  command = plan
  variables {
    teams = { aml-agents = { models = ["publishers/anthropic/models/unlisted-model"], tokens_per_minute = 1000 } }
  }
  expect_failures = [var.teams]
}

run "offshore_region_refused" {
  command = plan
  variables {
    regions = { sydney = "australia-southeast1", singapore = "asia-southeast1" }
  }
  expect_failures = [var.regions]
}

run "suspended_team_is_cut_off" {
  command = plan
  variables {
    teams = {
      aml-agents  = { models = ["publishers/google/models/gemini-3.5-flash"], tokens_per_minute = 200000, suspended = true }
      docs-agents = { models = ["publishers/google/models/gemini-3.5-flash"], tokens_per_minute = 1000 }
    }
  }
  assert {
    condition     = keys(google_apigee_api_product.team) == ["docs-agents"] && join(",", output.suspended_teams) == "aml-agents"
    error_message = "A suspended team loses its API product, and is reported."
  }
}
