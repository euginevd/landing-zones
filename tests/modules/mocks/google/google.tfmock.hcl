# Shared mock data for the google provider. Fictional IDs only.
mock_data "google_storage_project_service_account" {
  defaults = {
    email_address = "service-100000000101@gs-project-accounts.iam.gserviceaccount.com"
  }
}

mock_data "google_project" {
  defaults = {
    number     = "100000000101"
    project_id = "bank-mock"
  }
}

mock_resource "google_project" {
  defaults = {
    number = "100000000101"
  }
}

mock_resource "google_folder" {
  defaults = {
    name      = "folders/200000000001"
    folder_id = "200000000001"
  }
}

mock_resource "google_kms_key_ring" {
  defaults = {
    id = "projects/bank-mock/locations/australia-southeast1/keyRings/mock"
  }
}

mock_resource "google_kms_crypto_key" {
  defaults = {
    id = "projects/bank-mock/locations/australia-southeast1/keyRings/mock/cryptoKeys/mock"
  }
}

mock_resource "google_iam_workload_identity_pool" {
  defaults = {
    name = "projects/100000000101/locations/global/workloadIdentityPools/github"
  }
}

mock_resource "google_iam_workload_identity_pool_provider" {
  defaults = {
    name = "projects/100000000101/locations/global/workloadIdentityPools/github/providers/github"
  }
}

mock_resource "google_service_account" {
  defaults = {
    name  = "projects/bank-mock/serviceAccounts/sa-mock@bank-mock.iam.gserviceaccount.com"
    email = "sa-mock@bank-mock.iam.gserviceaccount.com"
  }
}

mock_data "google_logging_project_cmek_settings" {
  defaults = {
    service_account_id = "service-org-100000000001@gcp-sa-logging.iam.gserviceaccount.com"
  }
}

mock_resource "google_logging_project_bucket_config" {
  defaults = {
    id = "projects/bank-sec-log-archive/locations/australia-southeast1/buckets/lz-audit"
  }
}

mock_resource "google_logging_organization_sink" {
  defaults = {
    writer_identity = "serviceAccount:o100000000001-000000@gcp-sa-logging.iam.gserviceaccount.com"
  }
}

mock_resource "google_pubsub_topic" {
  defaults = {
    id = "projects/bank-sec-log-archive/topics/mock"
  }
}

mock_resource "google_monitoring_notification_channel" {
  defaults = {
    id   = "projects/bank-mock/notificationChannels/100"
    name = "projects/bank-mock/notificationChannels/100"
  }
}

mock_resource "google_compute_network" {
  defaults = {
    id        = "projects/bank-mock/global/networks/vpc-mock"
    self_link = "https://www.googleapis.com/compute/v1/projects/bank-mock/global/networks/vpc-mock"
  }
}

mock_resource "google_network_connectivity_hub" {
  defaults = {
    id = "projects/bank-infra-network/locations/global/hubs/ncc-lz"
  }
}

mock_resource "google_network_security_security_profile" {
  defaults = {
    id = "organizations/100000000001/locations/global/securityProfiles/mock"
  }
}

mock_resource "google_network_security_security_profile_group" {
  defaults = {
    id = "organizations/100000000001/locations/global/securityProfileGroups/lz-inspect"
  }
}

mock_resource "google_compute_firewall_policy" {
  defaults = {
    id   = "locations/global/firewallPolicies/100"
    name = "100"
  }
}

mock_resource "google_compute_subnetwork" {
  defaults = {
    id        = "projects/bank-mock/regions/australia-southeast1/subnetworks/snet-mock"
    self_link = "https://www.googleapis.com/compute/v1/projects/bank-mock/regions/australia-southeast1/subnetworks/snet-mock"
  }
}

mock_resource "google_compute_router" {
  defaults = {
    id = "projects/bank-mock/regions/australia-southeast1/routers/cr-mock"
  }
}

mock_resource "google_compute_interconnect" {
  defaults = {
    id = "projects/bank-mock/global/interconnects/ic-mock"
  }
}

mock_resource "google_network_security_firewall_endpoint" {
  defaults = {
    id = "organizations/100000000001/locations/australia-southeast1-a/firewallEndpoints/mock"
  }
}

mock_resource "google_compute_security_policy" {
  defaults = {
    id        = "projects/bank-infra-network/global/securityPolicies/ca-lz-edge"
    self_link = "https://www.googleapis.com/compute/v1/projects/bank-infra-network/global/securityPolicies/ca-lz-edge"
  }
}

mock_resource "google_backup_dr_backup_vault" {
  defaults = {
    id = "projects/bank-mock/locations/australia-southeast2/backupVaults/bv-mock"
  }
}

mock_data "google_cloud_identity_group_lookup" {
  defaults = {
    name = "groups/00000000pipelines"
  }
}

mock_resource "google_network_connectivity_internal_range" {
  defaults = {
    id = "projects/bank-mock/locations/global/internalRanges/ir-mock"
  }
}

mock_data "google_bigquery_default_service_account" {
  defaults = {
    email  = "bq-100000000101@bigquery-encryption.iam.gserviceaccount.com"
    member = "serviceAccount:bq-100000000101@bigquery-encryption.iam.gserviceaccount.com"
  }
}

mock_resource "google_bigquery_dataset" {
  defaults = {
    id = "projects/bank-mock/datasets/mock"
  }
}
