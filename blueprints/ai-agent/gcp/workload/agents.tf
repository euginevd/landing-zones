# Agents on Agent Runtime (docs/spec/gcp.md section 11): own Agent Identity, behind Agent Gateway, models only through the platform gateway.

locals {
  approved_models = one([for p in yamldecode(file("${path.module}/../../../../policies/guardrails/gcp/org-policies.yaml")).guardrails["GR-13"].policies : p.allow if p.constraint == "vertexai.allowedModels"])
  ai              = var.agents == null ? null : data.terraform_remote_state.network[0].outputs.ai_gateway
}

data "terraform_remote_state" "network" {
  count   = var.agents == null ? 0 : 1
  backend = "gcs"
  config  = { bucket = module.config.state.bucket, prefix = "${module.config.state.prefix}/50-network/sydney" }
}

resource "google_kms_key_ring" "agents" {
  count    = var.agents == null ? 0 : 1
  project  = var.project_id
  name     = "kr-${module.naming.prefix}-agents"
  location = local.location
}

resource "google_kms_crypto_key" "agents" {
  count           = var.agents == null ? 0 : 1
  name            = "agents"
  key_ring        = google_kms_key_ring.agents[0].id
  rotation_period = "7776000s"
  version_template {
    algorithm        = "GOOGLE_SYMMETRIC_ENCRYPTION"
    protection_level = "HSM"
  }
  labels = var.labels
  lifecycle {
    prevent_destroy = true
  }
}

resource "google_vertex_ai_reasoning_engine" "agents" {
  count        = var.agents == null ? 0 : 1
  project      = var.project_id
  region       = local.location
  display_name = module.naming.prefix
  description  = "${var.app} agents"
  labels       = var.labels
  encryption_spec {
    kms_key_name = google_kms_crypto_key.agents[0].id
  }
  spec {
    identity_type = "AGENT_IDENTITY"
    container_spec {
      image_uri = var.agents.image
    }
    deployment_spec {
      min_instances = var.environment == "prod" ? 1 : 0
      max_instances = 10
      agent_gateway_config {
        client_to_agent_config {
          agent_gateway = local.ai.agent_gateways["${var.region}/CLIENT_TO_AGENT"]
        }
        agent_to_anywhere_config {
          agent_gateway = local.ai.agent_gateways["${var.region}/AGENT_TO_ANYWHERE"]
        }
      }
      env {
        name  = "MODEL_GATEWAY_URL"
        value = local.ai.url
      }
      env {
        name  = "MODELS"
        value = join(",", var.agents.models)
      }
    }
  }
  lifecycle {
    precondition {
      condition     = contains(["sydney", "melbourne"], var.region)
      error_message = "Agents handling customer data run in Sydney or Melbourne."
    }
    precondition {
      condition     = alltrue([for m in var.agents.models : contains(local.approved_models, m)])
      error_message = "Agents can only call models on the GR-13 approved list."
    }
  }
}
