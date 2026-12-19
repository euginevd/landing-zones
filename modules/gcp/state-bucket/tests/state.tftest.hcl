mock_provider "google" {
  source = "../../../tests/modules/mocks/google"
}

run "state" {
  command = apply
  variables {
    project_id = "bank-sec-tf-seed"
    name       = "bank-lz-tfstate-syd"
    location   = "australia-southeast1"
    labels     = { app = "landing-zone" }
  }
  assert {
    condition     = output.protection.versioning && output.protection.uniform && output.protection.public == "enforced" && output.protection.cmk && output.protection.hsm
    error_message = "State must be versioned, private, uniform and encrypted with an HSM key."
  }
}
