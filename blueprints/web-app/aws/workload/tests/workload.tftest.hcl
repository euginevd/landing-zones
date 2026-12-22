mock_provider "aws" {
  source = "../../../../tests/modules/mocks/aws"
}
mock_provider "github" {}

override_data {
  target = module.base.data.terraform_remote_state.bootstrap
  values = {
    outputs = { core_account_ids = { "sec-log-archive" = "200000000001" } }
  }
}

override_data {
  target = module.base.data.terraform_remote_state.network[0]
  values = {
    outputs = {
      core = {
        env_pool_ids     = { "sydney-prod" = "ipam-pool-0mockprod", "sydney-nonprod" = "ipam-pool-0mocknonprod" }
        core_network_id  = "core-network-0mock0000000000001"
        core_network_arn = "arn:aws:networkmanager::200000000011:core-network/core-network-0mock0000000000001"
      }
      hub = { dns_profile_id = "rp-mocksydney", execute_api_id = "vpce-mocksydney" }
    }
  }
}

variables {
  account_name  = "amla-prod"
  repo          = "amla"
  github_owner  = "bank"
  environment   = "prod"
  region        = "sydney"
  regions       = ["sydney", "melbourne"]
  account_level = true
  owns_repo     = true
  environments  = ["dev", "prod"]
  backup_tier   = "tier-critical"
  team_slug     = "amla"
  tags = {
    app-code            = "amla", environment = "prod", owner = "amla-owners", cost-centre = "cc-4521"
    data-classification = "restricted", criticality = "critical", repo = "amla", commit = "abc123"
  }
  template_values = {
    repo  = "amla", app = "amla", ticket = "RITM0012345"
    cloud = "aws", environments = "dev, prod", cost_centre = "cc-4521", data_class = "restricted"
  }
}
# Issue 215 done when (part): a web-app request vends an image registry and a cluster under the account's key.
run "registry_and_cluster" {
  command = apply
  assert {
    condition     = output.web.repository == "amla" && output.web.cluster == "amla-prod-sydney"
    error_message = "The account gets a repository named after the app and a cluster per region."
  }
  assert {
    condition     = aws_ecr_repository.app[0].image_tag_mutability == "IMMUTABLE" && aws_ecr_repository.app[0].image_scanning_configuration[0].scan_on_push && aws_ecr_repository.app[0].encryption_configuration[0].encryption_type == "KMS"
    error_message = "Images are scanned on push, tags can't move, and the account's key encrypts them."
  }
  assert {
    condition     = contains(output.repo.variables, "ECR_REPOSITORY") && contains(output.repo.variables, "ECS_CLUSTER")
    error_message = "The team repo gets the repository and cluster names."
  }
}

run "secondary_region_gets_a_cluster_only" {
  command = plan
  variables {
    region        = "melbourne"
    account_level = false
    owns_repo     = false
  }
  assert {
    condition     = output.web.repository == null && output.web.cluster == "amla-prod-melbourne"
    error_message = "Images come from the primary region's repository; each region runs its own cluster."
  }
}
