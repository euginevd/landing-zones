mock_provider "google" {
  source = "../../../tests/modules/mocks/google"
}

# Step 8 done when: a labelled resource is backed up, can't be deleted early, and restores in Melbourne.
run "backup" {
  command = apply
  variables {
    project_id = "arcv-fincrime-aml-agents-prod"
    name       = "fincrime-aml-agents-prod"
    tiers      = yamldecode(file("../../../policies/backup/tiers.yaml")).tiers
    protected  = { "triage-vm" = { instance = "projects/arcv-fincrime-aml-agents-prod/zones/australia-southeast1-a/instances/triage", tier = "tier-critical" } }
    labels     = { app = "aml-agents" }
  }
  assert {
    condition     = output.protected["triage-vm"] == output.plans["tier-critical"]
    error_message = "The labelled VM is on its tier's plan."
  }
  assert {
    condition     = output.vault.location == "australia-southeast2" && output.vault.minimum == "1209600s"
    error_message = "Backups sit in Melbourne and can't be deleted inside the minimum retention."
  }
  assert {
    condition     = google_backup_dr_backup_plan.tier["tier-critical"].backup_rules[1].backup_retention_days == 2557
    error_message = "Critical backups are kept seven years."
  }
}
