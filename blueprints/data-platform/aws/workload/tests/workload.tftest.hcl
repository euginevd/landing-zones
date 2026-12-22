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
# Issue 215 done when (part): a data-platform request vends a lake under the account's key.
run "lake_under_account_key" {
  command = apply
  assert {
    condition     = output.lake.buckets.raw == "amla-prod-raw-111111111111" && output.lake.databases.curated == "amla_prod_curated" && output.lake.workgroup == "amla-prod"
    error_message = "Each zone gets a bucket and a Glue database, with one Athena workgroup."
  }
  assert {
    condition     = alltrue([for b in aws_s3_bucket_server_side_encryption_configuration.zone : one(b.rule).bucket_key_enabled && one(one(b.rule).apply_server_side_encryption_by_default).sse_algorithm == "aws:kms"]) && alltrue([for b in aws_s3_bucket_public_access_block.zone : b.block_public_policy && b.restrict_public_buckets])
    error_message = "Lake buckets use the account's key and can't be made public (GR-04)."
  }
  assert {
    condition     = aws_athena_workgroup.this[0].configuration[0].enforce_workgroup_configuration && aws_athena_workgroup.this[0].configuration[0].result_configuration[0].output_location == "s3://amla-prod-curated-111111111111/athena-results/"
    error_message = "Athena results go encrypted to the curated bucket, and teams can't override that."
  }
}

run "secondary_region_has_no_lake" {
  command = plan
  variables {
    region        = "melbourne"
    account_level = false
    owns_repo     = false
  }
  assert {
    condition     = output.lake == null && length(aws_s3_bucket.zone) == 0
    error_message = "The lake lives in the primary region; recovery copies come from backup."
  }
}
