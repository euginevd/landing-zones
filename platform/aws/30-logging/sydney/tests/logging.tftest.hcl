mock_provider "aws" {
  source = "../../../../tests/modules/mocks/aws"
}

override_data {
  target = data.terraform_remote_state.bootstrap
  values = {
    outputs = {
      organization_id  = "o-arcvault01"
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

run "sydney_creates_global_roles_and_replicates" {
  command = plan
  assert {
    condition     = length(aws_iam_role.meta_store) == 1 && local.replicate_to == ["ap-southeast-4"]
    error_message = "Sydney creates the Security Lake roles and replicates to Melbourne."
  }
}
