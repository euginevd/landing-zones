mock_provider "google" {
  source = "../../../tests/modules/mocks/google"
}

# Step 1 done when: state works remotely, and the pipeline impersonates both service accounts with no key.
run "bootstrap" {
  command = apply
  assert {
    condition     = output.state_backend.bucket == "arcv-lz-tfstate-syd" && output.state_protection.cmk && output.state_protection.versioning
    error_message = "State goes to the versioned, CMK-encrypted bucket."
  }
  assert {
    condition     = output.service_accounts.deploy.subjects == ["repo:euginevd/landing-zones:environment:gcp-prod"]
    error_message = "Deploy trusts only the gcp-prod environment of this repo."
  }
  assert {
    condition     = contains(output.service_accounts.plan.subjects, "repo:euginevd/landing-zones:pull_request") && !contains(output.service_accounts.plan.roles, "roles/resourcemanager.organizationAdmin")
    error_message = "Plan runs on pull requests and is read-only."
  }
  assert {
    condition     = google_project.seed.auto_create_network == false && google_project.seed.deletion_policy == "PREVENT"
    error_message = "The seed project has no default network and can't be deleted."
  }
  assert {
    condition     = length([for r in keys(google_project_service.seed) : r if r == "cloudbuild"]) == 0
    error_message = "No Cloud Build: GitHub Actions is the pipeline."
  }
}
