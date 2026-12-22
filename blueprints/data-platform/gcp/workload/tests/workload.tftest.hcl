mock_provider "google" {
  source = "../../../../tests/modules/mocks/google"
}
mock_provider "github" {}

variables {
  app                        = "doca"
  environment                = "prod"
  region                     = "sydney"
  project_id                 = "reef-doca-prod"
  deploy_service_account     = "sa-deploy@reef-doca-prod.iam.gserviceaccount.com"
  workload_identity_provider = "projects/100000000101/locations/global/workloadIdentityPools/github/providers/github"
  labels                     = { app-code = "doca", owner = "doca-owners", "backup-tier" = "tier-important" }
  owns_repo                  = true
  team_slug                  = "doca"
  environments               = ["dev", "prod"]
  template_values = {
    repo  = "doca", app = "doca", ticket = "RITM0012402"
    cloud = "gcp", environments = "dev, prod", cost_centre = "cc-4620", data_class = "confidential"
  }
}

# Issue 215 done when (part): a data-platform request vends a lake under the group's key, in Sydney.
run "lake_under_reef_key" {
  command = apply
  assert {
    condition     = join(",", output.lake.datasets) == "doca_prod_curated,doca_prod_raw" && output.lake.bucket == "reef-doca-prod-lake"
    error_message = "Each zone is a dataset, with one lake bucket beside them."
  }
  assert {
    condition     = output.lake.cmek && output.lake.hsm && !output.lake.public && output.lake.location == "australia-southeast1"
    error_message = "Datasets and bucket use the group's HSM key, stay in Sydney and can't be made public (GR-04)."
  }
  assert {
    condition     = google_kms_crypto_key_iam_member.services["bigquery"].role == "roles/cloudkms.cryptoKeyEncrypterDecrypter"
    error_message = "BigQuery and Cloud Storage can use the key; nothing else is granted on it."
  }
  assert {
    condition     = jsondecode(output.repo.variables.LAKE_DATASETS_JSON).raw == "doca_prod_raw"
    error_message = "The team repo gets the dataset names."
  }
}
