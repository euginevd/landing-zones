mock_provider "google" {
  source = "../../../tests/modules/mocks/google"
}

override_data {
  target = data.terraform_remote_state.bootstrap
  values = { outputs = {
    bootstrap_folder = "folders/200000000000"
    service_accounts = { deploy = { member = "serviceAccount:sa-lz-deploy@reef-sec-tf-seed.iam.gserviceaccount.com" } }
  } }
}

# Step 2 done when: the folders exist in code, and no one but the pipeline can create a project.
run "org" {
  command = apply
  assert {
    condition     = length(output.folders) == 10 && contains(keys(output.folders), "policy_staging") && contains(keys(output.folders), "transitional")
    error_message = "All ten folders exist, with the group's additions."
  }
  assert {
    condition     = output.creators["roles/resourcemanager.projectCreator"] == toset(["serviceAccount:sa-lz-deploy@reef-sec-tf-seed.iam.gserviceaccount.com"]) && length(output.creators["roles/billing.creator"]) == 0
    error_message = "Only the deploy service account creates projects; nobody creates billing accounts."
  }
  assert {
    condition     = output.projects.network.folder == "network" && output.projects.log_archive.folder == "common" && length(output.projects) == 11
    error_message = "Platform projects sit in Common and Network."
  }
  assert {
    condition     = alltrue([for p in values(google_project.platform) : !p.auto_create_network])
    error_message = "No platform project gets a default network."
  }
}
