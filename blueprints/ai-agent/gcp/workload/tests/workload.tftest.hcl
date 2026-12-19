mock_provider "google" {
  source = "../../../../tests/modules/mocks/google"
}
mock_provider "github" {}

variables {
  team                       = "fincrime"
  app                        = "aml-agents"
  environment                = "prod"
  region                     = "sydney"
  project_id                 = "arcv-fincrime-aml-agents-prod"
  deploy_service_account     = "sa-deploy@arcv-fincrime-aml-agents-prod.iam.gserviceaccount.com"
  workload_identity_provider = "projects/100000000101/locations/global/workloadIdentityPools/github/providers/github"
  labels                     = { app = "aml-agents", owner = "fincrime", "backup-tier" = "tier-critical" }
  owns_repo                  = true
  team_slug                  = "fincrime"
  environments               = ["dev", "prod"]
  backup_protected           = { agent-host = { instance = "projects/arcv-fincrime-aml-agents-prod/zones/australia-southeast1-a/instances/agent-host", tier = "tier-critical" } }
  template_values = {
    repo  = "fincrime-aml-agents", app = "aml-agents", team = "fincrime", ticket = "RITM0012346"
    cloud = "gcp", environments = "dev, prod", cost_centre = "cc-4620", data_class = "restricted"
  }
}

run "workload" {
  command = apply
  assert {
    condition     = output.repo.variables.GCP_SERVICE_ACCOUNT == var.deploy_service_account && output.repo.variables.STATE_BUCKET == "arcv-fincrime-aml-agents-prod-tfstate"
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

# Step 11 done when: the AML agents call an approved model privately in Australia, and a model outside the list is refused.
run "aml_agents" {
  command = apply
  variables {
    agents = { image = "australia-southeast1-docker.pkg.dev/arcv-fincrime-aml-agents-prod/agents/aml:1.0.0", models = ["publishers/google/models/gemini-2.5-pro"] }
  }
  override_data {
    target = data.terraform_remote_state.network[0]
    values = { outputs = { ai_gateway = {
      url = "https://ai.gcp.bank.internal"
      agent_gateways = {
        "sydney/CLIENT_TO_AGENT"   = "projects/arcv-infra-ai-platform/locations/australia-southeast1/agentGateways/agw-client-to-agent-sydney"
        "sydney/AGENT_TO_ANYWHERE" = "projects/arcv-infra-ai-platform/locations/australia-southeast1/agentGateways/agw-agent-to-anywhere-sydney"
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
    agents = { image = "australia-southeast1-docker.pkg.dev/arcv-fincrime-aml-agents-prod/agents/aml:1.0.0", models = ["publishers/openai/models/unlisted"] }
  }
  override_data {
    target = data.terraform_remote_state.network[0]
    values = { outputs = { ai_gateway = { url = "https://ai.gcp.bank.internal", agent_gateways = { "sydney/CLIENT_TO_AGENT" = "a", "sydney/AGENT_TO_ANYWHERE" = "b" } } } }
  }
  expect_failures = [google_vertex_ai_reasoning_engine.agents]
}
