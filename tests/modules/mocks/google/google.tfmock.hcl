# Shared mock data for the google provider. Fictional IDs only.
mock_data "google_storage_project_service_account" {
  defaults = {
    email_address = "service-100000000101@gs-project-accounts.iam.gserviceaccount.com"
  }
}

mock_data "google_project" {
  defaults = {
    number     = "100000000101"
    project_id = "arcv-mock"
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
    id = "projects/arcv-mock/locations/australia-southeast1/keyRings/mock"
  }
}

mock_resource "google_kms_crypto_key" {
  defaults = {
    id = "projects/arcv-mock/locations/australia-southeast1/keyRings/mock/cryptoKeys/mock"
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
    name  = "projects/arcv-mock/serviceAccounts/sa-mock@arcv-mock.iam.gserviceaccount.com"
    email = "sa-mock@arcv-mock.iam.gserviceaccount.com"
  }
}

mock_data "google_logging_project_cmek_settings" {
  defaults = {
    service_account_id = "service-org-100000000001@gcp-sa-logging.iam.gserviceaccount.com"
  }
}

mock_resource "google_logging_project_bucket_config" {
  defaults = {
    id = "projects/arcv-sec-log-archive/locations/australia-southeast1/buckets/lz-audit"
  }
}

mock_resource "google_logging_organization_sink" {
  defaults = {
    writer_identity = "serviceAccount:o100000000001-000000@gcp-sa-logging.iam.gserviceaccount.com"
  }
}

mock_resource "google_pubsub_topic" {
  defaults = {
    id = "projects/arcv-sec-log-archive/topics/mock"
  }
}

mock_resource "google_monitoring_notification_channel" {
  defaults = {
    id   = "projects/arcv-mock/notificationChannels/100"
    name = "projects/arcv-mock/notificationChannels/100"
  }
}
