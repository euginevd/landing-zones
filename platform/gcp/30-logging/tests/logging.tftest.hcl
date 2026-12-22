mock_provider "google" {
  source = "../../../tests/modules/mocks/google"
}

override_data {
  target = data.terraform_remote_state.bootstrap
  values = { outputs = { service_accounts = { deploy = { member = "serviceAccount:sa-lz-deploy@reef-sec-tf-seed.iam.gserviceaccount.com" } } } }
}

override_data {
  target = data.terraform_remote_state.org
  values = { outputs = { projects = { log_archive = { id = "reef-sec-log-archive", number = "300000000003", folder = "common" } } } }
}

override_data {
  target = data.terraform_remote_state.identity
  values = { outputs = { break_glass_accounts = ["bg-01@reef.example.com", "bg-02@reef.example.com"] } }
}

# Step 4 done when: an action in any project reaches sec-log-archive and Sentinel, and log sinks can't be removed.
run "logging" {
  command = apply
  assert {
    condition     = alltrue([for s in values(output.sinks) : s.children]) && strcontains(output.sinks.audit.destination, "buckets/lz-audit") && strcontains(output.sinks.sentinel.destination, "pubsub.googleapis.com")
    error_message = "Org sinks catch every project and reach both the archive and Sentinel."
  }
  assert {
    condition     = output.audit_bucket.retention == 2557 && output.audit_bucket.locked
    error_message = "The archive keeps seven years, locked."
  }
  assert {
    condition     = contains(output.protected_permissions, "logging.googleapis.com/sinks.delete")
    error_message = "Nobody but the pipeline deletes sinks."
  }
  assert {
    condition     = contains(output.data_access_services, "storage.googleapis.com") && contains(output.data_access_services, "bigquery.googleapis.com")
    error_message = "Data Access logs are on for customer data services."
  }
  assert {
    condition     = endswith(google_kms_crypto_key_iam_member.pubsub.member, "@gcp-sa-pubsub.iam.gserviceaccount.com")
    error_message = "Pub/Sub needs the log key, or the Sentinel topics can't be created."
  }
  assert {
    condition     = strcontains(google_iam_workload_identity_pool_provider.sentinel.attribute_condition, "00000000-0000-0000-0000-00000000a7e0")
    error_message = "Only the group's Entra tenant can read for Sentinel."
  }
}
