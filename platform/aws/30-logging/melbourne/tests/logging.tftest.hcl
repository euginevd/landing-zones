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
