mock_provider "aws" {
  source = "../../../tests/modules/mocks/aws"
}

variables {
  name              = "amla-prod"
  github_repository = "bank/amla"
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
  assert {
    condition     = length(aws_api_gateway_account.this) == 2
    error_message = "API Gateway can write access logs in every region the account uses."
  }
  assert {
    condition     = strcontains(aws_kms_key.this.policy, "logs.ap-southeast-2.amazonaws.com") && strcontains(aws_kms_replica_key.this["ap-southeast-4"].policy, "logs.ap-southeast-4.amazonaws.com")
    error_message = "Each region's key lets that region's CloudWatch Logs use it."
  }
  assert {
    condition     = alltrue([for s in jsondecode(aws_kms_key.this.policy).Statement : can(s.Condition) if can(s.Principal.Service)])
    error_message = "A service may use the key only for this account's own resources."
  }
}
