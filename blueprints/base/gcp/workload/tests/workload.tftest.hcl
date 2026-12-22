mock_provider "google" {
  source = "../../../../tests/modules/mocks/google"
}
mock_provider "github" {}

variables {
  app                        = "amla"
  environment                = "prod"
  region                     = "sydney"
  project_id                 = "reef-amla-prod"
  deploy_service_account     = "sa-deploy@reef-amla-prod.iam.gserviceaccount.com"
  workload_identity_provider = "projects/100000000101/locations/global/workloadIdentityPools/github/providers/github"
  labels                     = { app = "amla", owner = "amla", "backup-tier" = "tier-critical" }
  owns_repo                  = true
  team_slug                  = "amla"
  environments               = ["dev", "prod"]
  regions                    = ["sydney", "melbourne"]
  backup_protected           = { agent-host = { instance = "projects/reef-amla-prod/zones/australia-southeast1-a/instances/agent-host", tier = "tier-critical" } }
  template_values = {
    repo  = "amla", app = "amla", ticket = "RITM0012346"
    cloud = "gcp", environments = "dev, prod", cost_centre = "cc-4620", data_class = "restricted"
  }
}

run "workload" {
  command = apply
  assert {
    condition     = output.repo.variables.GCP_SERVICE_ACCOUNT == var.deploy_service_account && output.repo.variables.STATE_BUCKET == "reef-amla-prod-tfstate"
    error_message = "The team repo gets what it needs to deploy with workload identity federation, and no key."
  }
  assert {
    condition     = contains(output.repo.files, ".github/workflows/deploy.yml") && contains(output.repo.files, "infra/providers.tf") && !contains(output.repo.files, "clouds/azure/infra/main.tf")
    error_message = "The repo gets the GCP starter and workflow only."
  }
  assert {
    condition     = output.state_backend.protection.versioning && output.state_backend.protection.public == "enforced" && output.state_backend.protection.hsm
    error_message = "The team gets its own versioned, HSM-keyed, private state bucket."
  }
  assert {
    condition     = length(output.backup.plans) == 3 && length(output.backup.protected) == 1
    error_message = "Labelled resources are enrolled in backup by tier."
  }
}

# Step 12 done when (part): every server is patched by ring and reports its state.
run "patching" {
  command = plan
  assert {
    condition     = output.patching.day == "SUNDAY" && output.patching.rollout == "ZONE_BY_ZONE"
    error_message = "Prod patches last, zone by zone."
  }
}

# Step 13 done when (part): a DR test for one critical workload passes.
run "critical_workload_dr" {
  command = plan
  assert {
    condition     = output.dr.pattern == "active-active" && one(output.dr.recovery_locations) == "australia-southeast2" && output.dr.rpo == "5m"
    error_message = "A critical prod workload runs active-active across Sydney and Melbourne."
  }
  assert {
    condition     = output.backup.vault.location == "australia-southeast2"
    error_message = "Backups are held in Melbourne, so they survive the loss of Sydney."
  }
  assert {
    condition     = output.readiness.failed_backup_alert.severity == "CRITICAL" && strcontains(output.readiness.failed_backup_alert.filter, "projects/reef-amla-prod/logs/")
    error_message = "A critical workload's failed scheduled backups raise a critical alert in its project."
  }
}

run "standard_workload_has_no_readiness" {
  command = plan
  variables {
    labels           = { app = "amla", owner = "amla", "backup-tier" = "tier-standard" }
    regions          = ["sydney"]
    backup_protected = {}
  }
  assert {
    condition     = !output.readiness.enabled && output.readiness.failed_backup_alert == null
    error_message = "Only critical and important workloads get readiness checks."
  }
}

run "secondary_region_alerts_once" {
  command = plan
  variables {
    region = "melbourne"
  }
  assert {
    condition     = output.readiness == null
    error_message = "The project gets one alert, from the primary region folder."
  }
}

run "critical_single_region_refused" {
  command = plan
  variables {
    regions = ["sydney"]
  }
  expect_failures = [terraform_data.dr_guard]
}

# Step 11 done when: the AML agents call an approved model privately in Australia, and a model outside the list is refused.
