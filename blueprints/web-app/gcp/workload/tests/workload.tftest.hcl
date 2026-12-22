mock_provider "google" {
  source = "../../../../tests/modules/mocks/google"
}
mock_provider "github" {}

variables {
  app                        = "frda"
  environment                = "prod"
  region                     = "sydney"
  project_id                 = "reef-frda-prod"
  deploy_service_account     = "sa-deploy@reef-frda-prod.iam.gserviceaccount.com"
  workload_identity_provider = "projects/100000000101/locations/global/workloadIdentityPools/github/providers/github"
  labels                     = { app-code = "frda", owner = "frda-owners", "backup-tier" = "tier-important" }
  owns_repo                  = true
  team_slug                  = "frda"
  environments               = ["dev", "prod"]
  template_values = {
    repo  = "frda", app = "frda", ticket = "RITM0012403"
    cloud = "gcp", environments = "dev, prod", cost_centre = "cc-4610", data_class = "confidential"
  }
}

# Issue 215 done when (part): a web-app request vends an internal service under the group's key.
run "internal_service" {
  command = apply
  assert {
    condition     = output.web.ingress == "INGRESS_TRAFFIC_INTERNAL_LOAD_BALANCER" && output.web.cmek && google_service_account.runtime.account_id == "sa-frda-web" && output.repo.variables.RUNTIME_SA == output.web.identity
    error_message = "The service takes traffic only from an internal load balancer, runs as its own identity and uses the group's key."
  }
  assert {
    condition     = output.web.registry == "australia-southeast1-docker.pkg.dev/reef-frda-prod/frda" && google_artifact_registry_repository.images.docker_config[0].immutable_tags
    error_message = "Images live in Sydney, and a tag can't be moved once pushed."
  }
  assert {
    condition     = output.web.egress == "none" && output.repo.variables.CLOUD_RUN_SERVICE == "frda-prod"
    error_message = "Without a subnet nothing goes out; the repo gets the service name."
  }
}

run "egress_through_the_shared_vpc" {
  command = plan
  variables {
    subnet = "projects/reef-infra-vpc-prod/regions/australia-southeast1/subnetworks/snet-frda-prod"
  }
  assert {
    condition     = output.web.egress == "vpc" && one(one(google_cloud_run_v2_service.web.template).vpc_access).egress == "ALL_TRAFFIC"
    error_message = "With a subnet, all outbound traffic goes through the Shared VPC."
  }
}
