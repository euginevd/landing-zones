mock_provider "google" {
  source = "../../../../tests/modules/mocks/google"
}
mock_provider "google-beta" {
  source = "../../../../tests/modules/mocks/google"
}

override_data {
  target = data.terraform_remote_state.org
  values = { outputs = { folders = { sandbox = "folders/200000000006" } } }
}

override_data {
  target = module.region.data.google_secret_manager_secret_version.psk["onprem"]
  values = { secret_data = "mock-not-a-secret" }
}

# Step 6 done when: the hub spans all three regions, traffic between environments and to the internet is inspected, no ranges overlap.
run "sydney" {
  command = apply
  assert {
    condition     = length(output.core.internal_ranges) == 12 && output.core.inspection.type == "ngfw"
    error_message = "Every VPC reserves its range in all three regions, under one hub with inspection."
  }
  assert {
    condition     = output.core.org_rules.inspect_internet.action == "apply_security_profile_group" && output.core.org_rules.lower_from_prod.action == "deny"
    error_message = "Egress is inspected and environments are kept apart."
  }
  assert {
    condition     = output.region.dns_inbound == "10.132.0.2" && length(output.region.interconnect) == 2
    error_message = "Sydney has its inbound DNS address and a MACsec interconnect pair."
  }
}

# Step 11 done when (part): approved models only, through the private gateway in Australia.
run "ai_gateway" {
  command = apply
  assert {
    condition     = output.ai_gateway.url == "https://ai.gcp.bank.internal" && output.ai_gateway.model_armor.floor_enforced
    error_message = "The gateway is private and Model Armor screens every call."
  }
  assert {
    condition     = contains(output.ai_gateway.teams["fincrime-aml-agents"].models, "publishers/google/models/gemini-2.5-pro")
    error_message = "The AML agents are given an approved model."
  }
}

run "ai_unapproved_model_refused" {
  command = plan
  variables {
    ai_teams = { fincrime-aml-agents = { models = ["publishers/meta/models/llama-unlisted"], tokens_per_minute = 1000 } }
  }
  expect_failures = [var.ai_teams]
}
