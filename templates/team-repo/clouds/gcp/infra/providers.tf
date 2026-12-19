# The pipeline signs in through Workload Identity Federation as the project's deploy service account; no keys.
provider "google" {
  project        = var.project_id
  region         = var.region
  default_labels = var.labels
}
