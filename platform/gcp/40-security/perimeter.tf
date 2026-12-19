# VPC Service Controls (decision gcp/0010): one enforced perimeter around customer data and the AI platform.

locals {
  perimeter_services = [
    "aiplatform.googleapis.com", "modelarmor.googleapis.com", "apigee.googleapis.com", "discoveryengine.googleapis.com",
    "storage.googleapis.com", "bigquery.googleapis.com", "sqladmin.googleapis.com", "alloydb.googleapis.com",
    "pubsub.googleapis.com", "secretmanager.googleapis.com", "cloudkms.googleapis.com", "artifactregistry.googleapis.com",
    "firestore.googleapis.com", "run.googleapis.com", "container.googleapis.com", "logging.googleapis.com",
  ]
}

resource "google_access_context_manager_access_policy" "org" {
  parent = local.org
  title  = "arcvault"
}

resource "google_access_context_manager_service_perimeter" "customer_data" {
  parent         = "accessPolicies/${google_access_context_manager_access_policy.org.name}"
  name           = "accessPolicies/${google_access_context_manager_access_policy.org.name}/servicePerimeters/lz_customer_data"
  title          = "lz_customer_data"
  perimeter_type = "PERIMETER_TYPE_REGULAR"
  status {
    resources           = ["projects/${data.terraform_remote_state.org.outputs.projects.ai_platform.number}"]
    restricted_services = local.perimeter_services
    vpc_accessible_services {
      enable_restriction = true
      allowed_services   = ["RESTRICTED-SERVICES"]
    }
    # The platform pipeline manages what's inside; nothing else crosses.
    ingress_policies {
      title = "platform-pipeline"
      ingress_from {
        identities = [data.terraform_remote_state.bootstrap.outputs.service_accounts.deploy.member]
        sources {
          access_level = "*"
        }
      }
      ingress_to {
        resources = ["*"]
        operations {
          service_name = "*"
        }
      }
    }
  }
  lifecycle {
    # Vending adds team projects with google_access_context_manager_service_perimeter_resource.
    ignore_changes = [status[0].resources]
  }
}
