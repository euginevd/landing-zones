mock_provider "google" {
  source = "../../../../tests/modules/mocks/google"
}
mock_provider "github" {}

variables {
  team                       = "fincrime"
  app                        = "aml-agents"
  environment                = "prod"
  region                     = "sydney"
  project_id                 = "bank-fincrime-aml-agents-prod"
  deploy_service_account     = "sa-deploy@bank-fincrime-aml-agents-prod.iam.gserviceaccount.com"
  workload_identity_provider = "projects/100000000101/locations/global/workloadIdentityPools/github/providers/github"
  labels                     = { app = "aml-agents", owner = "fincrime", "backup-tier" = "tier-critical" }
  owns_repo                  = true
  team_slug                  = "fincrime"
  environments               = ["dev", "prod"]
  regions                    = ["sydney", "melbourne"]
  backup_protected           = { agent-host = { instance = "projects/bank-fincrime-aml-agents-prod/zones/australia-southeast1-a/instances/agent-host", tier = "tier-critical" } }
  template_values = {
    repo  = "fincrime-aml-agents", app = "aml-agents", team = "fincrime", ticket = "RITM0012346"
    cloud = "gcp", environments = "dev, prod", cost_centre = "cc-4620", data_class = "restricted"
  }
}

run "workload" {
  command = apply
  assert {
    condition     = output.repo.variables.GCP_SERVICE_ACCOUNT == var.deploy_service_account && output.repo.variables.STATE_BUCKET == "bank-fincrime-aml-agents-prod-tfstate"
    error_message = "The team repo gets what it needs to deploy with workload identity federation, and no key."
  }
  assert {
    condition     = contains(output.repo.files, ".github/workflows/deploy.yml") && contains(output.repo.files, "infra/providers.tf") && !contains(output.repo.files, "clouds/azure/infra/main.tf")
    error_message = "The repo gets the GCP starter and workflow only."
  }
  assert {
    condition     = output.state_backend.protection.versioning && output.state_backend.protection.public == "enforced" && output.state_backend.protection.hsm
    error_message = "The team gets its own versioned, HSM-keyed, private state bucket."
  }
  assert {
    condition     = length(output.backup.plans) == 3 && length(output.backup.protected) == 1
    error_message = "Labelled resources are enrolled in backup by tier."
  }
}

# Step 12 done when (part): every server is patched by ring and reports its state.
run "patching" {
  command = plan
  assert {
    condition     = output.patching.day == "SUNDAY" && output.patching.rollout == "ZONE_BY_ZONE"
    error_message = "Prod patches last, zone by zone."
  }
}

# Step 13 done when (part): a DR test for one critical workload passes.
run "critical_workload_dr" {
  command = plan
  assert {
    condition     = output.dr.pattern == "active-active" && one(output.dr.recovery_locations) == "australia-southeast2" && output.dr.rpo == "5m"
    error_message = "A critical prod workload runs active-active across Sydney and Melbourne."
  }
  assert {
    condition     = output.backup.vault.location == "australia-southeast2"
    error_message = "Backups are held in Melbourne, so they survive the loss of Sydney."
  }
}

run "critical_single_region_refused" {
  command = plan
  variables {
    regions = ["sydney"]
  }
  expect_failures = [terraform_data.dr_guard]
}

# Step 11 done when: the AML agents call an approved model privately in Australia, and a model outside the list is refused.
run "aml_agents" {
  command = apply
  variables {
    agents = { image = "australia-southeast1-docker.pkg.dev/bank-fincrime-aml-agents-prod/agents/aml:1.0.0", models = ["publishers/google/models/gemini-2.5-pro"] }
  }
  override_data {
    target = data.terraform_remote_state.network[0]
    values = { outputs = { ai_gateway = {
      url = "https://ai.gcp.bank.internal"
      agent_gateways = {
        "sydney/CLIENT_TO_AGENT"   = "projects/bank-infra-ai-platform/locations/australia-southeast1/agentGateways/agw-client-to-agent-sydney"
        "sydney/AGENT_TO_ANYWHERE" = "projects/bank-infra-ai-platform/locations/australia-southeast1/agentGateways/agw-agent-to-anywhere-sydney"
      }
    } } }
  }
  assert {
    condition     = output.agents.identity == "AGENT_IDENTITY" && output.agents.region == "australia-southeast1" && output.agents.cmek
    error_message = "Agents run in Sydney with their own Agent Identity, on a bank key."
  }
  assert {
    condition     = output.agents.gateway == "https://ai.gcp.bank.internal"
    error_message = "Models are reached only through the private platform gateway."
  }
}

run "unapproved_model_refused" {
  command = plan
  variables {
    agents = { image = "australia-southeast1-docker.pkg.dev/bank-fincrime-aml-agents-prod/agents/aml:1.0.0", models = ["publishers/openai/models/unlisted"] }
  }
  override_data {
    target = data.terraform_remote_state.network[0]
    values = { outputs = { ai_gateway = { url = "https://ai.gcp.bank.internal", agent_gateways = { "sydney/CLIENT_TO_AGENT" = "a", "sydney/AGENT_TO_ANYWHERE" = "b" } } } }
  }
  expect_failures = [google_vertex_ai_reasoning_engine.agents]
}
