mock_provider "aws" {
  source = "../../../tests/modules/mocks/aws"
}

variables {
  account_id                  = "200000000001"
  region                      = "ap-southeast-2"
  region_code                 = "syd"
  org_id                      = "o-bank000001"
  meta_store_manager_role_arn = "arn:aws:iam::200000000001:role/AmazonSecurityLakeMetaStoreManagerV2"
}

run "logs_are_locked_and_collected_from_every_account" {
  command = apply
  assert {
    condition     = aws_s3_bucket_object_lock_configuration.logs.rule[0].default_retention[0].mode == "COMPLIANCE" && aws_s3_bucket_object_lock_configuration.logs.rule[0].default_retention[0].years == 7
    error_message = "Logs must be locked in compliance mode for seven years."
  }
  assert {
    condition     = aws_securitylake_data_lake.this.configuration[0].lifecycle_configuration[0].expiration[0].days == 365
    error_message = "Security Lake keeps one searchable year; the seven-year record is elsewhere."
  }
  assert {
    condition     = contains(keys(aws_securitylake_aws_log_source.this), "CLOUD_TRAIL_MGMT") && contains(keys(aws_securitylake_aws_log_source.this), "VPC_FLOW") && contains(keys(aws_securitylake_aws_log_source.this), "ROUTE53")
    error_message = "Security Lake must collect CloudTrail, flow and DNS logs."
  }
  assert {
    condition     = alltrue([for s in aws_securitylake_aws_log_source.this : s.source[0].accounts == null || length(coalesce(s.source[0].accounts, [])) == 0])
    error_message = "Sources must cover every account (accounts unset)."
  }
  assert {
    condition     = strcontains(aws_s3_bucket_policy.logs.policy, "o-bank000001")
    error_message = "Only the org may deliver logs."
  }
}
