mock_provider "aws" {
  source = "../../../../tests/modules/mocks/aws"
}
mock_provider "aws" {
  alias  = "management"
  source = "../../../../tests/modules/mocks/aws"
}
mock_provider "aws" {
  alias  = "observability"
  source = "../../../../tests/modules/mocks/aws"
}

override_data {
  target = data.terraform_remote_state.org
  values = {
    outputs = { account_ids = { "infra-observability" = "200000000016" } }
  }
}

override_data {
  target = data.terraform_remote_state.bootstrap
  values = {
    outputs = {
      organization_id  = "o-reef000001"
      root_id          = "r-abcd"
      core_account_ids = { "sec-log-archive" = "200000000001" }
    }
  }
}

run "logging" {
  command = apply
  # An action in any account shows up in Log Archive: the org trail comes from Control Tower,
  # and Security Lake here collects management events from every account in this region.
  assert {
    condition     = contains(keys(module.log_archive), "security_lake_arn")
    error_message = "Security Lake must be set up in this region."
  }
  assert {
    condition     = startswith(module.log_archive.bucket_name, "lz-log-archive-${local.region_code}-200000000001")
    error_message = "Logs must land in sec-log-archive."
  }
}

run "metrics_logs_and_traces_reach_observability" {
  command = plan

  assert {
    condition     = jsondecode(aws_oam_sink_policy.this.policy).Statement[0].Condition.StringEquals["aws:PrincipalOrgID"] == "o-reef000001"
    error_message = "Only accounts in the org can link to the sink."
  }
  assert {
    condition     = one(aws_cloudformation_stack_instances.oam_link.deployment_targets).organizational_unit_ids == toset(["r-abcd"])
    error_message = "Every account, including new ones, links to the sink."
  }
}

run "region_uses_the_global_sentinel_provider" {
  command = plan
  variables {
    sentinel = { workspace_id = "00000000-0000-0000-0000-00000000a001" }
  }
  assert {
    condition     = local.sentinel.oidc_provider_arn == "arn:aws:iam::200000000001:oidc-provider/sts.windows.net/33e01921-4d64-4f8c-a055-5bdaffd5e33d/"
    error_message = "Only Sydney creates the Sentinel OIDC provider; other regions trust it."
  }
}
