# Web app blueprint, workload part: the shared base plus an internal Cloud Run service, its image registry and identity.

module "naming" {
  source      = "../../../../modules/shared/naming"
  app         = var.app
  environment = var.environment
}

data "google_project" "this" {
  project_id = var.project_id
}

locals {
  registry = "${module.base.location}-docker.pkg.dev/${var.project_id}/${var.app}"
  critical = contains(["tier-critical", "tier-important"], lookup(var.labels, "backup-tier", "tier-standard"))
  agents = {
    artifactregistry = "service-${data.google_project.this.number}@gcp-sa-artifactregistry.iam.gserviceaccount.com"
    run              = "service-${data.google_project.this.number}@serverless-robot-prod.iam.gserviceaccount.com"
  }
}

module "base" {
  source                     = "../../../base/gcp/workload"
  app                        = var.app
  environment                = var.environment
  region                     = var.region
  regions                    = var.regions
  project_id                 = var.project_id
  deploy_service_account     = var.deploy_service_account
  workload_identity_provider = var.workload_identity_provider
  labels                     = var.labels
  owns_repo                  = var.owns_repo
  team_slug                  = var.team_slug
  environments               = var.environments
  template_values            = var.template_values
  backup_protected           = var.backup_protected
  extra_repo_variables = {
    IMAGE_REGISTRY    = local.registry
    CLOUD_RUN_SERVICE = module.naming.prefix
    RUNTIME_SA        = google_service_account.runtime.email
  }
}

# GR-04: one HSM key for the image registry and the service.
resource "google_kms_key_ring" "web" {
  project  = var.project_id
  name     = "kr-${module.naming.prefix}-web"
  location = module.base.location
}

resource "google_kms_crypto_key" "web" {
  name            = "web"
  key_ring        = google_kms_key_ring.web.id
  rotation_period = "31536000s"
  version_template {
    algorithm        = "GOOGLE_SYMMETRIC_ENCRYPTION"
    protection_level = "HSM"
  }
  labels = var.labels
  lifecycle {
    prevent_destroy = true
  }
}

resource "google_kms_crypto_key_iam_member" "services" {
  for_each      = local.agents
  crypto_key_id = google_kms_crypto_key.web.id
  role          = "roles/cloudkms.cryptoKeyEncrypterDecrypter"
  member        = "serviceAccount:${each.value}"
}

resource "google_artifact_registry_repository" "images" {
  project       = var.project_id
  location      = module.base.location
  repository_id = var.app
  format        = "DOCKER"
  kms_key_name  = google_kms_crypto_key.web.id
  docker_config {
    immutable_tags = true
  }
  vulnerability_scanning_config {
    enablement_config = "INHERITED"
  }
  labels     = var.labels
  depends_on = [google_kms_crypto_key_iam_member.services]
}

resource "google_service_account" "runtime" {
  project      = var.project_id
  account_id   = "sa-${var.app}-web"
  display_name = "Runs the ${var.app} web app"
}

# Reachable only from inside the group's networks, through an internal load balancer the team adds.
resource "google_cloud_run_v2_service" "web" {
  project              = var.project_id
  name                 = module.naming.prefix
  location             = module.base.location
  ingress              = "INGRESS_TRAFFIC_INTERNAL_LOAD_BALANCER"
  invoker_iam_disabled = false
  deletion_protection  = var.environment == "prod"
  labels               = var.labels
  template {
    service_account = google_service_account.runtime.email
    encryption_key  = google_kms_crypto_key.web.id
    scaling {
      min_instance_count = local.critical && var.environment == "prod" ? 1 : 0
      max_instance_count = 10
    }
    dynamic "vpc_access" {
      for_each = var.subnet == null ? [] : [var.subnet]
      content {
        egress = "ALL_TRAFFIC"
        network_interfaces {
          subnetwork = vpc_access.value
        }
      }
    }
    containers {
      image = "${local.registry}/${var.app}:initial"
    }
  }
  lifecycle {
    ignore_changes = [template[0].containers, client, client_version]
  }
  depends_on = [google_kms_crypto_key_iam_member.services]
}

# The team's pipeline ships new revisions as the runtime identity, and nothing else.
resource "google_service_account_iam_member" "deploy_acts_as_runtime" {
  service_account_id = google_service_account.runtime.name
  role               = "roles/iam.serviceAccountUser"
  member             = "serviceAccount:${var.deploy_service_account}"
}
