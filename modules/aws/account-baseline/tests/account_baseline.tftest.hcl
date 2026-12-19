mock_provider "aws" {
  source = "../../../tests/modules/mocks/aws"
}

variables {
  name              = "fincrime-aml-agents-prod"
  github_repository = "arcvault/fincrime-aml-agents"
  environment       = "prod"
  regions           = ["ap-southeast-2", "ap-southeast-4"]
}

run "baseline" {
  command = plan

  assert {
    condition     = aws_kms_key.this.multi_region && length(aws_kms_replica_key.this) == 1
    error_message = "A two-region account gets a multi-Region key and one replica."
  }
  assert {
    condition     = aws_s3_account_public_access_block.this.restrict_public_buckets
    error_message = "S3 Block Public Access must be on for the account."
  }
  assert {
    condition     = length(aws_ebs_encryption_by_default.this) == 2
    error_message = "EBS encryption by default in every region the account uses."
  }
}
